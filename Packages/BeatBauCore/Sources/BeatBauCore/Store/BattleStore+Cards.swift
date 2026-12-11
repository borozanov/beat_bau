import AvatarKit

/// The cards and looks a battle shows: the rival, the tray, the prize.
extension BattleStore {
    /// The dancer the rival dances as.
    public var rivalAvatar: AvatarID {
        battle.script.avatar
    }

    /// The colour the rival wears.
    public var rivalSkin: SkinID {
        battle.script.wornSkin
    }

    /// The tray: in a guided battle only the moves in play and one more, in a rematch every core
    /// move (`BattleTray`).
    public var trayMoves: [MoveInfo] {
        BattleTray.moves(for: battle.phrase, guidance: battle.guidance, catalog: catalog)
    }

    /// The card for a move; a "?" card for a move this app version doesn't know.
    public func card(for move: MoveID) -> MoveInfo {
        catalog.card(for: move)
    }

    /// The prize: the rival's own move, whose card the child wins with the rival. Shown at the
    /// victory while the rival dances it. `nil` for a rival without a move of its own.
    public var prizeCard: MoveInfo? {
        catalog.moves.first { $0.owner == battle.script.reward }
    }
}
