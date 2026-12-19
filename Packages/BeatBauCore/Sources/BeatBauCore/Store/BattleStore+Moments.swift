import Foundation
import os

/// The battle's moments without music: the rival's reaction, and "Jetzt du!" before the first
/// phrase. Each shows for its duration, waited on the injected clock, never on a timer or an
/// animation. The view runs these while one shows; if the wait is cancelled (the screen went
/// away), the moment stays and shows again when the view runs it again.
extension BattleStore {
    /// How long the rival's reaction (amazed or wobbling) shows before the battle goes on.
    public static let reactionDuration = Duration.seconds(2)
    /// How long "Jetzt du!" shows before the rival dances the first phrase.
    public static let readyDuration = Duration.seconds(2)

    /// Shows the rival's reaction for `reactionDuration`, then goes on: the next phrase (or the
    /// same one again), or the win.
    public func playReaction() async {
        guard case .reaction = battle.phase else { return }
        guard await waitWhileShowing(for: Self.reactionDuration) else { return }
        send(.reactionEnded)
        if battle.phase == .rivalDemo {
            playRival()
        } else if isVictory {
            playVictory()
        }
    }

    /// Shows "Jetzt du!" for `readyDuration`, then the rival dances the first phrase at once: the
    /// moment itself got the child ready, so there is no count-in.
    public func playReady() async {
        guard battle.phase == .ready else { return }
        guard await waitWhileShowing(for: Self.readyDuration) else { return }
        guard send(.readyEnded) else { return }
        playRival(countsIn: false)
    }

    /// Waits on the clock; true if the same moment still shows afterwards.
    private func waitWhileShowing(for duration: Duration) async -> Bool {
        let moment = battle.phase
        do {
            try await clock.sleep(for: duration)
        } catch {
            logger.notice("A moment without music was cut short; it shows again: \(error)")
            return false
        }
        return battle.phase == moment
    }
}
