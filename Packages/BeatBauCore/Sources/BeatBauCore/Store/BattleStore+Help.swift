import Foundation

/// The help a child can ask for in a battle: skip the intro (the X), see the rival again (👁),
/// or the intro again (?). The X rests while "Jetzt du!" shows.
extension BattleStore {
    /// On the child's turn the child can ask to see the rival again, or the intro.
    public var canAskForHelp: Bool {
        battle.phase == .childTurn && !isPlaying
    }

    /// The X skips the intro, then closes the battle. It rests while "Jetzt du!" shows, so a quick
    /// second tap after the skip, or a tap just as the intro ends, doesn't close the battle (I-028).
    public var isCloseEnabled: Bool {
        battle.phase != .ready
    }

    /// The X during the intro: the battle begins at once, with "Jetzt du!".
    public func skipIntro() {
        guard battle.phase == .intro else { return }
        player.stop()
        send(.demoEnded)
    }

    /// 👁 on the child's turn: the rival dances the phrase again at once, without the count-in;
    /// the cards stay.
    public func watchAgain() {
        guard canAskForHelp, send(.replayRequested) else { return }
        playRival(countsIn: false)
    }

    /// ? on the child's turn: the how-to-play intro again, then "Jetzt du!" and the rival's phrase.
    public func showIntro() {
        guard canAskForHelp, send(.introRequested) else { return }
        playRival()
    }
}
