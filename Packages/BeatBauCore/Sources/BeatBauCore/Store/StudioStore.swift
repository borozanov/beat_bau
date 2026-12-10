import AvatarKit
import Foundation
import Observation
import os

/// Where a dragged card came from.
public enum DragOrigin: Equatable, Sendable {
    case tray
    case slot(Int)
}

/// The single source of truth for the studio: the routine being built and the playback state.
/// All collaborators are injected so the store can be tested without audio, disk or a display.
@MainActor
@Observable
public final class StudioStore {
    public static let tempoBPM = 90.0
    public static let beatDuration = Duration.seconds(60 / tempoBPM)
    /// Every performance starts with the 5-6-7-8 count-in, so the child can get ready.
    public static let countsIn = true

    public private(set) var routine: Routine
    /// The musical position that is audible right now; `nil` while stopped.
    public private(set) var playhead: PlayheadPosition?
    public private(set) var isPlaying = false
    /// How many tray taps found every count taken. The view shakes the train when it changes.
    public private(set) var fullTrainTaps = 0
    /// Whether a TV shows the app's own picture now (F9): Screen Mirroring is on, on iOS 27 and
    /// later. The TV button lights up while it is.
    public private(set) var isTVConnected = false
    /// The routine as it was before the last "clear all", so one tap can bring the cards back.
    /// Kept until the routine changes again, and only in memory: a relaunch forgets it.
    private var routineBeforeClear: Routine?

    @ObservationIgnored private let transport: any Transport
    @ObservationIgnored private let repository: any RoutineRepository
    @ObservationIgnored private let ticker: any FrameTicker
    @ObservationIgnored private let catalog: MoveCatalog
    @ObservationIgnored private var activeClock: BeatClock?
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "StudioStore")

    /// Every launch starts with an empty train (F11): the routine saved last time is not read
    /// back, and the first edit autosaves over it. `routine` is the train to start with; only
    /// tests pass one.
    public init(
        transport: any Transport,
        repository: any RoutineRepository,
        ticker: any FrameTicker,
        catalog: MoveCatalog = .standard,
        routine: Routine = Routine()
    ) {
        self.transport = transport
        self.repository = repository
        self.ticker = ticker
        self.catalog = catalog
        self.routine = routine
    }

    // MARK: - Derived state

    /// The cards the tray offers: core moves plus the given dancer's own special moves.
    public func trayMoves(for dancer: AvatarID) -> [MoveInfo] {
        catalog.trayMoves(for: dancer)
    }

    /// The card for a move; a "?" card for a move this app version doesn't know.
    public func card(for move: MoveID) -> MoveInfo {
        catalog.card(for: move)
    }

    /// What the dancer should be doing right now.
    public var stageCue: StageCue {
        routine.cue(at: playhead, beatDuration: Self.beatDuration)
    }

    /// The position one beat after the playhead, or `nil` when stopped or on the last beat.
    public var upcomingPosition: PlayheadPosition? {
        guard let playhead, let activeClock else { return nil }
        return activeClock.position(atBeat: playhead.absoluteBeat + 1)
    }

    // MARK: - Building the routine

    /// Tapping a tray card adds it to the first empty count and returns that count, so the
    /// view can show the card landing there. When every count has a card, nothing changes,
    /// `fullTrainTaps` goes up and it returns `nil`. Drag a card to put it on a chosen count.
    @discardableResult
    public func tapTrayCard(_ move: MoveID) -> Int? {
        guard routine.firstEmptySlot != nil else {
            fullTrainTaps += 1
            return nil
        }
        var landedOn: Int?
        edit { landedOn = try $0.add(move) }
        return landedOn
    }

    /// Tapping a filled count takes its card off the train; an empty count does nothing.
    public func tapSlot(_ index: Int) {
        edit { try $0.clear(at: index) }
    }

    /// Finishes a drag. Dropping a slot card outside the train removes it;
    /// dropping a tray card outside the train does nothing.
    public func drop(_ move: MoveID, from origin: DragOrigin, onSlot target: Int?) {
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

    public func cycleRepeat() {
        edit { $0.repeatCount = $0.repeatCount.next }
    }

    /// Whether "clear all" can bring back the cards it took off: until the routine changes again.
    public var canUndoClearAll: Bool {
        routineBeforeClear != nil
    }

    /// Takes every card off the train; the repeat setting stays. Never loses work for good:
    /// `undoClearAll()` brings the cards back until the routine changes again.
    public func clearAll() {
        let before = routine
        edit { $0.clearAll() }
        if routine != before {
            routineBeforeClear = before
        }
    }

    /// Puts back the cards the last "clear all" took off. Does nothing once the routine has
    /// changed since.
    public func undoClearAll() {
        guard let routineBeforeClear else { return }
        edit { $0 = routineBeforeClear }
    }

    // MARK: - Playback

    public func prepareAudio() async {
        await transport.prepare()
    }

    public func togglePlayback() {
        if isPlaying {
            stop()
        } else {
            play()
        }
    }

    /// Starts the routine from the top, with the count-in and the repeat setting as it is now.
    public func play() {
        stop()
        let clock = BeatClock(
            sampleRate: transport.sampleRate,
            tempoBPM: Self.tempoBPM,
            hasCountIn: Self.countsIn,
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

    public func stop() {
        guard isPlaying else { return }
        ticker.stop()
        transport.stop()
        activeClock = nil
        isPlaying = false
        playhead = nil
    }

    /// Reads the audio clock and moves the playhead to match what is being heard.
    public func tick() {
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

    // MARK: - The TV

    /// The system says whether a TV can show the app's own picture (F9). The studio's TV picture
    /// reports it; it stays registered under the dancer picker and "Jetzt du!", so it hears the
    /// TV come and go on every screen. The latest report wins. Playback carries on either way:
    /// when the sound loses its route, the audio session stops it, not this.
    public func tvAvailabilityChanged(_ isAvailable: Bool) {
        isTVConnected = isAvailable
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
        // Any change, including bringing the cards back, ends the chance to undo a clear.
        routineBeforeClear = nil
        do {
            try repository.save(updated)
        } catch {
            logger.error("Could not save the routine: \(error)")
        }
    }
}
