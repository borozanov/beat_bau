import Foundation
import Observation
import os
import WorldKit

/// The child's Quest progress for the whole app, one shared instance (F18). The battle records a
/// win in it; ownership reads it to know which rivals' dancers the child has earned. Observable,
/// so a screen that shows ownership updates the moment a battle is won. Neither store knows the
/// other: each gets the book (or ownership built on it) from the composition root.
///
/// A saved file that can't be read is never written over (I-046): the book starts with no wins,
/// keeps the ones made meanwhile, and makes them again on top of the saved progress once it can be
/// read (`restoreIfNeeded`), before anything is saved.
@MainActor
@Observable
public final class QuestBook {
    public private(set) var progress: QuestProgress

    @ObservationIgnored private let repository: any QuestProgressRepository
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "QuestBook")
    /// Whether the saved progress was read, so saving can't lose any of it.
    @ObservationIgnored private var isRestored = false
    /// What was recorded before the saved progress could be read, in order.
    @ObservationIgnored private var waitingChanges: [(inout QuestProgress) -> Void] = []

    public init(repository: any QuestProgressRepository) {
        self.repository = repository
        self.progress = QuestProgress()
        restoreIfNeeded()
    }

    /// Reads the saved progress if it couldn't be read yet, and saves what was won meanwhile with it.
    /// The app calls it when it becomes active; recording a win tries it too.
    /// - Returns: whether the saved progress was read just now.
    @discardableResult
    public func restoreIfNeeded() -> Bool {
        guard !isRestored else { return false }
        let saved: QuestProgress
        do {
            saved = try repository.load() ?? QuestProgress()
        } catch let error as UnreadableFileKept {
            logger.error("The quest progress was unreadable and is set aside, starting with no wins: \(String(describing: error))")
            saved = QuestProgress()
        } catch {
            logger.error("Could not read the quest progress; it is not written until it can be read: \(error)")
            return false
        }
        isRestored = true
        var restored = saved
        for change in waitingChanges {
            change(&restored)
        }
        waitingChanges = []
        progress = restored
        if restored != saved {
            save("the wins from before the quest progress could be read")
        }
        return true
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

    private func update(_ what: String, _ change: @escaping (inout QuestProgress) -> Void) {
        restoreIfNeeded()
        var updated = progress
        change(&updated)
        guard updated != progress else { return }
        progress = updated
        guard isRestored else {
            waitingChanges.append(change)
            return
        }
        save(what)
    }

    private func save(_ what: String) {
        do {
            try repository.save(progress)
        } catch {
            logger.error("Could not save \(what): \(error)")
        }
    }
}
