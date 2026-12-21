import AvatarKit
import WorldKit

/// The battle in its world (F21): its music, and what a win gives. The world is whole from the
/// start (D20): its whole band plays at every stop and in the finale. A stop's win earns its stars
/// and opens the next step; the finale's wins the champion, its dancer and its own move.
extension BattleStore {
    /// The world's whole band; every performance in the battle plays it.
    var music: WorldMusic {
        WorldMusic(world: battle.script.world, layers: .all)
    }

    /// The finale's win: the champion's moment, when the child's dancer steps off and the champion
    /// dances its own move alone (I-036). A stop's win is shared: both stay on the stage.
    public var isChampionsMoment: Bool {
        isVictory && goal == .champion
    }

    /// The dancer the win gives the child, to dance as when the battle finishes: the champion's
    /// after the finale, none after a stop.
    public var wonDancer: AvatarID? {
        guard isVictory, goal == .champion else { return nil }
        return battle.script.reward
    }

    /// Plays the win (I-037). After the finale the champion counts in and dances its own move: it
    /// joins the crew. After a stop nothing counts in and nobody dances: the world plays one bar at
    /// once, while the champion stays the host, so it never looks won.
    func playVictory() {
        playRival(countsIn: isChampionsMoment && PerformancePlayer.countsIn)
    }

    /// Saves the win the moment it happens: the champion beaten, or the stop passed.
    func record(stars: Int) {
        switch goal {
        case .champion:
            questBook.recordWin(battle.script.rival, stars: stars)
        case let .stop(stop):
            questBook.recordStop(stop, in: battle.script.world, stars: stars)
        }
    }
}
