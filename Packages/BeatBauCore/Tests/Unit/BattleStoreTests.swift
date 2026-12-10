import AvatarKit
import Testing
@testable import BeatBauCore

/// The battle's store with the real player and quest book over test doubles: the music is moved by
/// hand (`TransportDouble`), reactions wait on `ClockDouble`, wins land in a test repository.
@MainActor
struct BattleStoreTests {
    private static let copyFour: [MoveID] = [.stomp, .clap, .stomp, .clap]
    private static let groove: [MoveID] = [.stomp, .clap, .stomp, .clap, .jump, .clap, .spin, .clap]
    private static let copySix: [MoveID] = [.jump, .stomp, .spin, .stomp, .clap, .clap]
    private static let passHits = 5
    private static let script = RivalScript(
        rival: .dino,
        avatar: .dino,
        reward: .dino,
        showOff: [.roar, .roar],
        rounds: [.copy(copyFour), .groove(groove, passHits: passHits), .copy(copySix)]
    )
    private static let framesPerBeat = Int64(44_100 * 60 / PerformancePlayer.tempoBPM)
    private static let countInFrames = 4 * framesPerBeat

    private let transport = TransportDouble()
    private let ticker = TickerDouble()
    private let repository = QuestProgressRepositoryDouble()
    private let clock = ClockDouble()
    private let player: PerformancePlayer
    private let book: QuestBook

    init() {
        player = PerformancePlayer(transport: transport, ticker: ticker)
        book = QuestBook(repository: repository)
    }

    private func makeStore() throws -> BattleStore {
        try BattleStore(script: Self.script, player: player, questBook: book, clock: clock)
    }

    // MARK: - Driving the music

    /// Plays the current performance to its end.
    private func finishPerformance() throws {
        transport.currentFrame = try #require(transport.startedClocks.last).totalFrames
        player.tick()
    }

    /// Moves the music to a count of the bar (0-based), after the count-in.
    private func hear(count: Int, offsetFrames: Int64 = 0) {
        transport.currentFrame = Self.countInFrames + Int64(count) * Self.framesPerBeat + offsetFrames
        player.tick()
    }

    /// From opening the battle to the child's turn in round 1: the show-off, then the phrase.
    private func openToFirstTurn(_ store: BattleStore) throws {
        store.start()
        try finishPerformance()
        try finishPerformance()
    }

    private func answer(_ store: BattleStore, _ moves: [MoveID]) {
        for move in moves {
            store.tapTrayCard(move)
        }
    }

    /// Answers and dances a Copy round, through the rival's reaction.
    private func playCopy(_ store: BattleStore, _ moves: [MoveID]) async throws {
        answer(store, moves)
        store.playAnswer()
        try finishPerformance()
        await store.playReaction()
    }

    /// Drums on the given counts during a Groove round, through the rival's reaction.
    private func playGroove(_ store: BattleStore, hitting counts: Range<Int> = 0..<8) async throws {
        store.playAnswer()
        for count in counts {
            hear(count: count)
            store.drumTap()
        }
        try finishPerformance()
        await store.playReaction()
    }

    /// Wins rounds 1 and 2 and stops at the child's turn in round 3.
    private func winFirstTwoRounds(_ store: BattleStore) async throws {
        try openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        try await playGroove(store)
        try finishPerformance()
    }

    // MARK: - Opening

    @Test func test_init_whenOpened_waitsForStart() throws {
        // Act
        let store = try makeStore()

        // Assert
        #expect(store.battle.phase == .intro && !store.isPlaying && store.canStart)
    }

    @Test func test_start_whenOpened_rivalShowsOff() throws {
        // Arrange
        let store = try makeStore()

        // Act
        store.start()

        // Assert
        #expect(store.isPlaying && store.battle.phase == .intro)
    }

    @Test func test_start_whenShowOffEnds_rivalShowsThePhraseAtOnce() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.isPlaying && transport.startedClocks.count == 2)
    }

    @Test func test_start_whenTransportFails_staysReadyToStart() throws {
        // Arrange
        transport.startError = StubError()
        let store = try makeStore()

        // Act
        store.start()

        // Assert
        #expect(!store.isPlaying && store.canStart)
    }

    // MARK: - The rival's look

    @Test func test_rivalSkin_whenScriptNamesOne_isThatSkin() throws {
        // Arrange
        let script = RivalScript(
            rival: .dino, avatar: .dino, reward: .dino, showOff: [.roar], rounds: [.copy([.stomp])], skin: .grape
        )

        // Act
        let store = try BattleStore(script: script, player: player, questBook: book, clock: clock)

        // Assert
        #expect(store.rivalSkin == .grape)
    }

    @Test func test_rivalSkin_whenScriptNamesNone_isTheAvatarsDefault() throws {
        // Arrange
        let defaultSkin = try #require(AvatarCatalog.info(for: .dino)).defaultSkin

        // Act
        let store = try makeStore()

        // Assert
        #expect(store.rivalSkin == defaultSkin)
    }

    // MARK: - Who dances

    @Test func test_rivalCue_whileRivalDancesThePhrase_dancesItsMove() throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()

        // Act
        hear(count: 1)

        // Assert
        #expect(store.rivalCue == .dance(DanceBeat(move: .clap, beat: 5, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)))
    }

    @Test func test_dancerCue_whileRivalDances_isIdle() throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()

        // Act
        hear(count: 1)

        // Assert
        #expect(store.dancerCue == .idle)
    }

    @Test func test_dancerCue_whileChildsDancerPerforms_dancesTheAnswer() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, [.jump, .clap, .stomp, .clap])
        store.playAnswer()

        // Act
        hear(count: 0)

        // Assert
        #expect(store.dancerCue == .dance(DanceBeat(move: .jump, beat: 4, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)))
    }

    @Test func test_litCount_whileDancing_isTheCountBeingDanced() throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()

        // Act
        hear(count: 2)

        // Assert
        #expect(store.litCount == 2)
    }

    @Test func test_litAnswerCount_whileRivalShowsThePhrase_followsTheCount() throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()

        // Act
        hear(count: 2)

        // Assert
        #expect(store.litAnswerCount == 2)
    }

    @Test func test_litAnswerCount_afterThePhrase_isNil() throws {
        // Arrange: the 4-count phrase is over; the rest of the bar is empty.
        let store = try makeStore()
        store.start()
        try finishPerformance()

        // Act
        hear(count: 5)

        // Assert
        #expect(store.litAnswerCount == nil)
    }

    @Test func test_litAnswerCount_whileRivalShowsOff_isNil() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hear(count: 1)

        // Assert
        #expect(store.litAnswerCount == nil)
    }

    @Test func test_litAnswerCount_whenPhraseIsShownTwice_lightsTheSameCountAgain() throws {
        // Arrange
        let script = RivalScript(
            rival: .dino, avatar: .dino, reward: .dino, showOff: [.roar],
            rounds: [.copy([.stomp, .clap, .jump, .clap], timesShown: 2)]
        )
        let store = try BattleStore(script: script, player: player, questBook: book, clock: clock)
        store.start()
        try finishPerformance()

        // Act
        hear(count: 5)

        // Assert
        #expect(store.litAnswerCount == 1)
    }

    @Test func test_litAnswerCount_whileChildsDancerPerforms_followsTheAnswer() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()

        // Act
        hear(count: 3)

        // Assert
        #expect(store.litAnswerCount == 3)
    }

    // MARK: - The answer

    @Test func test_tapTrayCard_onChildsTurn_putsCardOnFirstEmptyCount() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)

        // Act
        let landedOn = store.tapTrayCard(.stomp)

        // Assert
        #expect(landedOn == 0 && store.battle.answer.slots == [.stomp, nil, nil, nil])
    }

    @Test func test_tapTrayCard_whenAnswerIsFull_countsTheTapSoTheTrainCanShake() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, Self.copyFour)

        // Act
        let landedOn = store.tapTrayCard(.jump)

        // Assert
        #expect(landedOn == nil && store.fullTrainTaps == 1)
    }

    @Test func test_tapTrayCard_whileRivalDances_changesNothing() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        let landedOn = store.tapTrayCard(.stomp)

        // Assert
        #expect(landedOn == nil && store.battle.answer.slots.allSatisfy { $0 == nil })
    }

    @Test func test_tapSlot_onChildsTurn_takesTheCardOff() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        store.tapTrayCard(.stomp)

        // Act
        store.tapSlot(0)

        // Assert
        #expect(store.battle.answer.slots == [nil, nil, nil, nil])
    }

    @Test func test_trayMoves_whenBattling_offersTheCoreMovesOnly() throws {
        // Arrange: every phrase a child copies is made of core moves.
        let store = try makeStore()

        // Act
        let moves = store.trayMoves

        // Assert
        #expect(moves.map(\.id) == MoveCatalog.standard.moves.filter(\.isCore).map(\.id))
    }

    @Test func test_canPlayAnswer_whenACountIsEmpty_isFalse() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, [.stomp, .clap, .stomp])

        // Act
        let canPlay = store.canPlayAnswer

        // Assert
        #expect(!canPlay)
    }

    @Test func test_canPlayAnswer_whenEveryCountHasCard_isTrue() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, Self.copyFour)

        // Act
        let canPlay = store.canPlayAnswer

        // Assert
        #expect(canPlay)
    }

    @Test func test_playAnswer_whenACountIsEmpty_playsNothing() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, [.stomp, .clap, .stomp])

        // Act
        store.playAnswer()

        // Assert
        #expect(!store.isPlaying && store.battle.phase == .childTurn)
    }

    // MARK: - Copy

    @Test func test_playAnswer_whenRightAnswerEnds_rivalIsAmazed() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .reaction(.amazed))
    }

    @Test func test_playAnswer_whenWrongAnswerEnds_rivalWobblesAndLightsTheFirstWrongCount() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, [.stomp, .clap, .jump, .clap])
        store.playAnswer()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .reaction(.wobble) && store.battle.hint == 2)
    }

    @Test func test_playReaction_afterAWobble_childTriesAgainWithTheirCards() async throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)

        // Act
        try await playCopy(store, [.stomp, .clap, .jump, .clap])

        // Assert
        #expect(store.battle.phase == .childTurn && store.battle.answer.slots == [.stomp, .clap, .jump, .clap])
    }

    @Test func test_playReaction_afterTheSecondMiss_rivalShowsTheShorterPhraseAtOnce() async throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        try await playCopy(store, [.clap, .clap, .clap, .clap])
        store.playAnswer()
        try finishPerformance()

        // Act
        await store.playReaction()

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.isPlaying && store.battle.phrase == [.stomp, .clap])
    }

    @Test func test_playReaction_whenAReactionShows_waitsTheReactionDuration() async throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()
        try finishPerformance()

        // Act
        await store.playReaction()

        // Assert
        #expect(clock.sleeps == [BattleStore.reactionDuration])
    }

    @Test func test_playReaction_whenNoReactionShows_waitsForNothing() async throws {
        // Arrange
        let store = try makeStore()

        // Act
        await store.playReaction()

        // Assert
        #expect(clock.sleeps.isEmpty && store.battle.phase == .intro)
    }

    @Test func test_playReaction_whenTheWaitIsCancelled_keepsTheReaction() async throws {
        // Arrange: the screen went away; the reaction plays again when it shows.
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()
        try finishPerformance()
        clock.sleepError = CancellationError()

        // Act
        await store.playReaction()

        // Assert
        #expect(store.battle.phase == .reaction(.amazed))
    }

    @Test func test_playReaction_afterAmazement_rivalShowsTheNextRoundAtOnce() async throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)

        // Act
        try await playCopy(store, Self.copyFour)

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.battle.roundIndex == 1 && store.isPlaying)
    }

    // MARK: - Groove

    @Test func test_drumTap_onTheBeat_sparkles() async throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        store.playAnswer()
        hear(count: 3, offsetFrames: 1_000)

        // Act
        store.drumTap()

        // Assert
        #expect(store.drumSparkles == 1)
    }

    @Test func test_drumTap_betweenBeats_doesNotSparkle() async throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        store.playAnswer()
        hear(count: 3, offsetFrames: Self.framesPerBeat / 2)

        // Act
        store.drumTap()

        // Assert
        #expect(store.drumSparkles == 0)
    }

    @Test func test_drumTap_whenNotDrumming_doesNotSparkle() throws {
        // Arrange: Copy's turn, nothing plays.
        let store = try makeStore()
        try openToFirstTurn(store)

        // Act
        store.drumTap()

        // Assert
        #expect(store.drumSparkles == 0)
    }

    @Test func test_groove_whenEnoughBeatsAreHit_rivalIsAmazed() async throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        store.playAnswer()
        for count in 0..<Self.passHits {
            hear(count: count)
            store.drumTap()
        }

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .reaction(.amazed))
    }

    @Test func test_groove_whenOneBeatIsTappedOverAndOver_rivalWobbles() async throws {
        // Arrange: a beat counts once.
        let store = try makeStore()
        try openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        store.playAnswer()
        hear(count: 0)
        for _ in 0..<8 {
            store.drumTap()
        }

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .reaction(.wobble) && store.battle.retries == 1)
    }

    @Test func test_groove_whenTriedAgain_countsOnlyTheNewTaps() async throws {
        // Arrange: four hits, a wobble, then four hits again: still too few.
        let store = try makeStore()
        try openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        try await playGroove(store, hitting: 0..<4)
        store.playAnswer()
        for count in 4..<8 {
            hear(count: count)
            store.drumTap()
        }

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .reaction(.wobble))
    }

    // MARK: - The win

    @Test func test_playReaction_whenLastRoundIsWonWithoutHelp_endsInVictoryWithThreeStars() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)

        // Act
        try await playCopy(store, Self.copySix)

        // Assert
        #expect(store.battle.phase == .victory(stars: 3))
    }

    @Test func test_playAnswer_whenLastRoundIsPassed_savesTheWinBeforeTheReactionEnds() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)
        answer(store, Self.copySix)
        store.playAnswer()

        // Act
        try finishPerformance()

        // Assert
        #expect(repository.saved == [QuestProgress(beaten: [.dino: 3])])
    }

    @Test func test_playReaction_whenTheBattleIsWon_savesTheWinOnce() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)
        try await playCopy(store, Self.copySix)

        // Act
        await store.playReaction()

        // Assert
        #expect(repository.saved.count == 1 && book.hasBeaten(.dino))
    }

    @Test func test_playReaction_whenSavingTheWinFails_stillEndsInVictory() async throws {
        // Arrange: the error is logged; the child still sees the win.
        repository.saveError = StubError()
        let store = try makeStore()
        try await winFirstTwoRounds(store)

        // Act
        try await playCopy(store, Self.copySix)

        // Assert
        #expect(store.battle.phase == .victory(stars: 3) && book.hasBeaten(.dino))
    }

    @Test func test_rematch_afterVictory_startsAgainWithTheShowOff() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)
        try await playCopy(store, Self.copySix)

        // Act
        store.rematch()

        // Assert
        #expect(store.battle.phase == .intro && store.isPlaying)
    }

    @Test func test_rematch_whenWonWithMoreStars_savesTheBetterWin() async throws {
        // Arrange: a first win with one hint, then a rematch without help.
        let store = try makeStore()
        try openToFirstTurn(store)
        try await playCopy(store, [.clap, .clap, .stomp, .clap])
        store.tapSlot(0)
        store.tapTrayCard(.stomp)
        store.playAnswer()
        try finishPerformance()
        await store.playReaction()
        try finishPerformance()
        try await playGroove(store)
        try finishPerformance()
        try await playCopy(store, Self.copySix)
        store.rematch()
        try await winFirstTwoRounds(store)

        // Act
        try await playCopy(store, Self.copySix)

        // Assert
        #expect(repository.saved.map { $0.stars(for: .dino) } == [2, 3])
    }

    @Test func test_rematch_beforeVictory_changesNothing() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)

        // Act
        store.rematch()

        // Assert
        #expect(store.battle.phase == .childTurn)
    }

    // MARK: - Interruptions

    @Test func test_interruption_midDemo_stopsAndWaitsForStart() throws {
        // Arrange: a call comes in while the rival dances; nothing resumes by itself.
        let store = try makeStore()
        store.start()
        try finishPerformance()
        transport.isPlaying = false

        // Act
        player.tick()

        // Assert
        #expect(store.battle.phase == .rivalDemo && !store.isPlaying && store.canStart)
    }

    @Test func test_start_afterAnInterruptedDemo_rivalDancesThePhraseAgain() throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()
        transport.isPlaying = false
        player.tick()

        // Act
        store.start()

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.isPlaying)
    }

    @Test func test_interruption_whileChildsDancerPerforms_goesBackToTheTurnWithTheCards() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, [.stomp, .spin, .stomp, .clap])
        store.playAnswer()
        transport.isPlaying = false

        // Act
        player.tick()

        // Assert
        #expect(store.battle.phase == .childTurn && store.battle.answer.slots == [.stomp, .spin, .stomp, .clap])
    }

    @Test func test_stop_whileChildsDancerPerforms_goesBackToTheTurnWithoutAMiss() throws {
        // Arrange: the app went to the background.
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, [.stomp, .spin, .stomp, .clap])
        store.playAnswer()

        // Act
        store.stop()

        // Assert
        #expect(store.battle.phase == .childTurn && store.battle.hints == 0 && !store.isPlaying)
    }

    @Test func test_stop_whileRivalShowsOff_keepsTheShowOffForTheNextStart() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        store.stop()

        // Assert
        #expect(store.battle.phase == .intro && store.canStart)
    }

    @Test func test_playAnswer_whenTransportFails_staysOnTheChildsTurn() throws {
        // Arrange
        let store = try makeStore()
        try openToFirstTurn(store)
        answer(store, Self.copyFour)
        transport.startError = StubError()

        // Act
        store.playAnswer()

        // Assert
        #expect(store.battle.phase == .childTurn && store.canPlayAnswer)
    }
}
