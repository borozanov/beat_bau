import AvatarKit
import Foundation
import Observation
import os

/// Where a dragged card came from.
enum DragOrigin: Equatable, Sendable {
    case tray
    case slot(Int)
}

/// The single source of truth for the studio: the routine being built and the playback state.
/// All collaborators are injected so the store can be tested without audio, disk or a display.
@MainActor
@Observable
final class StudioStore {
    static let tempoBPM = 100.0
    static let beatDuration = Duration.seconds(60 / tempoBPM)
    /// The child's dancer. Fixed to the starter avatar until the dancer becomes app state (AV-2).
    static let dancer = AvatarID.bau

    private(set) var routine: Routine
    /// The musical position that is audible right now; `nil` while stopped.
    private(set) var playhead: PlayheadPosition?
    private(set) var isPlaying = false
    /// The tray card picked with a tap, waiting to be stamped into slots.
    private(set) var selectedMove: MoveID?

    @ObservationIgnored private let transport: any Transport
    @ObservationIgnored private let repository: any RoutineRepository
    @ObservationIgnored private let ticker: any FrameTicker
    @ObservationIgnored private let catalog: MoveCatalog
    @ObservationIgnored private var activeClock: BeatClock?
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "StudioStore")

    init(
        transport: any Transport,
        repository: any RoutineRepository,
        ticker: any FrameTicker,
        catalog: MoveCatalog = .standard
    ) {
        self.transport = transport
        self.repository = repository
        self.ticker = ticker
        self.catalog = catalog
        do {
            self.routine = try repository.load() ?? Routine()
        } catch {
            logger.error("Could not restore the saved routine, starting fresh: \(error)")
            self.routine = Routine()
        }
    }

    // MARK: - Derived state

    /// The cards the tray offers: core moves plus the dancer's own special moves.
    var trayMoves: [MoveInfo] {
        catalog.trayMoves(for: Self.dancer)
    }

    /// The skins the dancer can wear, in picker order.
    var skins: [SkinInfo] {
        AvatarCatalog.info(for: Self.dancer)?.skins ?? []
    }

    /// The skin the dancer is wearing.
    var currentSkin: SkinID {
        routine.characterColor.skin
    }

    /// The card for a move; a "?" card for a move this app version doesn't know.
    func card(for move: MoveID) -> MoveInfo {
        catalog.card(for: move)
    }

    /// What the dancer should be doing right now.
    var stageCue: StageCue {
        routine.cue(at: playhead, beatDuration: Self.beatDuration)
    }

    /// The position one beat after the playhead, or `nil` when stopped or on the last beat.
    var upcomingPosition: PlayheadPosition? {
        guard let playhead, let activeClock else { return nil }
        return activeClock.position(atBeat: playhead.absoluteBeat + 1)
    }

    // MARK: - Building the routine

    /// Tapping a tray card picks it up; tapping it again puts it back.
    func tapTrayCard(_ move: MoveID) {
        selectedMove = selectedMove == move ? nil : move
    }

    /// Tapping a slot stamps the picked card into it. Without a picked card,
    /// or when the slot already shows that card, the slot is cleared.
    func tapSlot(_ index: Int) {
        if let selectedMove, routine.move(at: index) != selectedMove {
            edit { try $0.place(selectedMove, at: index) }
        } else {
            edit { try $0.clear(at: index) }
        }
    }

    /// Finishes a drag. Dropping a slot card outside the train removes it;
    /// dropping a tray card outside the train does nothing.
    func drop(_ move: MoveID, from origin: DragOrigin, onSlot target: Int?) {
        switch (origin, target) {
        case let (.tray, target?):
            edit { try $0.place(move, at: target) }
        case (.tray, nil):
            break
        case let (.slot(source), target?):
            edit { try $0.moveCard(from: source, to: target) }
        case let (.slot(source), nil):
            edit { try $0.clear(at: source) }
        }
    }

    func cycleRepeat() {
        edit { $0.repeatCount = $0.repeatCount.next }
    }

    func toggleMirror() {
        edit { $0.isMirrored.toggle() }
    }

    func toggleCountIn() {
        edit { $0.hasCountIn.toggle() }
    }

    /// Dresses the dancer in a skin. A skin the routine can't store yet is ignored.
    func setSkin(_ skin: SkinID) {
        guard let color = CharacterColor(rawValue: skin.rawValue) else {
            logger.error("Ignoring unknown skin \(skin.rawValue)")
            return
        }
        edit { $0.characterColor = color }
    }

    // MARK: - Playback

    func prepareAudio() {
        transport.prepare()
    }

    func togglePlayback() {
        if isPlaying {
            stop()
        } else {
            play()
        }
    }

    /// Starts the routine from the top, using the repeat and count-in settings as they are now.
    func play() {
        stop()
        let clock = BeatClock(
            sampleRate: transport.sampleRate,
            tempoBPM: Self.tempoBPM,
            hasCountIn: routine.hasCountIn,
            repeats: routine.repeatCount.rawValue
        )
        do {
            try transport.start(clock: clock)
        } catch {
            logger.error("Could not start playback: \(error)")
            return
        }
        activeClock = clock
        isPlaying = true
        ticker.start { [weak self] in
            self?.tick()
        }
    }

    func stop() {
        guard isPlaying else { return }
        ticker.stop()
        transport.stop()
        activeClock = nil
        isPlaying = false
        playhead = nil
    }

    /// Reads the audio clock and moves the playhead to match what is being heard.
    func tick() {
        guard let activeClock else { return }
        guard transport.isPlaying else {
            logger.notice("Audio stopped underneath us (interruption or route change); stopping playback.")
            stop()
            return
        }
        guard let frame = transport.currentFrame else { return }
        switch activeClock.playhead(atFrame: frame) {
        case .waiting:
            break
        case let .active(position):
            if playhead != position {
                playhead = position
            }
        case .finished:
            stop()
        }
    }

    // MARK: - Private

    /// Applies a change to the routine and autosaves it. A rejected change leaves the routine untouched.
    private func edit(_ change: (inout Routine) throws -> Void) {
        var updated = routine
        do {
            try change(&updated)
        } catch {
            logger.error("Rejected routine change: \(error)")
            return
        }
        guard updated != routine else { return }
        routine = updated
        do {
            try repository.save(updated)
        } catch {
            logger.error("Could not save the routine: \(error)")
        }
    }
}
