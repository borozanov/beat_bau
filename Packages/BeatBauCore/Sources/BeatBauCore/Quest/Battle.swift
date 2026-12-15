import AvatarKit
import Foundation

/// What happens in a battle, as the battle's store reports it.
public enum BattleEvent: Equatable, Sendable {
    /// The rival's performance ended: the how-to-play intro or the round's phrase.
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
    /// "Jetzt du!" has shown; the first phrase can start.
    case readyEnded
    /// A performance stopped before its end: the system stopped the audio, or the battle was stopped.
    case interrupted
    /// The child asked to see the rival's phrase again, on their turn.
    case replayRequested
    /// The child asked for the how-to-play intro again, on their turn.
    case introRequested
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
///     [intro →] ready → rivalDemo → childTurn → childPlays → reaction(amazed | wobble) → … → victory(stars)
///
/// The first battle of a launch opens with the how-to-play intro: the rival dances two moves, the
/// cards go on the train, the child's dancer copies them, and both jump for joy. "Jetzt du!"
/// follows, and opens a later battle: the battle begins. A guided battle (until the rival is
/// beaten once) keeps the rival's cards in view; a rematch is from memory. Then each round: the rival dances the phrase, the child answers (Copy: builds it on the
/// answer train; Groove: drums while their dancer dances it) and the rival reacts. Amazed moves on
/// to the next round, or to the victory after the last, where the rival dances its own move: the
/// prize. A wobble lets the child try again with their cards kept; in Copy the first wrong count
/// lights up as a hint, the rival dances the phrase again, and after two misses it is two counts
/// shorter (never shorter than two). There is no losing: no failure state, no timer, no lives.
///
/// The battle's store drives it: it plays `rivalRoutine` and `childRoutine` with a
/// `PerformancePlayer` and reports what happened with `handle(_:)`.
public struct Battle: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        /// How to play, in one bar: the rival dances, the cards go on, the child's dancer copies,
        /// both are happy. Guided battles only.
        case intro
        /// No music: "Jetzt du!", the battle begins. After the intro, and at a rematch's start.
        case ready
        /// The rival dances the round's phrase.
        case rivalDemo
        /// Copy: the child builds the answer. Groove: the drum waits for ▶.
        case childTurn
        /// The child's dancer performs: the answer (Copy), or the rival's phrase while the child
        /// drums (Groove).
        case childPlays
        /// No music: the rival reacts to the child's turn.
        case reaction(Reaction)
        /// The battle is won; the rival dances its own move and joins the child's crew.
        case victory(stars: Int)
    }

    public enum Reaction: Equatable, Sendable {
        /// The child passed the round.
        case amazed
        /// A funny wobble: try again.
        case wobble
    }

    /// How much help the battle gives: the most at first, less as the child knows the rival.
    public enum Guidance: Equatable, Sendable {
        /// Until the rival is beaten once: the intro, the rival's cards always in view, and a
        /// small tray of only the moves in play.
        case guided
        /// Rematches, for more stars: no intro, the rival's cards hidden until a miss, the whole tray.
        case fromMemory
    }

    /// Misses in one Copy round before the rival shows a shorter phrase.
    public static let missesBeforeShorter = 2
    /// How many counts shorter the phrase gets.
    public static let shortenBy = 2
    /// The phrase never gets shorter than this.
    public static let shortestPhrase = 2
    /// The move the rival and the child's dancer dance for joy at the end of the intro.
    public static let joyMove = MoveID.jump

    public let script: RivalScript
    public let guidance: Guidance
    public private(set) var phase: Phase
    /// The round being battled, counted from 0.
    public private(set) var roundIndex = 0
    /// How many counts the child answers in this round: the phrase's length, shorter after misses.
    public private(set) var answerCounts: Int
    /// The child's answer in this round (Copy).
    public private(set) var answer: AnswerTrain
    /// The count lit up after a wrong answer, until the child takes its card off or tries again.
    public private(set) var hint: Int?
    /// The child's cards on the counts the phrase lost just now, after two misses: shown puffing
    /// away while the rival counts in to the shorter phrase, so it doesn't look like a glitch.
    /// Empty otherwise, and again once the shorter phrase has been danced.
    public private(set) var droppedAnswer: [MoveID?] = []
    /// The same lost cards on the counts they had, so a long card (F20) puffs away as one wagon.
    public private(set) var droppedAnswerPlacements: [Placement] = []
    /// Hints shown in the whole battle (each wrong Copy answer shows one).
    public private(set) var hints = 0
    /// Groove rounds tried again in the whole battle.
    public private(set) var retries = 0
    /// The intro's two moves: the first two of round 1, so the intro already shows its start.
    public let introMoves: [MoveID]

    private var missesThisRound = 0
    /// A shortened phrase keeps the rival's cards in view, though the miss count starts again.
    private var revealedAfterShortening = false
    /// Each round's phrase on the bar, shown once: its cards from count 1, a long card (F20) on a
    /// pair (`PhraseLayout`). Laid out once, with the catalog, when the battle starts.
    private let roundPlacements: [[Placement]]
    private let introRivalRoutine: Routine
    private let introChildRoutine: Routine
    private let victoryRoutine: Routine
    private var phraseRoutine: Routine

    /// `showsIntro`: open with the how-to-play intro (the first battle of a launch), or straight
    /// with "Jetzt du!". Throws `RivalScriptError` when the script breaks a rule
    /// (`RivalScript.validate`).
    public init(
        script: RivalScript,
        guidance: Guidance = .guided,
        showsIntro: Bool = true,
        catalog: MoveCatalog = .standard
    ) throws {
        try script.validate(catalog: catalog)
        guard let first = script.rounds.first, let firstMove = first.phrase.first else {
            throw RivalScriptError.noRounds
        }
        let roundPlacements = script.rounds.map { PhraseLayout.placements(of: $0.phrase, catalog: catalog) }
        let firstCounts = PhraseLayout.countTotal(of: roundPlacements[0])
        self.script = script
        self.guidance = guidance
        self.phase = showsIntro ? .intro : .ready
        self.roundPlacements = roundPlacements
        self.answerCounts = firstCounts
        self.answer = try AnswerTrain(counts: firstCounts)
        // The intro's moves are one count each (`RivalScriptError.introNeedsShortMoves`); the joy is
        // the jump, which fills the intro's last counts as one long card (F20).
        let introMoves = [firstMove, first.phrase.dropFirst().first ?? firstMove]
        self.introMoves = introMoves
        let joyLength = catalog.card(for: Self.joyMove).length
        let joy = Array(repeating: Self.joyMove, count: Intro.joyCounts.count / joyLength.counts)
        self.introRivalRoutine = try Self.routine(placing: [
            (Intro.rivalCounts.lowerBound, introMoves), (Intro.joyCounts.lowerBound, joy),
        ], catalog: catalog)
        self.introChildRoutine = try Self.routine(placing: [
            (Intro.dancerCounts.lowerBound, introMoves), (Intro.joyCounts.lowerBound, joy),
        ], catalog: catalog)
        self.victoryRoutine = try PhraseLayout.routine(of: PhraseLayout.placements(of: script.victoryDance, catalog: catalog))
        self.phraseRoutine = try PhraseLayout.routine(of: PhraseLayout.repeated(roundPlacements[0], times: first.timesShown))
    }

    // MARK: - What is danced

    public var round: BattleRound {
        script.rounds[roundIndex]
    }

    /// The phrase the child answers now, count by count (a long card on both its counts): the
    /// round's phrase, shortened after misses.
    public var phrase: [MoveID] {
        PhraseLayout.counts(of: phrasePlacements)
    }

    /// The phrase the child answers now, as cards on the bar.
    public var phrasePlacements: [Placement] {
        PhraseLayout.wholeCards(of: roundPlacements[roundIndex], within: answerCounts)
    }

    /// The rival's moves the phrase lost just now (`droppedAnswer`'s counts), count by count;
    /// empty otherwise.
    public var droppedPhrase: [MoveID] {
        PhraseLayout.counts(of: droppedPhrasePlacements)
    }

    /// The rival's cards the phrase lost just now, on the counts they had; empty otherwise.
    public var droppedPhrasePlacements: [Placement] {
        let lost = answerCounts..<(answerCounts + droppedAnswer.count)
        return roundPlacements[roundIndex].filter { lost.contains($0.start) }
    }

    /// What the rival dances now: its part of the intro, its own move at the victory, otherwise
    /// the round's phrase as often as it is shown.
    public var rivalRoutine: Routine {
        switch phase {
        case .intro: introRivalRoutine
        case .victory: victoryRoutine
        default: phraseRoutine
        }
    }

    /// What the child's dancer dances: its part of the intro, then on the child's turn the answer
    /// (Copy) or the rival's phrase (Groove).
    public var childRoutine: Routine {
        if phase == .intro {
            return introChildRoutine
        }
        switch round.kind {
        case .copy: return answer.routine
        case .groove: return phraseRoutine
        }
    }

    /// Whether the rival's phrase shows as cards: always in a guided battle, and in a rematch once
    /// the child has missed this round (the help comes back when it is needed).
    public var showsRivalCards: Bool {
        guidance == .guided || missesThisRound > 0 || revealedAfterShortening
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

    // MARK: - The answer

    /// Puts a card on the first free answer spot for its length and returns its first count.
    /// Throws `BattleError.answerIsClosed` outside the child's turn in a Copy round, and
    /// `RoutineError.full` when there is no room for it.
    @discardableResult
    public mutating func addToAnswer(_ move: MoveID, length: MoveLength = .one) throws -> Int {
        try requireOpenAnswer()
        return try answer.add(move, length: length)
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
            phase = .ready
        case (.ready, .readyEnded):
            phase = .rivalDemo
        case (.rivalDemo, .demoEnded):
            droppedAnswer = []
            droppedAnswerPlacements = []
            phase = .childTurn
        case (.childTurn, .answerSubmitted):
            try submitAnswer()
        case (.childTurn, .replayRequested):
            phase = .rivalDemo
        case (.childTurn, .introRequested):
            phase = .intro
        case (.childPlays, .performanceEnded) where round.kind == .copy:
            judgeCopy()
        case let (.childPlays, .grooveEnded(hits)):
            guard case let .groove(passHits) = round.kind else {
                throw BattleError.unexpected(event, phase: phase)
            }
            judgeGroove(hits: hits, passHits: passHits)
        case let (.reaction(reaction), .reactionEnded):
            try moveOn(after: reaction)
        case (.intro, .interrupted), (.rivalDemo, .interrupted), (.victory, .interrupted):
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
        case .wobble where round.kind == .copy:
            // The rival dances the phrase again, so the child sees what to fix.
            if missesThisRound >= Self.missesBeforeShorter, answerCounts > Self.shortestPhrase {
                try shortenPhrase()
            } else {
                phase = .rivalDemo
            }
        case .wobble:
            phase = .childTurn
        }
    }

    private mutating func startRound(_ index: Int) throws {
        let round = script.rounds[index]
        let placements = roundPlacements[index]
        roundIndex = index
        answerCounts = PhraseLayout.countTotal(of: placements)
        answer = try AnswerTrain(counts: answerCounts)
        phraseRoutine = try PhraseLayout.routine(of: PhraseLayout.repeated(placements, times: round.timesShown))
        hint = nil
        missesThisRound = 0
        revealedAfterShortening = false
        phase = .rivalDemo
    }

    /// The rival shows the phrase again, shorter; the cards that still fit stay. It ends on a whole
    /// card: a long card (F20) the cut would split goes too.
    private mutating func shortenPhrase() throws {
        let target = max(Self.shortestPhrase, answerCounts - Self.shortenBy)
        let shorter = PhraseLayout.countTotal(of: PhraseLayout.wholeCards(of: roundPlacements[roundIndex], within: target))
        droppedAnswer = Array(answer.slots.dropFirst(shorter))
        droppedAnswerPlacements = answer.routine.placements.filter { $0.start >= shorter }
        answerCounts = shorter
        try answer.shorten(to: answerCounts)
        phraseRoutine = try PhraseLayout.routine(of: PhraseLayout.repeated(phrasePlacements, times: round.timesShown))
        hint = nil
        missesThisRound = 0
        revealedAfterShortening = true
        phase = .rivalDemo
    }

    private func requireOpenAnswer() throws {
        guard phase == .childTurn, round.kind == .copy else {
            throw BattleError.answerIsClosed
        }
    }

    /// Cards back to back from each part's first count, each as long as it lasts; the rest of the
    /// bar is empty.
    private static func routine(placing parts: [(start: Int, cards: [MoveID])], catalog: MoveCatalog) throws -> Routine {
        let placements = parts.flatMap { part in
            PhraseLayout.placements(of: part.cards, catalog: catalog).map { $0.starting(at: $0.start + part.start) }
        }
        return try PhraseLayout.routine(of: placements)
    }
}

extension Battle {
    /// The how-to-play intro, one bar on the music: which counts do what.
    public enum Intro {
        /// The rival dances the two moves.
        public static let rivalCounts = 0..<2
        /// The two cards go on the train, one per count.
        public static let cardCounts = 2..<4
        /// The child's dancer dances them.
        public static let dancerCounts = 4..<6
        /// Both dance for joy.
        public static let joyCounts = 6..<8
    }
}
