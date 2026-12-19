import AvatarKit
import Foundation
import WorldKit

/// A stop on a world's path (F21): one round with the world's champion. Passing it wakes one
/// layer of the world, its music and its backdrop at once.
public struct WorldStop: Equatable, Sendable {
    public let id: StopID
    public let round: BattleRound
    /// The part of the world that comes back when the stop is passed.
    public let wakes: WorldLayers

    public init(id: StopID, round: BattleRound, wakes: WorldLayers) {
        self.id = id
        self.round = round
        self.wakes = wakes
    }
}

/// A place on a world's path: one of its stops, or the finale against its champion.
public enum WorldStep: Hashable, Sendable {
    case stop(StopID)
    case finale
}

/// What a battle is for (F21).
public enum BattleGoal: Equatable, Sendable {
    /// The world's finale: beating the champion wins its dancer and its own move, and wakes the
    /// whole world.
    case champion
    /// A stop on the path: passing it wakes `wakes`.
    case stop(StopID, wakes: WorldLayers)
}

/// A battle to open: its script, what it is for, and how awake its world is as it opens.
public struct WorldBattle: Equatable, Sendable {
    public let script: RivalScript
    public let goal: BattleGoal
    public let layers: WorldLayers

    public init(script: RivalScript, goal: BattleGoal, layers: WorldLayers) {
        self.script = script
        self.goal = goal
        self.layers = layers
    }
}

/// Why a world's script can't be played.
public enum WorldScriptError: Error, Equatable {
    case noStops
    case stopTwice(StopID)
    /// The champion battles in another world than this one.
    case championElsewhere
}

/// A world as data (D16, F21, `docs/worlds_plan.md` §3): its champion, who is its boss, and the
/// stops on its path, in order. A stop is one round with the champion, ending in the champion
/// clapping along while a layer of the world comes back; the finale is the champion's own battle.
public struct WorldScript: Equatable, Sendable {
    public let world: WorldID
    public let champion: RivalScript
    public let stops: [WorldStop]

    /// What the champion dances when a stop is passed: it claps along while the new layer plays.
    /// Never its own move, which stays the finale's prize.
    public static let stopVictoryDance: [MoveID] = Array(repeating: .clap, count: Routine.slotCount)

    public init(world: WorldID, champion: RivalScript, stops: [WorldStop]) {
        self.world = world
        self.champion = champion
        self.stops = stops
    }

    /// The path in order: every stop, then the finale.
    public var steps: [WorldStep] {
        stops.map { .stop($0.id) } + [.finale]
    }

    public func stop(_ id: StopID) -> WorldStop? {
        stops.first { $0.id == id }
    }

    /// The battle for a step, opened in a world as awake as `layers`; `nil` for a stop this world
    /// doesn't have.
    public func battle(for step: WorldStep, layers: WorldLayers) -> WorldBattle? {
        switch step {
        case .finale:
            return WorldBattle(script: champion, goal: .champion, layers: layers)
        case let .stop(id):
            guard let stop = stop(id) else { return nil }
            return WorldBattle(script: script(for: stop), goal: .stop(stop.id, wakes: stop.wakes), layers: layers)
        }
    }

    /// Checks the rules every world relies on, and throws the first one broken; each stop's battle
    /// and the finale must also pass `RivalScript.validate`.
    public func validate(catalog: MoveCatalog = .standard) throws {
        guard !stops.isEmpty else { throw WorldScriptError.noStops }
        var seen: Set<StopID> = []
        for stop in stops {
            guard seen.insert(stop.id).inserted else { throw WorldScriptError.stopTwice(stop.id) }
            try script(for: stop).validate(catalog: catalog)
        }
        guard champion.world == world else { throw WorldScriptError.championElsewhere }
        try champion.validate(catalog: catalog)
    }

    private func script(for stop: WorldStop) -> RivalScript {
        RivalScript(
            rival: champion.rival,
            avatar: champion.avatar,
            reward: champion.reward,
            victoryDance: Self.stopVictoryDance,
            rounds: [stop.round],
            skin: champion.skin,
            world: world
        )
    }
}

extension WorldScript {
    /// The jungle (F21), the first world: Rex the dino is its champion. Its stops are the first two
    /// rounds of his battle, one at a time: Copy wakes the bass (and the leaves), Groove the drums
    /// (and the volcano). Beating Rex in the finale wakes everything.
    public static let jungle = WorldScript(
        world: .jungle,
        champion: .dino,
        stops: [
            WorldStop(id: .copy, round: RivalScript.dino.rounds[0], wakes: .bass),
            WorldStop(id: .groove, round: RivalScript.dino.rounds[1], wakes: .drums),
        ]
    )

    /// Ice (F21), the second world: the penguin is its champion. Its stops are the first two rounds
    /// of the penguin's battle, one at a time: Copy wakes the bass (and the ice), Groove the drums
    /// (and the northern lights, which went dark). Beating the penguin wakes everything.
    public static let ice = WorldScript(
        world: .ice,
        champion: .penguin,
        stops: [
            WorldStop(id: .copy, round: RivalScript.penguin.rounds[0], wakes: .bass),
            WorldStop(id: .groove, round: RivalScript.penguin.rounds[1], wakes: .drums),
        ]
    )
}
