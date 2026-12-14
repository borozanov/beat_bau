import AvatarKit
import Foundation

/// One round of a battle, as data.
public struct BattleRound: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        /// The child builds the rival's phrase on the answer train from memory, then dances it.
        case copy
        /// The child's dancer dances the rival's phrase while the child taps the drum on the beat;
        /// hitting at least `passHits` beats of the bar passes.
        case groove(passHits: Int)
    }

    public let kind: Kind
    /// What the rival dances, from count 1; the rest of the bar is empty. In a Copy round the child
    /// answers it count by count, so its length is the answer's length.
    public let phrase: [MoveID]
    /// How often the rival dances the phrase back to back when showing it; together they fit one
    /// bar. What the rival shows is kept apart from what the child answers (one 4-count phrase
    /// shown twice is just data).
    public let timesShown: Int

    public init(kind: Kind, phrase: [MoveID], timesShown: Int = 1) {
        self.kind = kind
        self.phrase = phrase
        self.timesShown = timesShown
    }

    public static func copy(_ phrase: [MoveID], timesShown: Int = 1) -> BattleRound {
        BattleRound(kind: .copy, phrase: phrase, timesShown: timesShown)
    }

    public static func groove(_ phrase: [MoveID], passHits: Int) -> BattleRound {
        BattleRound(kind: .groove(passHits: passHits), phrase: phrase)
    }
}

/// Why a script can't be battled. Rounds are counted from 0.
public enum RivalScriptError: Error, Equatable {
    case noRounds
    /// The victory dance must have 1 to 8 counts.
    case victoryDanceLength
    /// A phrase must have at least one count, and shown `timesShown` times it must fit one bar.
    case phraseLength(round: Int)
    /// A Groove round must pass with 1 to 8 beats hit.
    case passHits(round: Int)
    /// A Copy phrase uses core moves only, so every dancer's tray has its cards.
    case notCoreMove(round: Int, MoveID)
    /// A phrase is danced count by count, so it can't hold a long move (F20) yet.
    case longMove(round: Int, MoveID)
}

/// A rival's battle, as data: who it is, what the child wins, and its rounds (docs/quest_plan.md
/// §3.4). The numbers are tuned after the paper test (M4), in data only.
public struct RivalScript: Equatable, Sendable {
    public let rival: RivalID
    /// The dancer the rival dances as.
    public let avatar: AvatarID
    /// The dancer the child wins by beating the rival.
    public let reward: AvatarID
    /// What the rival dances when it is beaten and joins the child's crew: its own move, the
    /// prize. Never something to copy, so the child is never asked for a move without a card.
    public let victoryDance: [MoveID]
    public let rounds: [BattleRound]
    /// The colour the rival wears; `nil` for its avatar's default.
    public let skin: SkinID?

    public init(
        rival: RivalID,
        avatar: AvatarID,
        reward: AvatarID,
        victoryDance: [MoveID],
        rounds: [BattleRound],
        skin: SkinID? = nil
    ) {
        self.rival = rival
        self.avatar = avatar
        self.reward = reward
        self.victoryDance = victoryDance
        self.rounds = rounds
        self.skin = skin
    }

    /// The colour the rival wears: the script's, or its avatar's default.
    public var wornSkin: SkinID {
        skin ?? AvatarCatalog.info(for: avatar)?.defaultSkin ?? DancerSelection.starter.skin
    }

    /// Checks the rules every battle relies on, and throws the first one broken.
    public func validate(catalog: MoveCatalog = .standard) throws {
        guard !rounds.isEmpty else { throw RivalScriptError.noRounds }
        guard (1...Routine.slotCount).contains(victoryDance.count) else {
            throw RivalScriptError.victoryDanceLength
        }
        for (index, round) in rounds.enumerated() {
            try Self.validate(round, at: index, catalog: catalog)
        }
    }

    private static func validate(_ round: BattleRound, at index: Int, catalog: MoveCatalog) throws {
        let shownCounts = round.phrase.count * round.timesShown
        guard !round.phrase.isEmpty, round.timesShown >= 1, shownCounts <= Routine.slotCount else {
            throw RivalScriptError.phraseLength(round: index)
        }
        if let long = round.phrase.first(where: { catalog.card(for: $0).length != .one }) {
            throw RivalScriptError.longMove(round: index, long)
        }
        switch round.kind {
        case .copy:
            if let special = round.phrase.first(where: { catalog.info($0)?.isCore != true }) {
                throw RivalScriptError.notCoreMove(round: index, special)
            }
        case let .groove(passHits):
            guard (1...BeatClock.countsPerBar).contains(passHits) else {
                throw RivalScriptError.passHits(round: index)
            }
        }
    }
}

extension RivalScript {
    /// Rex, the dino (F14): the first rival, in green. Win, and he roars and joins the crew: the
    /// dino and its Roar card are the child's. Copy 4 counts (shown twice), Groove 8 counts (5
    /// beats hit pass), Copy 6 counts; core moves only.
    public static let dino = RivalScript(
        rival: .dino,
        avatar: .dino,
        reward: .dino,
        victoryDance: Array(repeating: .roar, count: Routine.slotCount),
        rounds: [
            .copy([.stomp, .clap, .stomp, .clap], timesShown: 2),
            .groove([.stomp, .clap, .stomp, .clap, .jump, .clap, .spin, .clap], passHits: 5),
            .copy([.jump, .stomp, .spin, .stomp, .clap, .clap]),
        ],
        skin: .leaf
    )
}
