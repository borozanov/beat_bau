import AvatarKit
import WorldKit

/// The battle in its world (F21): how awake the world is, its music, and what a win gives. A stop
/// wakes one layer, heard and seen the moment it is passed; the finale wins the champion, its
/// dancer and its own move, and wakes the whole world.
extension BattleStore {
    /// How awake the world is now: as it was when the battle opened, and after the win with what
    /// the win woke.
    public var layers: WorldLayers {
        isVictory ? wonLayers : startLayers
    }

    /// The world's music as awake as it is now; every performance in the battle plays it.
    var music: WorldMusic {
        WorldMusic(world: battle.script.world, layers: layers)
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

    private var wonLayers: WorldLayers {
        switch goal {
        case .champion: .all
        case let .stop(_, wakes): startLayers.union(wakes)
        }
    }

    /// Plays the win (I-037). After the finale the champion counts in and dances its own move: it
    /// joins the crew. After a stop nothing counts in and nobody dances: the woken world plays one
    /// bar at once, heard and seen, while the champion stays the host, so it never looks won.
    func playVictory() {
        playRival(countsIn: isChampionsMoment && PerformancePlayer.countsIn)
    }

    /// Saves the win the moment it happens: the champion beaten, or the stop passed.
    func record(stars: Int) {
        switch goal {
        case .champion:
            questBook.recordWin(battle.script.rival, stars: stars)
        case let .stop(stop, _):
            questBook.recordStop(stop, in: battle.script.world, stars: stars)
        }
    }
}
