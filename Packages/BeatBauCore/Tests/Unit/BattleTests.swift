import AvatarKit
import Testing
@testable import BeatBauCore

struct BattleTests {
    private static let copyFour: [MoveID] = [.stomp, .clap, .stomp, .clap]
    private static let groove: [MoveID] = [.stomp, .clap, .stomp, .clap, .sway, .clap, .stepTouch, .clap]
    /// One-count moves only, so the count-by-count rules are tested on their own; long cards (F20)
    /// have tests of their own.
    private static let copySix: [MoveID] = [.sway, .stomp, .stepTouch, .stomp, .clap, .clap]
    private static let passHits = 5

    /// Like the dino's script, but the tests' own, so tuning the dino doesn't change them.
    private static let script = RivalScript(
        rival: .dino,
        avatar: .dino,
        reward: .dino,
        victoryDance: [.roar, .roar],
        rounds: [.copy(copyFour), .groove(groove, passHits: passHits), .copy(copySix)]
    )

    private func makeBattle(script: RivalScript = Self.script) throws -> Battle {
        try Battle(script: script)
    }

    /// A battle at the child's turn in round 1 (Copy, 4 counts).
    private func battleAtFirstTurn() throws -> Battle {
        var battle = try makeBattle()
        try battle.toChildTurn()
        return battle
    }

    // MARK: - Starting

    @Test func test_init_whenGuided_opensWithTheIntro() throws {
        // Act
        let battle = try makeBattle()

        // Assert
        #expect(battle.phase == .intro)
    }

    @Test func test_init_withoutTheIntro_opensWithJetztDu() throws {
        // Act: a rematch in the same launch; the intro was seen, so "Jetzt du!" opens it.
        let battle = try Battle(script: Self.script, guidance: .fromMemory, showsIntro: false)

        // Assert
        #expect(battle.phase == .ready)
    }

    /// The first battle of a launch shows the intro even after Rex was beaten in an earlier one.
    @Test func test_init_whenFromMemoryWithTheIntro_opensWithTheIntro() throws {
        // Act
        let battle = try Battle(script: Self.script, guidance: .fromMemory, showsIntro: true)

        // Assert
        #expect(battle.phase == .intro && battle.guidance == .fromMemory)
    }

    @Test func test_init_whenGuidedWithoutTheIntro_opensWithJetztDu() throws {
        // Act: not beaten yet, but the intro was seen earlier in this launch.
        let battle = try Battle(script: Self.script, guidance: .guided, showsIntro: false)

        // Assert
        #expect(battle.phase == .ready && battle.guidance == .guided)
    }

    // MARK: - "Jetzt du!" between the intro and the first phrase

    @Test func test_handle_whenIntroEnds_showsJetztDu() throws {
        // Arrange
        var battle = try makeBattle()

        // Act
        try battle.handle(.demoEnded)

        // Assert
        #expect(battle.phase == .ready)
    }

    @Test func test_handle_whenJetztDuEnds_rivalDancesTheFirstPhrase() throws {
        // Arrange
        var battle = try makeBattle()
        try battle.handle(.demoEnded)

        // Act
        try battle.handle(.readyEnded)

        // Assert
        #expect(battle.phase == .rivalDemo && battle.roundIndex == 0)
    }

    /// The intro asked for again with ? ends the same way: "Jetzt du!", then the round's phrase.
    @Test func test_handle_whenTheIntroAskedForAgainEnds_showsJetztDu() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.handle(.introRequested)

        // Act
        try battle.handle(.demoEnded)

        // Assert
        #expect(battle.phase == .ready)
    }

    @Test func test_handle_whenJetztDuEndsOnTheChildsTurn_throwsAndChangesNothing() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        let before = battle

        // Act
        #expect(throws: BattleError.unexpected(.readyEnded, phase: .childTurn)) {
            try battle.handle(.readyEnded)
        }

        // Assert
        #expect(battle == before)
    }

    @Test func test_init_whenScriptIsInvalid_throws() {
        // Arrange
        let script = RivalScript(rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar], rounds: [])

        // Act & Assert
        #expect(throws: RivalScriptError.noRounds) { try Battle(script: script) }
    }

    // MARK: - The intro

    @Test func test_rivalRoutine_inTheIntro_dancesTwoMovesThenJumpsForJoy() throws {
        // Arrange: the first two moves of round 1, never the rival's own move.
        let battle = try makeBattle()

        // Act
        let routine = battle.rivalRoutine

        // Assert
        #expect(routine.slots == [.stomp, .clap, nil, nil, nil, nil, .jump, .jump])
    }

    @Test func test_childRoutine_inTheIntro_copiesThemThenJumpsForJoy() throws {
        // Arrange
        let battle = try makeBattle()

        // Act
        let routine = battle.childRoutine

        // Assert
        #expect(routine.slots == [nil, nil, nil, nil, .stomp, .clap, .jump, .jump])
    }

    @Test func test_introMoves_whenFirstPhraseHasOneMove_showsItTwice() throws {
        // Arrange
        let script = RivalScript(rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar], rounds: [.copy([.clap])])

        // Act
        let battle = try makeBattle(script: script)

        // Assert
        #expect(battle.introMoves == [.clap, .clap])
    }

    @Test func test_handle_whenIntroIsAskedForOnTheChildsTurn_showsItAgain() throws {
        // Arrange
        var battle = try battleAtFirstTurn()

        // Act
        try battle.handle(.introRequested)

        // Assert
        #expect(battle.phase == .intro)
    }

    @Test func test_handle_whenIntroIsAskedForWhileRivalDances_throws() throws {
        // Arrange
        var battle = try makeBattle()
        try battle.toFirstPhrase()

        // Act & Assert
        #expect(throws: BattleError.unexpected(.introRequested, phase: .rivalDemo)) {
            try battle.handle(.introRequested)
        }
    }

    @Test func test_handle_whenRepeatedIntroEnds_showsJetztDuThenThePhraseWithTheCardsKept() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.answer([.stomp, .clap])
        try battle.handle(.introRequested)
        try battle.handle(.demoEnded)

        // Act
        try battle.handle(.readyEnded)

        // Assert
        #expect(battle.phase == .rivalDemo && battle.answer.slots == [.stomp, .clap, nil, nil])
    }

    // MARK: - The rival shows the phrase

    @Test func test_rivalRoutine_whenShowingPhrase_isThePhraseFromCountOne() throws {
        // Arrange
        var battle = try makeBattle()
        try battle.toFirstPhrase()

        // Act
        let routine = battle.rivalRoutine

        // Assert
        #expect(routine.slots == [.stomp, .clap, .stomp, .clap, nil, nil, nil, nil])
    }

    @Test func test_rivalRoutine_whenPhraseIsShownTwice_dancesItTwice() throws {
        // Arrange
        let script = RivalScript(
            rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar],
            rounds: [.copy([.stomp, .clap, .sway, .clap], timesShown: 2)]
        )
        var battle = try makeBattle(script: script)
        try battle.toFirstPhrase()

        // Act
        let routine = battle.rivalRoutine

        // Assert
        #expect(routine.slots == [.stomp, .clap, .sway, .clap, .stomp, .clap, .sway, .clap])
    }

    @Test func test_handle_whenPhraseEnded_isTheChildsTurn() throws {
        // Arrange
        var battle = try makeBattle()
        try battle.toFirstPhrase()

        // Act
        try battle.handle(.demoEnded)

        // Assert
        #expect(battle.phase == .childTurn)
    }

    @Test func test_answer_whenChildsTurnStarts_hasOneEmptyCountPerPhraseCount() throws {
        // Act
        let battle = try battleAtFirstTurn()

        // Assert
        #expect(battle.answer.slots == [nil, nil, nil, nil])
    }

    // MARK: - Building the answer

    @Test func test_addToAnswer_whenChildsTurn_putsCardOnFirstEmptyCount() throws {
        // Arrange
        var battle = try battleAtFirstTurn()

        // Act
        let landedOn = try battle.addToAnswer(.stomp)

        // Assert
        #expect(landedOn == 0 && battle.answer.slots == [.stomp, nil, nil, nil])
    }

    @Test func test_addToAnswer_whenAnswerIsFull_throwsFull() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.answer(Self.copyFour)

        // Act & Assert
        #expect(throws: RoutineError.full) { try battle.addToAnswer(.jump) }
    }

    @Test func test_addToAnswer_whenRivalIsDancing_throws() throws {
        // Arrange
        var battle = try makeBattle()
        try battle.toFirstPhrase()

        // Act & Assert
        #expect(throws: BattleError.answerIsClosed) { try battle.addToAnswer(.stomp) }
    }

    @Test func test_clearAnswer_whenCountHasCard_takesItOff() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.addToAnswer(.stomp)

        // Act
        try battle.clearAnswer(at: 0)

        // Assert
        #expect(battle.answer.slots == [nil, nil, nil, nil])
    }

    // MARK: - The child plays the answer (Copy)

    @Test func test_handle_whenAnswerIsIncomplete_throwsAndStaysOnTheChildsTurn() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.answer([.stomp, .clap, .stomp])

        // Act
        #expect(throws: BattleError.answerIncomplete) { try battle.handle(.answerSubmitted) }

        // Assert
        #expect(battle.phase == .childTurn)
    }

    @Test func test_handle_whenCompleteAnswerIsSubmitted_childPlays() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.answer(Self.copyFour)

        // Act
        try battle.handle(.answerSubmitted)

        // Assert
        #expect(battle.phase == .childPlays)
    }

    @Test func test_childRoutine_whenCopying_isTheAnswer() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.answer([.clap, .clap, .stomp, .stomp])

        // Act
        let routine = battle.childRoutine

        // Assert
        #expect(routine.slots == [.clap, .clap, .stomp, .stomp, nil, nil, nil, nil])
    }

    @Test func test_handle_whenRightAnswerWasDanced_rivalIsAmazed() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit(Self.copyFour)

        // Act
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.phase == .reaction(.amazed))
    }

    @Test func test_handle_whenWrongAnswerWasDanced_rivalWobbles() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit([.stomp, .clap, .sway, .clap])

        // Act
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.phase == .reaction(.wobble))
    }

    @Test func test_handle_whenWrongAnswerWasDanced_lightsFirstWrongCount() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit([.stomp, .stepTouch, .sway, .clap])

        // Act
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.hint == 1)
    }

    @Test func test_handle_whenWrongAnswerWasDanced_countsAHint() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit([.stomp, .stepTouch, .sway, .clap])

        // Act
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.hints == 1 && battle.retries == 0)
    }

    @Test func test_handle_whenCopyWobbleEnded_rivalDancesThePhraseAgain() throws {
        // Arrange: the child sees again what to copy.
        var battle = try battleAtFirstTurn()
        try battle.miss([.stomp, .stepTouch, .stomp, .clap])

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.phase == .rivalDemo && battle.phrase == Self.copyFour)
    }

    @Test func test_handle_whenPhraseWasDancedAgain_childTriesAgainWithTheirCards() throws {
        // Arrange: nothing takes the child's cards away, and the hint stays lit.
        var battle = try battleAtFirstTurn()
        try battle.miss([.stomp, .stepTouch, .stomp, .clap])
        try battle.handle(.reactionEnded)

        // Act
        try battle.handle(.demoEnded)

        // Assert
        #expect(battle.phase == .childTurn && battle.answer.slots == [.stomp, .stepTouch, .stomp, .clap] && battle.hint == 1)
    }

    @Test func test_handle_whenChildAsksToWatchAgain_rivalDancesThePhraseAgain() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.answer([.stomp])

        // Act
        try battle.handle(.replayRequested)

        // Assert
        #expect(battle.phase == .rivalDemo && battle.answer.slots == [.stomp, nil, nil, nil])
    }

    @Test func test_handle_whenAskingToWatchAgainWhileChildPlays_throws() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit(Self.copyFour)

        // Act & Assert
        #expect(throws: BattleError.unexpected(.replayRequested, phase: .childPlays)) {
            try battle.handle(.replayRequested)
        }
    }

    // MARK: - The rival's cards in view

    @Test func test_showsRivalCards_whenGuided_isTrue() throws {
        // Act
        let battle = try battleAtFirstTurn()

        // Assert
        #expect(battle.showsRivalCards)
    }

    @Test func test_showsRivalCards_inARematchBeforeAMiss_isFalse() throws {
        // Arrange: from memory, for more stars.
        var battle = try Battle(script: Self.script, guidance: .fromMemory)

        // Act
        try battle.toChildTurn()

        // Assert
        #expect(!battle.showsRivalCards)
    }

    @Test func test_showsRivalCards_inARematchAfterAMiss_isTrue() throws {
        // Arrange: the help comes back when it is needed.
        var battle = try Battle(script: Self.script, guidance: .fromMemory)
        try battle.toChildTurn()

        // Act
        try battle.miss([.clap, .clap, .clap, .clap])

        // Assert
        #expect(battle.showsRivalCards)
    }

    @Test func test_showsRivalCards_inARematchAfterTheShorterPhrase_staysTrue() throws {
        // Arrange
        var battle = try Battle(script: Self.script, guidance: .fromMemory)
        try battle.toChildTurn()
        try battle.missTwice([.clap, .clap, .clap, .clap])

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.answerCounts == 2 && battle.showsRivalCards)
    }

    @Test func test_showsRivalCards_inARematchsNextRound_isFalseAgain() throws {
        // Arrange
        var battle = try Battle(script: Self.script, guidance: .fromMemory)
        try battle.toChildTurn()
        try battle.miss([.clap, .clap, .stomp, .clap])
        try battle.retryAfterWobble()
        try battle.clearAnswer(at: 0)
        try battle.addToAnswer(.stomp)
        try battle.handle(.answerSubmitted)
        try battle.handle(.performanceEnded)

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.roundIndex == 1 && !battle.showsRivalCards)
    }

    @Test func test_clearAnswer_whenTakingTheHintedCardOff_putsTheHintOut() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.miss([.stomp, .stepTouch, .stomp, .clap])
        try battle.retryAfterWobble()

        // Act
        try battle.clearAnswer(at: 1)

        // Assert
        #expect(battle.hint == nil)
    }

    @Test func test_handle_whenFixedAnswerIsSubmitted_putsTheHintOut() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.miss([.stomp, .stepTouch, .stomp, .clap])
        try battle.retryAfterWobble()
        try battle.clearAnswer(at: 1)
        try battle.addToAnswer(.clap)

        // Act
        try battle.handle(.answerSubmitted)

        // Assert
        #expect(battle.hint == nil)
    }

    // MARK: - Shorter after two misses

    @Test func test_handle_whenSecondMissEnded_rivalShowsPhraseTwoCountsShorter() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.missTwice([.clap, .clap, .clap, .clap])

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.phase == .rivalDemo && battle.phrase == [.stomp, .clap])
    }

    @Test func test_rivalRoutine_whenPhraseIsShorter_dancesTheShorterPhrase() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.missTwice([.clap, .clap, .clap, .clap])
        try battle.handle(.reactionEnded)

        // Act
        let routine = battle.rivalRoutine

        // Assert
        #expect(routine.slots == [.stomp, .clap, nil, nil, nil, nil, nil, nil])
    }

    @Test func test_answer_whenPhraseGetsShorter_keepsTheCardsThatStillFit() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.missTwice([.stomp, .stomp, .clap, .clap])

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.answer.slots == [.stomp, .stomp])
    }

    @Test func test_handle_whenPhraseIsAlreadyTwoCounts_staysTwoCounts() throws {
        // Arrange: shortened once to two counts, then missed twice more.
        var battle = try battleAtFirstTurn()
        try battle.missTwice([.clap, .clap, .clap, .clap])
        try battle.handle(.reactionEnded)
        try battle.handle(.demoEnded)
        try battle.missTwice([])

        // Act
        try battle.handle(.reactionEnded)

        // Assert: the rival dances the two counts again, no shorter.
        #expect(battle.phase == .rivalDemo && battle.answerCounts == 2)
    }

    @Test func test_handle_whenSixCountPhraseIsMissedTwice_shortensToFour() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)
        try battle.missTwice([.clap, .clap, .clap, .clap, .clap, .clap])

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.answerCounts == 4)
    }

    // MARK: - The next round

    @Test func test_handle_whenAmazementEnded_rivalShowsNextRound() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit(Self.copyFour)
        try battle.handle(.performanceEnded)

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.phase == .rivalDemo && battle.roundIndex == 1)
    }

    @Test func test_handle_whenNextRoundStarts_answerAndHintStartAfresh() throws {
        // Arrange: a miss in round 1, then a win.
        var battle = try battleAtFirstTurn()
        try battle.miss([.clap, .clap, .stomp, .clap])
        try battle.retryAfterWobble()
        try battle.clearAnswer(at: 0)
        try battle.addToAnswer(.stomp)
        try battle.handle(.answerSubmitted)
        try battle.handle(.performanceEnded)

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.hint == nil && battle.answer.slots.allSatisfy { $0 == nil })
    }

    // MARK: - Groove

    @Test func test_handle_whenReadyToDrum_childPlaysWithoutCards() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)

        // Act
        try battle.handle(.answerSubmitted)

        // Assert
        #expect(battle.phase == .childPlays)
    }

    @Test func test_childRoutine_whenGrooving_isTheRivalsPhrase() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)

        // Act
        let routine = battle.childRoutine

        // Assert
        #expect(routine.slots == Self.groove)
    }

    @Test func test_handle_whenEnoughBeatsWereHit_rivalIsAmazed() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.handle(.answerSubmitted)

        // Act
        try battle.handle(.grooveEnded(hits: Self.passHits))

        // Assert
        #expect(battle.phase == .reaction(.amazed))
    }

    @Test func test_handle_whenTooFewBeatsWereHit_rivalWobblesAndCountsARetry() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.handle(.answerSubmitted)

        // Act
        try battle.handle(.grooveEnded(hits: Self.passHits - 1))

        // Assert
        #expect(battle.phase == .reaction(.wobble) && battle.retries == 1)
    }

    @Test func test_handle_whenGrooveWobbleEnded_childTriesAgain() throws {
        // Arrange: the drum is never shortened; the child just goes again.
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        for _ in 0..<2 {
            try battle.handle(.answerSubmitted)
            try battle.handle(.grooveEnded(hits: 0))
            try battle.handle(.reactionEnded)
        }

        // Act
        let phase = battle.phase

        // Assert
        #expect(phase == .childTurn && battle.phrase == Self.groove)
    }

    @Test func test_handle_whenCopyEndsInAGrooveRound_throws() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.handle(.answerSubmitted)

        // Act & Assert
        #expect(throws: BattleError.unexpected(.performanceEnded, phase: .childPlays)) {
            try battle.handle(.performanceEnded)
        }
    }

    @Test func test_handle_whenGrooveEndsInACopyRound_throws() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit(Self.copyFour)

        // Act & Assert
        #expect(throws: BattleError.unexpected(.grooveEnded(hits: 8), phase: .childPlays)) {
            try battle.handle(.grooveEnded(hits: 8))
        }
    }

    // MARK: - Victory

    @Test func test_handle_whenLastRoundIsWonWithoutHelp_winsThreeStars() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)
        try battle.submit(Self.copySix)
        try battle.handle(.performanceEnded)

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.phase == .victory(stars: 3))
    }

    @Test func test_handle_whenWonWithOneHintAndOneRetry_winsTwoStars() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.miss([.clap, .clap, .stomp, .clap])
        try battle.retryAfterWobble()
        try battle.clearAnswer(at: 0)
        try battle.addToAnswer(.stomp)
        try battle.handle(.answerSubmitted)
        try battle.handle(.performanceEnded)
        try battle.handle(.reactionEnded)
        try battle.handle(.demoEnded)
        try battle.handle(.answerSubmitted)
        try battle.handle(.grooveEnded(hits: 0))
        try battle.handle(.reactionEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)
        try battle.submit(Self.copySix)
        try battle.handle(.performanceEnded)

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.phase == .victory(stars: 2))
    }

    @Test func test_rivalRoutine_atVictory_isTheRivalsOwnDance() throws {
        // Arrange: the prize, never something to copy.
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)
        try battle.winCopyRound(Self.copySix)

        // Act
        let routine = battle.rivalRoutine

        // Assert
        #expect(routine.slots == [.roar, .roar, nil, nil, nil, nil, nil, nil])
    }

    @Test func test_handle_whenVictoryDanceIsInterrupted_staysWon() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)
        try battle.winCopyRound(Self.copySix)

        // Act
        try battle.handle(.interrupted)

        // Assert
        #expect(battle.phase == .victory(stars: 3))
    }

    @Test func test_handle_whenBattleIsWon_acceptsNoMoreEvents() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)
        try battle.winCopyRound(Self.copySix)

        // Act & Assert
        #expect(throws: BattleError.unexpected(.demoEnded, phase: .victory(stars: 3))) {
            try battle.handle(.demoEnded)
        }
    }

    // MARK: - Interruptions

    @Test func test_handle_whenChildsPerformanceIsInterrupted_goesBackToTheirTurnWithTheirCards() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit([.stomp, .stepTouch, .stomp, .clap])

        // Act
        try battle.handle(.interrupted)

        // Assert
        #expect(battle.phase == .childTurn && battle.answer.slots == [.stomp, .stepTouch, .stomp, .clap])
    }

    @Test func test_handle_whenChildsPerformanceIsInterrupted_countsNoMiss() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit([.stomp, .stepTouch, .stomp, .clap])

        // Act
        try battle.handle(.interrupted)

        // Assert
        #expect(battle.hints == 0 && battle.retries == 0 && battle.hint == nil)
    }

    @Test func test_handle_whenRivalsPhraseIsInterrupted_rivalShowsItAgain() throws {
        // Arrange
        var battle = try makeBattle()
        try battle.toFirstPhrase()

        // Act
        try battle.handle(.interrupted)

        // Assert
        #expect(battle.phase == .rivalDemo)
    }

    @Test func test_handle_whenInterruptedWhileNothingPlays_throwsAndChangesNothing() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        let before = battle

        // Act
        #expect(throws: BattleError.unexpected(.interrupted, phase: .childTurn)) {
            try battle.handle(.interrupted)
        }

        // Assert
        #expect(battle == before)
    }

    @Test func test_handle_whenReactionEndsBeforeAnyReaction_throws() throws {
        // Arrange
        var battle = try makeBattle()

        // Act & Assert
        #expect(throws: BattleError.unexpected(.reactionEnded, phase: .intro)) {
            try battle.handle(.reactionEnded)
        }
    }

    // MARK: - The win

    @Test func test_earnedStars_whenAnEarlierRoundIsPassed_isNil() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.submit(Self.copyFour)

        // Act
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.phase == .reaction(.amazed) && battle.earnedStars == nil)
    }

    @Test func test_earnedStars_whenLastRoundIsPassed_isKnownBeforeTheReactionEnds() throws {
        // Arrange: the win can be saved the moment it happens.
        var battle = try battleAtFirstTurn()
        try battle.winCopyRound(Self.copyFour)
        try battle.handle(.demoEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)
        try battle.submit(Self.copySix)

        // Act
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.earnedStars == 3)
    }

    @Test func test_earnedStars_atVictory_isTheVictorysStars() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.miss([.clap, .clap, .stomp, .clap])
        try battle.retryAfterWobble()
        try battle.clearAnswer(at: 0)
        try battle.addToAnswer(.stomp)
        try battle.handle(.answerSubmitted)
        try battle.handle(.performanceEnded)
        try battle.handle(.reactionEnded)
        try battle.handle(.demoEnded)
        try battle.winGrooveRound()
        try battle.handle(.demoEnded)

        // Act
        try battle.winCopyRound(Self.copySix)

        // Assert
        #expect(battle.phase == .victory(stars: 2) && battle.earnedStars == 2)
    }

    // MARK: - The shorter phrase, shown (owner's play-test)

    @Test func test_droppedAnswer_whenThePhraseGetsShorter_holdsTheCardsOnTheLostCounts() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.missTwice([.clap, .sway, .clap, .sway])

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.droppedAnswer == [.clap, .sway])
    }

    @Test func test_droppedPhrase_whenThePhraseGetsShorter_isTheRivalsLostMoves() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.missTwice([.clap, .sway, .clap, .sway])

        // Act
        try battle.handle(.reactionEnded)

        // Assert: the phrase was stomp, clap, stomp, clap; the last two are gone.
        #expect(battle.droppedPhrase == [.stomp, .clap])
    }

    @Test func test_droppedAnswer_whenTheShorterPhraseEnds_isEmpty() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.missTwice([.clap, .sway, .clap, .sway])
        try battle.handle(.reactionEnded)

        // Act
        try battle.handle(.demoEnded)

        // Assert
        #expect(battle.droppedAnswer.isEmpty && battle.droppedPhrase.isEmpty)
    }

    @Test func test_droppedAnswer_afterAnOrdinaryMiss_isEmpty() throws {
        // Arrange
        var battle = try battleAtFirstTurn()
        try battle.miss([.clap, .clap, .clap, .clap])

        // Act
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.droppedAnswer.isEmpty)
    }

    // MARK: - Long cards (F20)

    /// A battle whose only round is `phrase` as a Copy, at the child's turn.
    private func battleAtTurn(copying phrase: [MoveID]) throws -> Battle {
        let script = RivalScript(rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar], rounds: [.copy(phrase)])
        var battle = try Battle(script: script)
        try battle.toChildTurn()
        return battle
    }

    @Test func test_answerCounts_whenPhraseHasALongCard_countsItsCounts() throws {
        // Act: stomp, clap, then a long jump on counts 3–4.
        let battle = try battleAtTurn(copying: [.stomp, .clap, .jump])

        // Assert
        #expect(battle.answerCounts == 4 && battle.phrase == [.stomp, .clap, .jump, .jump])
    }

    @Test func test_rivalRoutine_whenPhraseHasALongCard_dancesItOnceOverItsPair() throws {
        // Arrange
        let battle = try battleAtTurn(copying: [.stomp, .clap, .jump])

        // Act
        let jump = battle.rivalRoutine.placement(covering: 3)

        // Assert
        #expect(jump == Placement(move: .jump, start: 2, length: .two))
    }

    @Test func test_judge_whenTheLongCardIsAnsweredWithTheLongCard_rivalIsAmazed() throws {
        // Arrange
        var battle = try battleAtTurn(copying: [.stomp, .clap, .jump])
        try battle.answer([.stomp, .clap, .jump])

        // Act
        try battle.handle(.answerSubmitted)
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.phase == .reaction(.amazed))
    }

    @Test func test_judge_whenOneCountCardsStandWhereTheLongCardBelongs_hintsItsFirstCount() throws {
        // Arrange: two claps where the long jump belongs.
        var battle = try battleAtTurn(copying: [.stomp, .clap, .jump])
        try battle.answer([.stomp, .clap, .clap, .clap])

        // Act
        try battle.handle(.answerSubmitted)
        try battle.handle(.performanceEnded)

        // Assert
        #expect(battle.phase == .reaction(.wobble) && battle.hint == 2)
    }

    @Test func test_shorten_whenTheCutWouldSplitALongCard_dropsThatCardToo() throws {
        // Arrange: stomp, clap, spin on counts 3–4, clap: 5 counts. Two counts shorter would end
        // halfway through the spin.
        var battle = try battleAtTurn(copying: [.stomp, .clap, .spin, .clap])

        // Act
        try battle.missTwice([.clap, .clap, .clap, .clap, .clap])
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.answerCounts == 2 && battle.phrase == [.stomp, .clap])
    }

    @Test func test_droppedPhrasePlacements_whenALongCardIsLost_holdItWhole() throws {
        // Arrange
        var battle = try battleAtTurn(copying: [.stomp, .clap, .spin, .clap])

        // Act
        try battle.missTwice([.clap, .clap, .clap, .clap, .clap])
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.droppedPhrasePlacements.map(\.move) == [.spin, .clap] && battle.droppedPhrase == [.spin, .spin, .clap])
    }

    @Test func test_droppedAnswerPlacements_whenTheChildsLongCardIsLost_holdItWhole() throws {
        // Arrange: the child's long spin is on counts 3–4, which the shorter phrase loses.
        var battle = try battleAtTurn(copying: [.stomp, .clap, .spin, .clap])

        // Act
        try battle.missTwice([.clap, .clap, .spin, .stomp])
        try battle.handle(.reactionEnded)

        // Assert
        #expect(battle.droppedAnswerPlacements == [
            Placement(move: .spin, start: 2, length: .two), Placement(move: .stomp, start: 4),
        ])
    }

    @Test func test_rivalRoutine_inTheIntro_jumpsForJoyOnceOverTheLastTwoCounts() throws {
        // Act: the joy is the jump, a long card (F20).
        let battle = try makeBattle()

        // Assert
        #expect(battle.rivalRoutine.placement(covering: 6) == Placement(move: .jump, start: 6, length: .two))
    }
}

// MARK: - Driving a battle in tests

private extension Battle {
    /// From the start to the rival's first phrase: the intro (guided), then "Jetzt du!".
    mutating func toFirstPhrase() throws {
        if phase == .intro {
            try handle(.demoEnded)
        }
        try handle(.readyEnded)
    }

    /// From the start to the child's turn in round 1: the intro, "Jetzt du!", then the phrase.
    mutating func toChildTurn() throws {
        try toFirstPhrase()
        try handle(.demoEnded)
    }

    /// After a Copy wobble: the rival dances the phrase again, then it is the child's turn.
    mutating func retryAfterWobble() throws {
        try handle(.reactionEnded)
        try handle(.demoEnded)
    }

    /// Taps the cards on, each as long as it lasts (a long card, F20, on the next free pair).
    mutating func answer(_ moves: [MoveID]) throws {
        for move in moves {
            try addToAnswer(move, length: MoveCatalog.standard.card(for: move).length)
        }
    }

    /// Fills the answer and presses ▶.
    mutating func submit(_ moves: [MoveID]) throws {
        try answer(moves)
        try handle(.answerSubmitted)
    }

    /// Plays a wrong answer: the rival wobbles.
    mutating func miss(_ moves: [MoveID]) throws {
        try submit(moves)
        try handle(.performanceEnded)
    }

    /// Two wrong answers in a row; ends in the second wobble. `moves` fills the empty train;
    /// the second try plays the same cards again.
    mutating func missTwice(_ moves: [MoveID]) throws {
        try answer(moves)
        for attempt in 0..<2 {
            try handle(.answerSubmitted)
            try handle(.performanceEnded)
            if attempt == 0 {
                try retryAfterWobble()
            }
        }
    }

    /// Answers right and plays it, through the rival's amazement.
    mutating func winCopyRound(_ phrase: [MoveID]) throws {
        try submit(phrase)
        try handle(.performanceEnded)
        try handle(.reactionEnded)
    }

    /// Drums every beat, through the rival's amazement.
    mutating func winGrooveRound() throws {
        try handle(.answerSubmitted)
        try handle(.grooveEnded(hits: BeatClock.countsPerBar))
        try handle(.reactionEnded)
    }
}
