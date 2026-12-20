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

/// The Show (F24): a world's practice field, beside its path. The child builds an 8-count from
/// the world's cards and their own dancer dances it. Nothing is judged and nothing waits for it:
/// the finale opens after the stops alone. The first dance there that plays to its end wakes
/// `wakes`, and is recorded as the stop `StopID.show`.
public struct WorldShow: Equatable, Sendable {
    /// The world's cards: the practice field's tray, in order. Core moves only, so every dancer
    /// dances them; the champion's own move stays the finale's prize.
    public let moves: [MoveID]
    /// The part of the world that comes back with the first dance danced to its end.
    public let wakes: WorldLayers

    public init(moves: [MoveID], wakes: WorldLayers = .melody) {
        self.moves = moves
        self.wakes = wakes
    }
}

/// A visit to a world's Show: the world, its Show, and how awake the world is as the child arrives.
public struct ShowVisit: Equatable, Sendable {
    public let world: WorldID
    public let show: WorldShow
    public let layers: WorldLayers

    public init(world: WorldID, show: WorldShow, layers: WorldLayers) {
        self.world = world
        self.show = show
        self.layers = layers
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
    /// The Show has no cards to dance.
    case showWithoutMoves
    /// A card is twice on the Show's tray.
    case showMoveTwice(MoveID)
    /// The Show offers a move that isn't a core move (or one this app version doesn't know).
    case showNotCoreMove(MoveID)
}

/// A world as data (D16, F21, `docs/worlds_plan.md` §3): its champion, who is its boss, and the
/// stops on its path, in order. A stop is one round with the champion, ending as a layer of the
/// world comes back; the finale is the champion's own battle. Beside the path, its Show (F24).
public struct WorldScript: Equatable, Sendable {
    public let world: WorldID
    public let champion: RivalScript
    public let stops: [WorldStop]
    /// The world's practice field, beside its path; `nil` for a world without one.
    public let show: WorldShow?

    /// The bar under a stop's win: the woken world plays it once, at once. The champion doesn't
    /// dance it (I-037): it stays the host, and its own move stays the finale's prize.
    public static let stopVictoryDance: [MoveID] = Array(repeating: .clap, count: Routine.slotCount)

    public init(world: WorldID, champion: RivalScript, stops: [WorldStop], show: WorldShow? = nil) {
        self.world = world
        self.champion = champion
        self.stops = stops
        self.show = show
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
        if let show {
            try Self.validate(show, catalog: catalog)
        }
    }

    private static func validate(_ show: WorldShow, catalog: MoveCatalog) throws {
        guard !show.moves.isEmpty else { throw WorldScriptError.showWithoutMoves }
        var seen: Set<MoveID> = []
        for move in show.moves {
            guard seen.insert(move).inserted else { throw WorldScriptError.showMoveTwice(move) }
            guard catalog.info(move)?.isCore == true else { throw WorldScriptError.showNotCoreMove(move) }
        }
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
    /// (and the volcano). Its Show (F24) offers the moves of Rex's phrases and wakes the melody (and
    /// the flowers). Beating Rex in the finale wakes everything.
    public static let jungle = WorldScript(
        world: .jungle,
        champion: .dino,
        stops: [
            WorldStop(id: .copy, round: RivalScript.dino.rounds[0], wakes: .bass),
            WorldStop(id: .groove, round: RivalScript.dino.rounds[1], wakes: .drums),
        ],
        show: WorldShow(moves: [.stomp, .clap, .jump, .spin])
    )

    /// Ice (F21), the second world: the penguin is its champion. Its stops are the first two rounds
    /// of the penguin's battle, one at a time: Copy wakes the bass (and the ice), Groove the drums
    /// (and the northern lights, which went dark). Its Show (F24) leans on the long cards, as Ice
    /// does, and wakes the melody (and the stars). Beating the penguin wakes everything.
    public static let ice = WorldScript(
        world: .ice,
        champion: .penguin,
        stops: [
            WorldStop(id: .copy, round: RivalScript.penguin.rounds[0], wakes: .bass),
            WorldStop(id: .groove, round: RivalScript.penguin.rounds[1], wakes: .drums),
        ],
        show: WorldShow(moves: [.sway, .clap, .wave, .shake, .spin])
    )
}
