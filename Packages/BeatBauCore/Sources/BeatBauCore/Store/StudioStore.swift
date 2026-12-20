import AvatarKit
import Foundation
import Observation
import os
import WorldKit

/// Where a dragged card came from.
public enum DragOrigin: Equatable, Sendable {
    case tray
    case slot(Int)
}

/// The single source of truth for the studio: the routine being built and the playback state.
/// Playback runs through a `PerformancePlayer` (shared code with the battle, F18).
/// All collaborators are injected so the store can be tested without audio, disk or a display.
@MainActor
@Observable
public final class StudioStore {
    public static let tempoBPM = PerformancePlayer.tempoBPM
    public static let beatDuration = PerformancePlayer.beatDuration
    /// Every performance starts with the 5-6-7-8 count-in, so the child can get ready.
    public static let countsIn = PerformancePlayer.countsIn

    public private(set) var routine: Routine
    /// How many tray taps found every count taken. The view shakes the train when it changes.
    public private(set) var fullTrainTaps = 0
    /// Whether a TV shows the app's own picture now (F9): Screen Mirroring is on, on iOS 27 and
    /// later. The TV button lights up while it is.
    public private(set) var isTVConnected = false
    /// The routine as it was before the last "clear all", so one tap can bring the cards back.
    /// Kept until the routine changes again, and only in memory: a relaunch forgets it.
    private var routineBeforeClear: Routine?

    @ObservationIgnored private let player: PerformancePlayer
    @ObservationIgnored private let repository: any RoutineRepository
    @ObservationIgnored private let catalog: MoveCatalog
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
        self.player = PerformancePlayer(transport: transport, ticker: ticker)
        self.repository = repository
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

    /// The musical position that is audible right now; `nil` while stopped.
    public var playhead: PlayheadPosition? {
        player.playhead
    }

    public var isPlaying: Bool {
        player.isPlaying
    }

    /// What the dancer should be doing right now.
    public var stageCue: StageCue {
        routine.cue(at: playhead, beatDuration: Self.beatDuration)
    }

    /// The position one beat after the playhead, or `nil` when stopped or on the last beat.
    public var upcomingPosition: PlayheadPosition? {
        player.upcomingPosition
    }

    /// The position `beats` beats after the playhead, or `nil` when stopped or past the last beat.
    func position(beatsAhead beats: Int) -> PlayheadPosition? {
        player.position(beatsAhead: beats)
    }

    // MARK: - Building the routine

    /// Tapping a tray card adds it to the first free spot for its length (the first empty count,
    /// or for a long card the first free pair, F20) and returns its first count, so the view can
    /// show the card landing there. When there is no room, nothing changes, `fullTrainTaps` goes
    /// up and it returns `nil`. Drag a card to put it on a chosen count.
    @discardableResult
    public func tapTrayCard(_ move: MoveID) -> Int? {
        let length = card(for: move).length
        guard routine.firstFreeStart(for: length) != nil else {
            fullTrainTaps += 1
            return nil
        }
        var landedOn: Int?
        edit { landedOn = try $0.add(move, length: length) }
        return landedOn
    }

    /// Tapping a filled count takes its card off the train, both counts of a long one; an empty
    /// count does nothing.
    public func tapSlot(_ index: Int) {
        edit { try $0.clear(at: index) }
    }

    /// The counts the card on `count` covers: one, or both of a long card's pair (F20). `nil` for
    /// an empty count.
    public func cardCounts(covering count: Int) -> Range<Int>? {
        routine.placement(covering: count)?.counts
    }

    /// The counts a dragged card would land on over `count`: a long card lifts its whole pair.
    /// `nil` off the train.
    public func dropTarget(for move: MoveID, hovering count: Int?) -> Range<Int>? {
        count.flatMap { Routine.dropTarget(for: card(for: move).length, at: $0) }
    }

    /// Finishes a drag. Dropping a slot card outside the train removes it; dropping a tray card
    /// outside the train does nothing. A long card lands on the pair under the finger. A slot
    /// card swaps with the cards it lands on; when they don't fit where it was, nothing changes
    /// and the card goes back (`RoutineError.doesNotFit`).
    public func drop(_ move: MoveID, from origin: DragOrigin, onSlot target: Int?) {
        switch (origin, target) {
        case let (.tray, target?):
            edit { try $0.place(move, length: card(for: move).length, at: target) }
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
        await player.prepare()
    }

    /// Plays the routine in `place`, or stops it.
    public func togglePlayback(in place: WorldID) {
        if isPlaying {
            stop()
        } else {
            play(in: place)
        }
    }

    /// Starts the routine from the top, with the count-in and the repeat setting as it is now, to
    /// the music of `place` (F22): a world's place always plays its full band, since the studio
    /// is the toy, never a world to wake up. The studio follows `isPlaying` and doesn't need to
    /// hear how a performance ended.
    public func play(in place: WorldID) {
        do {
            try player.play(repeats: routine.repeatCount.rawValue, music: WorldMusic(world: place, layers: .all))
        } catch {
            logger.error("Could not start playback: \(error)")
        }
    }

    /// The child picked another place: a routine that is playing starts again from the top in the
    /// new place, so the music always matches the backdrop. Stopped, nothing happens.
    public func changePlace(to place: WorldID) {
        guard isPlaying else { return }
        play(in: place)
    }

    public func stop() {
        player.stop()
    }

    /// Reads the audio clock and moves the playhead to match what is being heard.
    public func tick() {
        player.tick()
    }

    // MARK: - The TV

    /// The system says whether a TV can show the app's own picture (F9). The overworld's TV
    /// picture reports it (F23); it stays registered under every other screen, the studio
    /// included, so it hears the TV come and go on every screen. The latest report wins. Playback carries on either way:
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
