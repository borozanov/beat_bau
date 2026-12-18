import Foundation
import Observation
import os
import WorldKit

/// The child's Quest progress for the whole app, one shared instance (F18). The battle records a
/// win in it; ownership reads it to know which rivals' dancers the child has earned. Observable,
/// so a screen that shows ownership updates the moment a battle is won. Neither store knows the
/// other: each gets the book (or ownership built on it) from the composition root.
@MainActor
@Observable
public final class QuestBook {
    public private(set) var progress: QuestProgress

    @ObservationIgnored private let repository: any QuestProgressRepository
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "QuestBook")

    public init(repository: any QuestProgressRepository) {
        self.repository = repository
        do {
            self.progress = try repository.load() ?? QuestProgress()
        } catch {
            logger.error("Could not restore the quest progress, starting with no wins: \(error)")
            self.progress = QuestProgress()
        }
    }

    public func hasBeaten(_ rival: RivalID) -> Bool {
        progress.hasBeaten(rival)
    }

    /// The best stars earned against a rival, or `nil` if it hasn't been beaten.
    public func stars(for rival: RivalID) -> Int? {
        progress.stars(for: rival)
    }

    /// The best stars earned at a stop of a world, or `nil` if it hasn't been passed (F21).
    public func stars(forStop stop: StopID, in world: WorldID) -> Int? {
        progress.stars(forStop: stop, in: world)
    }

    /// Records a win and saves it at once, so a win is never lost to a closed app. A rematch with
    /// fewer stars changes nothing. If saving fails, the win still counts until the app closes,
    /// and the error is logged.
    public func recordWin(_ rival: RivalID, stars: Int) {
        update("the win against \(rival.rawValue)") { $0.recordWin(rival, stars: stars) }
    }

    /// Records a stop passed on a world's path (F21) and saves it at once, like a win.
    public func recordStop(_ stop: StopID, in world: WorldID, stars: Int) {
        update("the stop \(stop.rawValue) in \(world.rawValue)") { $0.recordStop(stop, in: world, stars: stars) }
    }

    private func update(_ what: String, _ change: (inout QuestProgress) -> Void) {
        var updated = progress
        change(&updated)
        guard updated != progress else { return }
        progress = updated
        do {
            try repository.save(updated)
        } catch {
            logger.error("Could not save \(what): \(error)")
        }
    }
}
