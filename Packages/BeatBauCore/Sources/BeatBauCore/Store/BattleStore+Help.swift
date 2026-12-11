import Foundation

/// The help a child can ask for in a battle: skip the intro (the X), see the rival again (👁),
/// or the intro again (?).
extension BattleStore {
    /// On the child's turn the child can ask to see the rival again, or the intro.
    public var canAskForHelp: Bool {
        battle.phase == .childTurn && !isPlaying
    }

    /// The X during the intro: the battle starts at once, with the round's phrase.
    public func skipIntro() {
        guard battle.phase == .intro else { return }
        player.stop()
        guard send(.demoEnded) else { return }
        playRival()
    }

    /// 👁 on the child's turn: the rival dances the phrase again at once, without the count-in;
    /// the cards stay.
    public func watchAgain() {
        guard canAskForHelp, send(.replayRequested) else { return }
        playRival(countsIn: false)
    }

    /// ? on the child's turn: the how-to-play intro again, then the rival's phrase.
    public func showIntro() {
        guard canAskForHelp, send(.introRequested) else { return }
        playRival()
    }
}
