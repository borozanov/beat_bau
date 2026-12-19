import AvatarKit
import WorldKit

/// The cards and looks a battle shows: the rival, its world, the tray, the dance a win unlocks.
extension BattleStore {
    /// Who the rival is: the champion of the world the battle is in (F21).
    public var rival: RivalID {
        battle.script.rival
    }

    /// The dancer the rival dances as.
    public var rivalAvatar: AvatarID {
        battle.script.avatar
    }

    /// The colour the rival wears.
    public var rivalSkin: SkinID {
        battle.script.wornSkin
    }

    /// Where the battle takes place: the rival's world (F22), its backdrop and its music.
    public var world: WorldID {
        battle.script.world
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

    /// From the moment a phrase gets shorter (after two misses) until the rival dances it: the
    /// wand shows over the rival, and the lost wagons and cards puff away during the count-in, so
    /// the change is seen and doesn't look like a glitch. They show before the first count-in
    /// beat is heard too, so the train never flickers shorter for a frame.
    public var isShowingShorter: Bool {
        !battle.droppedAnswer.isEmpty && playhead?.section != .routine
    }

    /// The child's cards on the wagons the phrase lost, puffing away while `isShowingShorter`.
    public var droppedAnswerSlots: [MoveID?] {
        isShowingShorter ? battle.droppedAnswer : []
    }

    /// The wagons the phrase lost, with the child's cards, puffing away while `isShowingShorter`:
    /// a long card (F20) is one wagon over its pair.
    public var droppedAnswerWagons: [TrainLayout.Wagon] {
        guard isShowingShorter else { return [] }
        let lost = battle.answerCounts..<(battle.answerCounts + battle.droppedAnswer.count)
        return TrainLayout.wagons(of: battle.droppedAnswerPlacements, in: lost)
    }

    /// The rival's cards the phrase lost, one per card, puffing away while `isShowingShorter`.
    public var droppedRivalCards: [MoveInfo] {
        isShowingShorter ? battle.droppedPhrasePlacements.map { card(for: $0.move) } : []
    }

    /// The dance the win unlocks: the rival's own move, whose card the child dances with the
    /// rival's dancer from now on. The victory shows it as unlocked while the rival dances it
    /// (I-036). `nil` for a rival without a move of its own, and after a stop (F21): the champion's
    /// move is the finale's prize.
    public var unlockedMove: MoveInfo? {
        guard goal == .champion else { return nil }
        return catalog.moves.first { $0.owner == battle.script.reward }
    }
}
