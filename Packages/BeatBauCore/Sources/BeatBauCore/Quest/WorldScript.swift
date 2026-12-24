import AvatarKit
import Foundation
import WorldKit

/// A stop on a world's path (F21): one round with the world's champion. Passed, it earns its
/// stars and opens the next step; since D20 the world is whole from the start, so nothing wakes.
public struct WorldStop: Equatable, Sendable {
    public let id: StopID
    public let round: BattleRound

    public init(id: StopID, round: BattleRound) {
        self.id = id
        self.round = round
    }
}

/// The Show (F24): a world's practice field, beside its path. The child builds an 8-count from
/// the world's cards and their own dancer dances it. Nothing is judged and nothing waits for it:
/// the finale opens after the stops alone. The first dance there that plays to its end is recorded
/// as the stop `StopID.show`: its stone's tick.
public struct WorldShow: Equatable, Sendable {
    /// The world's cards: the practice field's tray, in order. Core moves only, so every dancer
    /// dances them; the champion's own move stays the finale's prize.
    public let moves: [MoveID]

    public init(moves: [MoveID]) {
        self.moves = moves
    }
}

/// A visit to a world's Show: the world and its Show.
public struct ShowVisit: Equatable, Sendable {
    public let world: WorldID
    public let show: WorldShow

    public init(world: WorldID, show: WorldShow) {
        self.world = world
        self.show = show
    }
}

/// A place on a world's path: one of its stops, or the finale against its champion.
public enum WorldStep: Hashable, Sendable {
    case stop(StopID)
    case finale
}

/// What a battle is for (F21).
public enum BattleGoal: Equatable, Sendable {
    /// The world's finale: beating the champion wins its dancer and its own move.
    case champion
    /// A stop on the path: passing it earns its stars and opens the next step.
    case stop(StopID)
}

/// A battle to open: its script and what it is for. It plays in its world, whole from the start
/// (D20).
public struct WorldBattle: Equatable, Sendable {
    public let script: RivalScript
    public let goal: BattleGoal

    public init(script: RivalScript, goal: BattleGoal) {
        self.script = script
        self.goal = goal
    }
}

/// Why a world's script can't be played.
public enum WorldScriptError: Error, Equatable {
    case noStops
    case stopTwice(StopID)
    /// The champion battles in another world than this one.
    case championElsewhere
    /// The finale has a phrase the child already danced at this stop, so it would look as if the
    /// quest started over (I-045).
    case finaleRepeatsStop(StopID)
    /// The Show has no cards to dance.
    case showWithoutMoves
    /// A card is twice on the Show's tray.
    case showMoveTwice(MoveID)
    /// The Show offers a move that isn't a core move (or one this app version doesn't know).
    case showNotCoreMove(MoveID)
}

/// A world as data (D16, F21, `docs/worlds_plan.md` §3): its champion, who is its boss, and the
/// stops on its path, in order. A stop is one round with the champion; the finale is the champion's
/// own battle, with a round no stop had, so the path is a plain 1-2-3 that never seems to start over
/// (I-045). Beside the path, its Show (F24).
public struct WorldScript: Equatable, Sendable {
    public let world: WorldID
    public let champion: RivalScript
    public let stops: [WorldStop]
    /// The world's practice field, beside its path; `nil` for a world without one.
    public let show: WorldShow?

    /// The bar under a stop's win: the world plays it once, at once. The champion doesn't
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

    /// The battle for a step; `nil` for a stop this world doesn't have.
    public func battle(for step: WorldStep) -> WorldBattle? {
        switch step {
        case .finale:
            return WorldBattle(script: champion, goal: .champion)
        case let .stop(id):
            guard let stop = stop(id) else { return nil }
            return WorldBattle(script: script(for: stop), goal: .stop(stop.id))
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
        let finalePhrases = champion.rounds.map(\.phrase)
        if let repeated = stops.first(where: { finalePhrases.contains($0.round.phrase) }) {
            throw WorldScriptError.finaleRepeatsStop(repeated.id)
        }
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
    /// The jungle (F21), the first world: Rex the dino is its champion. Copy 4 counts (shown twice),
    /// then Groove 8 counts (5 beats hit pass), then the finale. Its Show (F24) offers the moves of
    /// Rex's phrases.
    public static let jungle = WorldScript(
        world: .jungle,
        champion: .dino,
        stops: [
            WorldStop(id: .copy, round: .copy([.stomp, .clap, .stomp, .clap], timesShown: 2)),
            WorldStop(id: .groove, round: .groove([.stomp, .clap, .stomp, .clap, .jump, .spin], passHits: 5)),
        ],
        show: WorldShow(moves: [.stomp, .clap, .jump, .spin])
    )

    /// Ice (F21), the second world: the penguin is its champion. Copy 4 counts (shown twice) ending in
    /// a long wave, then Groove 8 counts (5 beats hit pass), then the finale. Its Show (F24) leans on
    /// the long cards, as Ice does.
    public static let ice = WorldScript(
        world: .ice,
        champion: .penguin,
        stops: [
            WorldStop(id: .copy, round: .copy([.sway, .clap, .wave], timesShown: 2)),
            WorldStop(id: .groove, round: .groove([.sway, .clap, .wave, .spin, .jump], passHits: 5)),
        ],
        show: WorldShow(moves: [.sway, .clap, .wave, .shake, .spin])
    )

    /// Candy (F25), the third world: the gingerbread man is its champion. Copy 4 counts (shown twice),
    /// then Groove 8 counts, that phrase twice over with a new ending, a little harder than before (6
    /// beats hit pass), then the finale. Its Show (F24) starts with the jump, since he is the one who
    /// hops.
    public static let candy = WorldScript(
        world: .candy,
        champion: .gingerbread,
        stops: [
            WorldStop(id: .copy, round: .copy([.clap, .stomp, .jump], timesShown: 2)),
            WorldStop(id: .groove, round: .groove([.clap, .stomp, .jump, .clap, .stomp, .spin], passHits: 6)),
        ],
        show: WorldShow(moves: [.jump, .clap, .stomp, .spin, .shake])
    )

    /// Clouds (F16), the fourth world: the unicorn is its champion. Copy 6 counts, then Groove 8
    /// counts, that phrase with a new ending (5 beats hit pass: the drum has no help for a child who
    /// misses, I-030), then the finale. Its Show (F24) offers the moves of the unicorn's phrases.
    public static let clouds = WorldScript(
        world: .clouds,
        champion: .unicorn,
        stops: [
            WorldStop(id: .copy, round: .copy([.stomp, .clap, .spin, .stomp, .clap])),
            WorldStop(id: .groove, round: .groove([.stomp, .clap, .spin, .stomp, .clap, .jump], passHits: 5)),
        ],
        show: WorldShow(moves: [.stomp, .clap, .spin, .sway, .jump])
    )
}
