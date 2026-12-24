import AvatarKit
import Foundation
import WorldKit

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
    /// What the rival dances, as cards in order from count 1; the rest of the bar is empty. A long
    /// card (F20) takes a pair of counts (`PhraseLayout`). In a Copy round the child answers it
    /// count by count, so its counts are the answer's length.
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
    /// The victory dance must have 1 to 8 counts, and its long cards must sit on pairs.
    case victoryDanceLength
    /// A phrase must have at least one count, and shown `timesShown` times it must fit one bar.
    case phraseLength(round: Int)
    /// A long card (F20) would start on count 2, 4, 6 or 8, shown once or again; the answer train
    /// holds long cards on 1–2, 3–4, 5–6 and 7–8 only.
    case misaligned(round: Int, MoveID)
    /// The first round must open with two one-count cards: the intro shows them going on the
    /// train one per count.
    case introNeedsShortMoves
    /// A Groove round must pass with 1 to 8 beats hit.
    case passHits(round: Int)
    /// A Copy phrase uses core moves only, so every dancer's tray has its cards.
    case notCoreMove(round: Int, MoveID)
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
    /// Where the battle takes place (D16): the rival's world, its backdrop behind both dancers and
    /// its music, fully awake. The studio for a rival without a world.
    public let world: WorldID

    public init(
        rival: RivalID,
        avatar: AvatarID,
        reward: AvatarID,
        victoryDance: [MoveID],
        rounds: [BattleRound],
        skin: SkinID? = nil,
        world: WorldID = .studio
    ) {
        self.rival = rival
        self.avatar = avatar
        self.reward = reward
        self.victoryDance = victoryDance
        self.rounds = rounds
        self.skin = skin
        self.world = world
    }

    /// The colour the rival wears: the script's, or its avatar's default.
    public var wornSkin: SkinID {
        skin ?? AvatarCatalog.info(for: avatar)?.defaultSkin ?? DancerSelection.starter.skin
    }

    /// Checks the rules every battle relies on, and throws the first one broken.
    public func validate(catalog: MoveCatalog = .standard) throws {
        guard let first = rounds.first else { throw RivalScriptError.noRounds }
        let victory = PhraseLayout.placements(of: victoryDance, catalog: catalog)
        guard (1...Routine.slotCount).contains(PhraseLayout.countTotal(of: victory)),
              PhraseLayout.firstMisaligned(in: victory) == nil else {
            throw RivalScriptError.victoryDanceLength
        }
        for (index, round) in rounds.enumerated() {
            try Self.validate(round, at: index, catalog: catalog)
        }
        let introCards = first.phrase.prefix(Battle.Intro.rivalCounts.count)
        guard introCards.allSatisfy({ catalog.card(for: $0).length == .one }) else {
            throw RivalScriptError.introNeedsShortMoves
        }
    }

    private static func validate(_ round: BattleRound, at index: Int, catalog: MoveCatalog) throws {
        let shown = PhraseLayout.placements(of: round.phrase, times: round.timesShown, catalog: catalog)
        guard !round.phrase.isEmpty, round.timesShown >= 1,
              PhraseLayout.countTotal(of: shown) <= Routine.slotCount else {
            throw RivalScriptError.phraseLength(round: index)
        }
        if let misaligned = PhraseLayout.firstMisaligned(in: shown) {
            throw RivalScriptError.misaligned(round: index, misaligned.move)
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
    /// Rex, the dino (F14): the first rival, in green, in his jungle (F22). Win, and he roars and joins the crew: the
    /// dino and its Roar card are the child's. Copy 4 counts (shown twice), Groove 8 counts (5
    /// beats hit pass), Copy 6 counts; core moves only. Jump and spin are long cards (F20), so
    /// round 3 is four cards on six counts (owner, 2026-12-15).
    public static let dino = RivalScript(
        rival: .dino,
        avatar: .dino,
        reward: .dino,
        victoryDance: Array(repeating: .roar, count: Routine.slotCount),
        rounds: [
            .copy([.stomp, .clap, .stomp, .clap], timesShown: 2),
            .groove([.stomp, .clap, .stomp, .clap, .jump, .spin], passHits: 5),
            .copy([.jump, .stomp, .clap, .spin]),
        ],
        skin: .leaf,
        world: .jungle
    )

    /// The penguin (F15), Ice's champion (F21): the second rival, in a berry-coloured hat and
    /// scarf, which stand out against the ice. Win, and it waddles and joins the crew: the penguin
    /// and its Waddle card are the child's. Ice is slow, for little siblings too, so its phrases
    /// lean on long cards (F20, `docs/worlds_plan.md` §4): Copy 4 counts (shown twice) ending in a
    /// long wave, Groove 8 counts (5 beats hit pass), Copy 6 counts with a long shake and spin;
    /// core moves only.
    public static let penguin = RivalScript(
        rival: .penguin,
        avatar: .penguin,
        reward: .penguin,
        victoryDance: Array(repeating: .waddle, count: Routine.slotCount),
        rounds: [
            .copy([.sway, .clap, .wave], timesShown: 2),
            .groove([.sway, .clap, .wave, .spin, .jump], passHits: 5),
            .copy([.clap, .stomp, .shake, .spin]),
        ],
        skin: .berry,
        world: .ice
    )

    /// The gingerbread man (F25), Candy's champion: the third rival, in a blue bow tie, which
    /// stands out against the biscuit and the pink hills. Win, and he dances his Cookie Hop and
    /// joins the crew: he and its card are the child's. He is the one who hops, so every round has
    /// a jump: Copy 4 counts (shown twice), Groove 8 counts, that phrase twice over with a new
    /// ending, a little harder than before (6 beats hit pass), Copy 6 counts; core moves only.
    public static let gingerbread = RivalScript(
        rival: .gingerbread,
        avatar: .gingerbread,
        reward: .gingerbread,
        // A long card (F20): four fill the bar.
        victoryDance: Array(repeating: .cookieHop, count: Routine.slotCount / MoveLength.two.counts),
        rounds: [
            .copy([.clap, .stomp, .jump], timesShown: 2),
            .groove([.clap, .stomp, .jump, .clap, .stomp, .spin], passHits: 6),
            .copy([.jump, .sway, .clap, .shake]),
        ],
        skin: .ocean,
        world: .candy
    )

    /// The unicorn (F16), Clouds' champion: the fourth rival, with a pink star and pink hooves, which
    /// stand out against the blue sky and the pale clouds. Win, and it gallops and joins the crew: it
    /// and its Gallop card are the child's. Its phrases are the longest so far, but each comes back to
    /// the two moves it opened with, like a refrain, so there is less to remember than it seems: Copy
    /// 6 counts, Groove 8 counts, that phrase with a new ending (5 beats hit pass: the drum has no
    /// help for a child who misses, I-030), Copy 8 counts; core moves only.
    public static let unicorn = RivalScript(
        rival: .unicorn,
        avatar: .unicorn,
        reward: .unicorn,
        // A long card (F20): four fill the bar.
        victoryDance: Array(repeating: .gallop, count: Routine.slotCount / MoveLength.two.counts),
        rounds: [
            .copy([.stomp, .clap, .spin, .stomp, .clap]),
            .groove([.stomp, .clap, .spin, .stomp, .clap, .jump], passHits: 5),
            .copy([.sway, .clap, .jump, .sway, .clap, .spin]),
        ],
        skin: .berry,
        world: .clouds
    )
}
