import AvatarKit
import Foundation

/// What happens in a battle, as the battle's store reports it.
public enum BattleEvent: Equatable, Sendable {
    /// The rival's performance ended: the show-off or the round's phrase.
    case demoEnded
    /// The child pressed ▶ on their turn: in Copy with a card on every answer count, in Groove
    /// when ready to drum.
    case answerSubmitted
    /// The child's dancer finished dancing the answer (Copy).
    case performanceEnded
    /// The child's dancer finished the rival's phrase; the drum hit this many beats (Groove).
    case grooveEnded(hits: Int)
    /// The rival's reaction is over.
    case reactionEnded
    /// A performance stopped before its end: the system stopped the audio, or the battle was stopped.
    case interrupted
}

public enum BattleError: Error, Equatable {
    /// The event can't happen in this phase; nothing changed.
    case unexpected(BattleEvent, phase: Battle.Phase)
    /// ▶ in a Copy round needs a card on every answer count.
    case answerIncomplete
    /// Answer cards change only on the child's turn in a Copy round.
    case answerIsClosed
}

/// The rules of one battle against a rival, as a pure state machine (docs/quest_plan.md §3):
///
///     intro → rivalDemo → childTurn → childPlays → reaction(amazed | wobble) → … → victory(stars)
///
/// The rival shows off once, then each round: the rival dances the phrase, the child answers
/// (Copy: builds it on the answer train; Groove: drums while their dancer dances it) and the
/// rival reacts. Amazed moves on to the next round, or to the victory after the last. A wobble
/// lets the child try again with their cards kept; in Copy the first wrong count lights up as a
/// hint, and after two misses the rival shows the phrase two counts shorter (never shorter than
/// two). There is no losing: no failure state, no timer, no lives.
///
/// The battle's store drives it: it plays `rivalRoutine` and `childRoutine` with a
/// `PerformancePlayer` and reports what happened with `handle(_:)`.
public struct Battle: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        /// The rival shows off (`RivalScript.showOff`).
        case intro
        /// The rival dances the round's phrase.
        case rivalDemo
        /// Copy: the child builds the answer. Groove: the drum waits for ▶.
        case childTurn
        /// The child's dancer performs: the answer (Copy), or the rival's phrase while the child
        /// drums (Groove).
        case childPlays
        /// No music: the rival reacts to the child's turn.
        case reaction(Reaction)
        /// The battle is won; the rival joins the child's crew.
        case victory(stars: Int)
    }

    public enum Reaction: Equatable, Sendable {
        /// The child passed the round.
        case amazed
        /// A funny wobble: try again.
        case wobble
    }

    /// Misses in one Copy round before the rival shows a shorter phrase.
    public static let missesBeforeShorter = 2
    /// How many counts shorter the phrase gets.
    public static let shortenBy = 2
    /// The phrase never gets shorter than this.
    public static let shortestPhrase = 2

    public let script: RivalScript
    public private(set) var phase = Phase.intro
    /// The round being battled, counted from 0.
    public private(set) var roundIndex = 0
    /// How many counts the child answers in this round: the phrase's length, shorter after misses.
    public private(set) var answerCounts: Int
    /// The child's answer in this round (Copy).
    public private(set) var answer: AnswerTrain
    /// The count lit up after a wrong answer, until the child takes its card off or tries again.
    public private(set) var hint: Int?
    /// Hints shown in the whole battle (each wrong Copy answer shows one).
    public private(set) var hints = 0
    /// Groove rounds tried again in the whole battle.
    public private(set) var retries = 0

    private var missesThisRound = 0
    private let showOffRoutine: Routine
    private var phraseRoutine: Routine

    /// Throws `RivalScriptError` when the script breaks a rule (`RivalScript.validate`).
    public init(script: RivalScript, catalog: MoveCatalog = .standard) throws {
        try script.validate(catalog: catalog)
        guard let first = script.rounds.first else { throw RivalScriptError.noRounds }
        self.script = script
        self.answerCounts = first.phrase.count
        self.answer = try AnswerTrain(counts: first.phrase.count)
        self.showOffRoutine = try Self.routine(showing: script.showOff)
        self.phraseRoutine = try Self.routine(showing: first.phrase, times: first.timesShown)
    }

    // MARK: - What is danced

    public var round: BattleRound {
        script.rounds[roundIndex]
    }

    /// The phrase the child answers now: the round's phrase, shortened after misses.
    public var phrase: [MoveID] {
        Array(round.phrase.prefix(answerCounts))
    }

    /// What the rival dances now: the show-off in the intro, otherwise the round's phrase as
    /// often as it is shown.
    public var rivalRoutine: Routine {
        phase == .intro ? showOffRoutine : phraseRoutine
    }

    /// The stars won, as soon as the last round is passed: already during the rival's last
    /// amazement, so the win can be saved the moment it happens, and at the victory. `nil` before.
    public var earnedStars: Int? {
        switch phase {
        case let .victory(stars):
            stars
        case .reaction(.amazed) where roundIndex == script.rounds.count - 1:
            Stars.earned(hints: hints, retries: retries)
        default:
            nil
        }
    }

    /// What the child's dancer dances on the child's turn: the answer (Copy) or the rival's
    /// phrase (Groove).
    public var childRoutine: Routine {
        switch round.kind {
        case .copy: answer.routine
        case .groove: phraseRoutine
        }
    }

    // MARK: - The answer

    /// Puts a card on the first empty answer count and returns that count. Throws
    /// `BattleError.answerIsClosed` outside the child's turn in a Copy round, and
    /// `RoutineError.full` when every answer count has a card.
    @discardableResult
    public mutating func addToAnswer(_ move: MoveID) throws -> Int {
        try requireOpenAnswer()
        return try answer.add(move)
    }

    /// Takes the card off an answer count; taking the hinted card off puts the hint out.
    public mutating func clearAnswer(at count: Int) throws {
        try requireOpenAnswer()
        try answer.clear(at: count)
        if hint == count {
            hint = nil
        }
    }

    // MARK: - Events

    /// Moves the battle on. An event that can't happen now throws, and nothing changes.
    public mutating func handle(_ event: BattleEvent) throws {
        var next = self
        try next.apply(event)
        self = next
    }

    private mutating func apply(_ event: BattleEvent) throws {
        switch (phase, event) {
        case (.intro, .demoEnded):
            phase = .rivalDemo
        case (.rivalDemo, .demoEnded):
            phase = .childTurn
        case (.childTurn, .answerSubmitted):
            try submitAnswer()
        case (.childPlays, .performanceEnded) where round.kind == .copy:
            judgeCopy()
        case let (.childPlays, .grooveEnded(hits)):
            guard case let .groove(passHits) = round.kind else {
                throw BattleError.unexpected(event, phase: phase)
            }
            judgeGroove(hits: hits, passHits: passHits)
        case let (.reaction(reaction), .reactionEnded):
            try moveOn(after: reaction)
        case (.intro, .interrupted), (.rivalDemo, .interrupted):
            // The rival dances it again when the battle goes on; nothing was missed.
            break
        case (.childPlays, .interrupted):
            // Back to the child's turn with their cards; it doesn't count as a miss.
            phase = .childTurn
        default:
            throw BattleError.unexpected(event, phase: phase)
        }
    }

    private mutating func submitAnswer() throws {
        if round.kind == .copy, !answer.isComplete {
            throw BattleError.answerIncomplete
        }
        hint = nil
        phase = .childPlays
    }

    private mutating func judgeCopy() {
        switch CopyCheck.check(answer: answer.slots, phrase: phrase) {
        case .match:
            phase = .reaction(.amazed)
        case let .wrong(firstCount):
            hint = firstCount
            hints += 1
            missesThisRound += 1
            phase = .reaction(.wobble)
        }
    }

    private mutating func judgeGroove(hits: Int, passHits: Int) {
        if hits >= passHits {
            phase = .reaction(.amazed)
        } else {
            retries += 1
            missesThisRound += 1
            phase = .reaction(.wobble)
        }
    }

    private mutating func moveOn(after reaction: Reaction) throws {
        switch reaction {
        case .amazed:
            let nextRound = roundIndex + 1
            if script.rounds.indices.contains(nextRound) {
                try startRound(nextRound)
            } else {
                phase = .victory(stars: Stars.earned(hints: hints, retries: retries))
            }
        case .wobble:
            let shortens = round.kind == .copy
                && missesThisRound >= Self.missesBeforeShorter
                && answerCounts > Self.shortestPhrase
            if shortens {
                try shortenPhrase()
            } else {
                phase = .childTurn
            }
        }
    }

    private mutating func startRound(_ index: Int) throws {
        let round = script.rounds[index]
        roundIndex = index
        answerCounts = round.phrase.count
        answer = try AnswerTrain(counts: round.phrase.count)
        phraseRoutine = try Self.routine(showing: round.phrase, times: round.timesShown)
        hint = nil
        missesThisRound = 0
        phase = .rivalDemo
    }

    /// The rival shows the phrase again, shorter; the cards that still fit stay.
    private mutating func shortenPhrase() throws {
        answerCounts = max(Self.shortestPhrase, answerCounts - Self.shortenBy)
        try answer.shorten(to: answerCounts)
        phraseRoutine = try Self.routine(showing: phrase, times: round.timesShown)
        hint = nil
        missesThisRound = 0
        phase = .rivalDemo
    }

    private func requireOpenAnswer() throws {
        guard phase == .childTurn, round.kind == .copy else {
            throw BattleError.answerIsClosed
        }
    }

    /// The moves from count 1, back to back `times` times; the rest of the bar is empty.
    private static func routine(showing moves: [MoveID], times: Int = 1) throws -> Routine {
        var routine = Routine()
        for (count, move) in Array(repeating: moves, count: times).joined().enumerated() {
            try routine.place(move, at: count)
        }
        return routine
    }
}
