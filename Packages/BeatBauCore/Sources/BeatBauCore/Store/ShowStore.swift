import AvatarKit
import Foundation
import Observation
import os
import WorldKit

/// A world's Show (F24): its practice field, beside the path. The child builds an 8-count from the
/// world's cards on the studio's train, and their own dancer dances it in the world, to its whole
/// band (D20). Nothing is judged and nothing waits for it. The first dance that plays to its end
/// records the Show in the `QuestBook`: its stone's tick. Then the child dances on.
///
/// The dance lives as long as the field is open, like a battle's answer: it isn't saved. Playback
/// runs through a `PerformancePlayer` on the one audio clock, as in the studio and the battle. Its
/// train and tray are a `TrainBoard`, as the studio's are.
@MainActor
@Observable
public final class ShowStore: TrainBoard {
    public private(set) var routine: Routine
    /// How many tray taps found every count taken. The view shakes the train when it changes.
    public private(set) var fullTrainTaps = 0
    /// Whether a dance here was danced to its end, now or on an earlier visit: the stone's tick.
    public private(set) var isDanced: Bool

    @ObservationIgnored private let player: PerformancePlayer
    @ObservationIgnored private let catalog: MoveCatalog
    @ObservationIgnored private let visit: ShowVisit
    @ObservationIgnored private let questBook: QuestBook
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "ShowStore")

    /// `routine` is the train to start with; only tests pass one.
    public init(
        visit: ShowVisit,
        player: PerformancePlayer,
        questBook: QuestBook,
        catalog: MoveCatalog = .standard,
        routine: Routine = Routine()
    ) {
        self.visit = visit
        self.player = player
        self.questBook = questBook
        self.catalog = catalog
        self.routine = routine
        self.isDanced = questBook.stars(forStop: .show, in: visit.world) != nil
    }

    // MARK: - State for the screens

    /// The world the field is in: its backdrop and its music.
    public var world: WorldID {
        visit.world
    }

    /// The world's cards, in order: the field's tray.
    public var trayMoves: [MoveInfo] {
        visit.show.moves.map(catalog.card(for:))
    }

    /// ▶ shows once a card is on the train; while the dancer dances, it stops the dance.
    public var canDance: Bool {
        isPlaying || !routine.isEmpty
    }

    /// The musical position that is audible right now; `nil` while stopped.
    public var playhead: PlayheadPosition? {
        player.playhead
    }

    public var isPlaying: Bool {
        player.isPlaying
    }

    /// What the dancer should be doing right now: the child's dance, on the beat.
    public var stageCue: StageCue {
        routine.cue(at: playhead, beatDuration: PerformancePlayer.beatDuration)
    }

    /// What the backdrop should be doing right now: still while stopped, otherwise the half beat
    /// being heard.
    public var sceneCue: SceneCue {
        SceneCue(at: playhead, beatDuration: PerformancePlayer.beatDuration)
    }

    // MARK: - Dancing

    /// ▶: the dancer dances the train once, after the count-in, to the world's whole band. While a
    /// dance plays, it stops it instead (nothing is recorded).
    public func toggleDance() {
        if isPlaying {
            stop()
        } else {
            dance()
        }
    }

    /// Stops the music (the field closes, or the app leaves the foreground). Nothing is recorded;
    /// the train keeps its cards.
    public func stop() {
        player.stop()
    }

    // MARK: - Building the train

    /// Tapping a tray card adds it to the first free spot for its length and returns its first
    /// count, so the view can show the card landing there. With no room, nothing changes,
    /// `fullTrainTaps` goes up and it returns `nil`. Works while the dancer dances, as in the studio.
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

    /// Tapping a filled count takes its card off the train, both counts of a long one.
    public func tapSlot(_ index: Int) {
        edit { try $0.clear(at: index) }
    }

    /// Finishes a drag, as in the studio: a tray card lands on the counts under the finger, a train
    /// card swaps with the cards it lands on, and a train card dropped off the train comes off it.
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

    /// The card for a move; a "?" card for a move this app version doesn't know.
    public func card(for move: MoveID) -> MoveInfo {
        catalog.card(for: move)
    }

    // MARK: - Private

    private func dance() {
        guard !routine.isEmpty else { return }
        do {
            try player.play(repeats: 1, music: WorldMusic(world: world, layers: .all)) { [weak self] end in
                self?.performanceEnded(end)
            }
        } catch {
            logger.error("Could not start the dance: \(error)")
        }
    }

    /// The first dance danced to its end records the Show, with the most stars: nothing is judged.
    /// An interrupted dance records nothing.
    private func performanceEnded(_ end: PerformanceEnd) {
        guard end == .finished, !isDanced else { return }
        questBook.recordStop(.show, in: world, stars: Stars.most)
        isDanced = true
    }

    /// Applies a change to the train. A rejected change leaves it untouched.
    private func edit(_ change: (inout Routine) throws -> Void) {
        var updated = routine
        do {
            try change(&updated)
        } catch {
            logger.error("Rejected a change to the Show's train: \(error)")
            return
        }
        guard updated != routine else { return }
        routine = updated
    }
}
