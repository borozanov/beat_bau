import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// The battle's store with the real player and quest book over test doubles: the music is moved by
/// hand (`TransportDouble`), reactions wait on `ClockDouble`, wins land in a test repository.
@MainActor
struct BattleStoreTests {
    private static let copyFour: [MoveID] = [.stomp, .clap, .stomp, .clap]
    private static let groove: [MoveID] = [.stomp, .clap, .stomp, .clap, .sway, .clap, .stepTouch, .clap]
    /// One-count moves only, so the count-by-count rules are tested on their own; long cards (F20)
    /// have tests of their own.
    private static let copySix: [MoveID] = [.sway, .stomp, .stepTouch, .stomp, .clap, .clap]
    private static let passHits = 5
    private static let script = RivalScript(
        rival: .dino,
        avatar: .dino,
        reward: .dino,
        victoryDance: [.roar, .roar],
        rounds: [.copy(copyFour), .groove(groove, passHits: passHits), .copy(copySix)]
    )
    private static let framesPerBeat = Int64(44_100 * 60 / PerformancePlayer.tempoBPM)
    private static let countInFrames = 4 * framesPerBeat

    private let transport = TransportDouble()
    private let ticker = TickerDouble()
    private let repository = QuestProgressRepositoryDouble()
    private let clock = ClockDouble()
    private let session = QuestSession()
    private let player: PerformancePlayer
    private let book: QuestBook

    init() {
        player = PerformancePlayer(transport: transport, ticker: ticker)
        book = QuestBook(repository: repository)
    }

    private func makeStore() throws -> BattleStore {
        try BattleStore(script: Self.script, player: player, questBook: book, session: session, clock: clock)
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

    /// Moves the music to a count of a performance without the count-in (0-based).
    private func hearWithoutCountIn(count: Int) {
        transport.currentFrame = Int64(count) * Self.framesPerBeat
        player.tick()
    }

    /// From opening the battle to the rival's first phrase: the intro, then "Jetzt du!".
    private func openToFirstPhrase(_ store: BattleStore) async throws {
        store.start()
        try finishPerformance()
        await store.playReady()
    }

    /// From opening the battle to the child's turn in round 1: the intro, "Jetzt du!", the phrase.
    private func openToFirstTurn(_ store: BattleStore) async throws {
        try await openToFirstPhrase(store)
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
        try await openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        try await playGroove(store)
        try finishPerformance()
    }

    /// Plays the first count-in beat of the performance that just started.
    private func hearCountIn() {
        transport.currentFrame = 0
        player.tick()
    }

    /// Two misses in round 1 with the same cards: the phrase is two counts shorter, and the rival's
    /// count-in to it has started.
    private func missTwiceInFirstRound(_ store: BattleStore) async throws {
        try await openToFirstTurn(store)
        try await playCopy(store, [.clap, .sway, .clap, .sway])
        try finishPerformance()
        store.playAnswer()
        try finishPerformance()
        await store.playReaction()
    }

    // MARK: - Opening

    @Test func test_init_whenOpened_waitsForStart() throws {
        // Act
        let store = try makeStore()

        // Assert
        #expect(store.battle.phase == .intro && !store.isPlaying && store.canStart)
    }

    @Test func test_start_whenOpenedTheFirstTime_playsTheIntro() throws {
        // Arrange
        let store = try makeStore()

        // Act
        store.start()

        // Assert
        #expect(store.isPlaying && store.battle.phase == .intro)
    }

    @Test func test_start_whenIntroEnds_showsJetztDuWithoutMusic() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .ready && !store.isPlaying && transport.startedClocks.count == 1)
    }

    // MARK: - "Jetzt du!" before the first phrase

    @Test func test_playReady_whenJetztDuShows_waitsItsDurationOnTheClock() async throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()

        // Act
        await store.playReady()

        // Assert
        #expect(clock.sleeps == [BattleStore.readyDuration])
    }

    @Test func test_playReady_whenJetztDuEnds_rivalDancesThePhraseWithoutCountIn() async throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()

        // Act
        await store.playReady()

        // Assert
        #expect(store.battle.phase == .rivalDemo && transport.startedClocks.last?.countInBeats == 0)
    }

    @Test func test_playReady_whenTheWaitIsCancelled_staysOnJetztDu() async throws {
        // Arrange: the screen went away; "Jetzt du!" shows again when it comes back.
        let store = try makeStore()
        store.start()
        try finishPerformance()
        clock.sleepError = CancellationError()

        // Act
        await store.playReady()

        // Assert
        #expect(store.battle.phase == .ready && !store.isPlaying)
    }

    @Test func test_playReady_onTheChildsTurn_changesNothing() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        let sleepsBefore = clock.sleeps.count

        // Act
        await store.playReady()

        // Assert
        #expect(store.battle.phase == .childTurn && clock.sleeps.count == sleepsBefore)
    }

    @Test func test_litRivalCount_inThePhraseAfterJetztDu_followsTheCountFromCountOne() async throws {
        // Arrange
        let store = try makeStore()
        store.start()
        try finishPerformance()
        await store.playReady()

        // Act
        hearWithoutCountIn(count: 1)

        // Assert
        #expect(store.litRivalCount == 1)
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
            rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar], rounds: [.copy([.stomp])], skin: .grape
        )

        // Act
        let store = try BattleStore(script: script, player: player, questBook: book, session: session, clock: clock)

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

    @Test func test_rivalCue_whileRivalDancesThePhrase_dancesItsMove() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstPhrase(store)

        // Act
        hearWithoutCountIn(count: 1)

        // Assert
        #expect(store.rivalCue == .dance(DanceBeat(move: .clap, beat: 1, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)))
    }

    @Test func test_sceneCue_whileRivalDancesThePhrase_followsTheBeatHeard() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstPhrase(store)

        // Act
        hearWithoutCountIn(count: 1)

        // Assert
        let expected = SceneBeat(number: 1, isOffBeat: false, isCountIn: false, beatDuration: PerformancePlayer.beatDuration)
        #expect(store.sceneCue == .beat(expected))
    }

    @Test func test_start_inTheRivalsJungle_playsTheJunglesFullBand() throws {
        // Arrange
        let jungleScript = RivalScript(
            rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar],
            rounds: [.copy(Self.copyFour)], world: .jungle
        )
        let store = try BattleStore(script: jungleScript, player: player, questBook: book, session: session, clock: clock)

        // Act
        store.start()

        // Assert
        #expect(transport.startedMusic == [WorldMusic(world: .jungle, layers: .all)])
    }

    // MARK: - A battle in its world (F21)

    /// The jungle's Copy stop, opened asleep: one round, Rex's first phrase.
    private func makeCopyStop(layers: WorldLayers = .asleep) throws -> BattleStore {
        let stop = try #require(WorldScript.jungle.battle(for: .stop(.copy), layers: layers))
        return try BattleStore(
            script: stop.script, goal: stop.goal, layers: stop.layers,
            player: player, questBook: book, session: session, clock: clock
        )
    }

    /// Wins the Copy stop: the intro, "Jetzt du!", Rex's phrase, the right answer, the reaction.
    private func winCopyStop(_ store: BattleStore) async throws {
        try await openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
    }

    @Test func test_stop_whilePlaying_soundsTheWorldAsAwakeAsItIs() async throws {
        // Arrange
        let store = try makeCopyStop()

        // Act
        try await openToFirstPhrase(store)

        // Assert
        #expect(transport.startedMusic.last == WorldMusic(world: .jungle, layers: .asleep) && store.layers == .asleep)
    }

    @Test func test_stop_whenPassed_recordsTheStopNotTheChampion() async throws {
        // Arrange
        let store = try makeCopyStop()

        // Act
        try await winCopyStop(store)

        // Assert
        #expect(book.stars(forStop: .copy, in: .jungle) == 3 && !book.hasBeaten(.dino))
    }

    @Test func test_stop_whenPassed_wakesItsLayer() async throws {
        // Arrange
        let store = try makeCopyStop()

        // Act
        try await winCopyStop(store)

        // Assert
        #expect(store.layers == .bass && transport.startedMusic.last == WorldMusic(world: .jungle, layers: .bass))
    }

    @Test func test_stop_whenPassedInAWorldAlreadyWaking_addsItsLayer() async throws {
        // Arrange
        let store = try makeCopyStop(layers: .drums)

        // Act
        try await winCopyStop(store)

        // Assert
        #expect(store.layers == [.bass, .drums])
    }

    @Test func test_stop_whenPassed_givesNoDancerAndUnlocksNoMove() async throws {
        // Arrange
        let store = try makeCopyStop()

        // Act
        try await winCopyStop(store)

        // Assert
        #expect(store.wonDancer == nil && store.unlockedMove == nil && !store.isChampionsMoment)
    }

    /// A stop's win is the world waking (I-037): its bar plays at once, with no 5-6-7-8.
    @Test func test_stop_whenPassed_playsTheWokenWorldWithoutACountIn() async throws {
        // Arrange
        let store = try makeCopyStop()

        // Act
        try await winCopyStop(store)

        // Assert
        #expect(store.isPlaying && transport.startedClocks.last?.countInBeats == 0)
    }

    /// The champion stays the host after a stop and doesn't dance, so it never looks won (I-037).
    @Test func test_stop_whenPassed_championStandsByWhileTheWorldPlays() async throws {
        // Arrange
        let store = try makeCopyStop()
        try await winCopyStop(store)

        // Act
        hearWithoutCountIn(count: 2)

        // Assert
        #expect(store.isPlaying && store.rivalCue == .idle)
    }

    @Test func test_stop_whenTheWorldsBarEnds_championStillStandsBy() async throws {
        // Arrange
        let store = try makeCopyStop()
        try await winCopyStop(store)

        // Act
        try finishPerformance()

        // Assert
        #expect(!store.isPlaying && store.rivalCue == .idle && store.battle.phase == .victory(stars: 3))
    }

    @Test func test_finale_whenWon_givesTheChampionsDancerAndWakesEverything() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)

        // Act
        try await playCopy(store, Self.copySix)

        // Assert
        #expect(store.wonDancer == .dino && store.isChampionsMoment && store.layers == .all)
    }

    @Test func test_finale_beforeTheWin_givesNoDancer() throws {
        // Arrange / Act
        let store = try makeStore()

        // Assert
        #expect(store.wonDancer == nil && !store.isChampionsMoment)
    }

    @Test func test_unlockedMove_forTheDino_isTheRoar() throws {
        // Arrange / Act
        let store = try makeStore()

        // Assert
        #expect(store.unlockedMove?.id == .roar)
    }

    @Test func test_unlockedMove_forARivalWithoutAMoveOfItsOwn_isNil() throws {
        // Arrange: the dog has no special move.
        let script = RivalScript(rival: .dino, avatar: .dog, reward: .dog, victoryDance: [.clap], rounds: [.copy(Self.copyFour)])

        // Act
        let store = try BattleStore(script: script, player: player, questBook: book, session: session, clock: clock)

        // Assert
        #expect(store.unlockedMove == nil)
    }

    /// The views name the rival by it (F21): Rex or the penguin.
    @Test func test_rival_isTheScriptsRival() throws {
        // Arrange
        let penguin = RivalScript.penguin

        // Act
        let store = try BattleStore(script: penguin, player: player, questBook: book, session: session, clock: clock)

        // Assert
        #expect(store.rival == .penguin)
    }

    @Test func test_world_isTheRivalsWorld() throws {
        // Arrange / Act
        let store = try makeStore()

        // Assert
        #expect(store.world == .studio)
    }

    @Test func test_sceneCue_beforeTheBattleStarts_isStill() throws {
        // Arrange / Act
        let store = try makeStore()

        // Assert
        #expect(store.sceneCue == .still)
    }

    @Test func test_dancerCue_whileRivalDances_isIdle() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstPhrase(store)

        // Act
        hearWithoutCountIn(count: 1)

        // Assert
        #expect(store.dancerCue == .idle)
    }

    @Test func test_dancerCue_whileChildsDancerPerforms_dancesTheAnswer() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.sway, .clap, .stomp, .clap])
        store.playAnswer()

        // Act
        hearWithoutCountIn(count: 0)

        // Assert
        #expect(store.dancerCue == .dance(DanceBeat(move: .sway, beat: 0, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)))
    }

    @Test func test_litCount_whileDancing_isTheCountBeingDanced() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstPhrase(store)

        // Act
        hearWithoutCountIn(count: 2)

        // Assert
        #expect(store.litCount == 2)
    }

    @Test func test_litRivalCount_whileRivalShowsThePhrase_followsTheCount() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstPhrase(store)

        // Act
        hearWithoutCountIn(count: 2)

        // Assert
        #expect(store.litRivalCount == 2 && store.litAnswerCount == nil)
    }

    @Test func test_litRivalCount_afterThePhrase_isNil() async throws {
        // Arrange: the 4-count phrase is over; the rest of the bar is empty.
        let store = try makeStore()
        try await openToFirstPhrase(store)

        // Act
        hearWithoutCountIn(count: 5)

        // Assert
        #expect(store.litRivalCount == nil)
    }

    @Test func test_litRivalCount_whenPhraseIsShownTwice_lightsTheSameCountAgain() async throws {
        // Arrange
        let script = RivalScript(
            rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar],
            rounds: [.copy([.stomp, .clap, .sway, .clap], timesShown: 2)]
        )
        let store = try BattleStore(script: script, player: player, questBook: book, session: session, clock: clock)
        try await openToFirstPhrase(store)

        // Act
        hearWithoutCountIn(count: 5)

        // Assert
        #expect(store.litRivalCount == 1)
    }

    @Test func test_litAnswerCount_whileChildsDancerPerforms_followsTheAnswer() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()

        // Act
        hearWithoutCountIn(count: 3)

        // Assert
        #expect(store.litAnswerCount == 3)
    }

    // MARK: - The answer

    @Test func test_tapTrayCard_onChildsTurn_putsCardOnFirstEmptyCount() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        let landedOn = store.tapTrayCard(.stomp)

        // Assert
        #expect(landedOn == 0 && store.battle.answer.slots == [.stomp, nil, nil, nil])
    }

    @Test func test_tapTrayCard_whenWave_coversAPairOfAnswerCounts() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        store.tapTrayCard(.wave)

        // Assert
        #expect(store.battle.answer.slots == [.wave, .wave, nil, nil])
    }

    @Test func test_tapTrayCard_whenAnswerIsFull_countsTheTapSoTheTrainCanShake() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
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

    @Test func test_tapSlot_onChildsTurn_takesTheCardOff() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        store.tapTrayCard(.stomp)

        // Act
        store.tapSlot(0)

        // Assert
        #expect(store.battle.answer.slots == [nil, nil, nil, nil])
    }

    @Test func test_trayMoves_inTheFirstBattle_offersTheMovesInPlayAndOneMore() throws {
        // Arrange: stomp and clap in play, jump as the extra.
        let store = try makeStore()

        // Act
        let moves = store.trayMoves

        // Assert
        #expect(moves.map(\.id) == [.clap, .jump, .stomp])
    }

    @Test func test_trayMoves_inARematch_offersEveryCoreMove() throws {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 1])
        let store = try BattleStore(script: Self.script, player: player, questBook: QuestBook(repository: repository), session: session, clock: clock)

        // Act
        let moves = store.trayMoves

        // Assert: long cards too, since a phrase can hold them (F20).
        #expect(moves.map(\.id) == MoveCatalog.standard.moves.filter(\.isCore).map(\.id))
    }

    @Test func test_canPlayAnswer_whenACountIsEmpty_isFalse() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .clap, .stomp])

        // Act
        let canPlay = store.canPlayAnswer

        // Assert
        #expect(!canPlay)
    }

    @Test func test_canPlayAnswer_whenEveryCountHasCard_isTrue() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, Self.copyFour)

        // Act
        let canPlay = store.canPlayAnswer

        // Assert
        #expect(canPlay)
    }

    @Test func test_playAnswer_whenACountIsEmpty_playsNothing() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .clap, .stomp])

        // Act
        store.playAnswer()

        // Assert
        #expect(!store.isPlaying && store.battle.phase == .childTurn)
    }

    // MARK: - Copy

    @Test func test_playAnswer_whenRightAnswerEnds_rivalIsAmazed() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .reaction(.amazed))
    }

    @Test func test_playAnswer_whenWrongAnswerEnds_rivalWobblesAndLightsTheFirstWrongCount() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .clap, .sway, .clap])
        store.playAnswer()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .reaction(.wobble) && store.battle.hint == 2)
    }

    @Test func test_playReaction_afterAWobble_rivalDancesThePhraseAgainAtOnce() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        try await playCopy(store, [.stomp, .clap, .sway, .clap])

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.isPlaying)
    }

    @Test func test_playReaction_afterAWobbleAndThePhraseAgain_childTriesAgainWithTheirCards() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        try await playCopy(store, [.stomp, .clap, .sway, .clap])

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .childTurn && store.battle.answer.slots == [.stomp, .clap, .sway, .clap])
    }

    @Test func test_playReaction_afterTheSecondMiss_rivalShowsTheShorterPhraseAtOnce() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        try await playCopy(store, [.clap, .clap, .clap, .clap])
        try finishPerformance()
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
        try await openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()
        try finishPerformance()

        // Act
        await store.playReaction()

        // Assert
        #expect(clock.sleeps.last == BattleStore.reactionDuration)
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
        try await openToFirstTurn(store)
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
        try await openToFirstTurn(store)

        // Act
        try await playCopy(store, Self.copyFour)

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.battle.roundIndex == 1 && store.isPlaying)
    }

    // MARK: - Groove

    @Test func test_drumTap_onTheBeat_sparkles() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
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
        try await openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        store.playAnswer()
        hear(count: 3, offsetFrames: Self.framesPerBeat / 2)

        // Act
        store.drumTap()

        // Assert
        #expect(store.drumSparkles == 0)
    }

    @Test func test_drumTap_whenNotDrumming_doesNotSparkle() async throws {
        // Arrange: Copy's turn, nothing plays.
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        store.drumTap()

        // Assert
        #expect(store.drumSparkles == 0)
    }

    @Test func test_groove_whenEnoughBeatsAreHit_rivalIsAmazed() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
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
        try await openToFirstTurn(store)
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
        try await openToFirstTurn(store)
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

    // MARK: - Interruptions

    @Test func test_interruption_midDemo_stopsAndWaitsForStart() async throws {
        // Arrange: a call comes in while the rival dances; nothing resumes by itself.
        let store = try makeStore()
        try await openToFirstPhrase(store)
        transport.isPlaying = false

        // Act
        player.tick()

        // Assert
        #expect(store.battle.phase == .rivalDemo && !store.isPlaying && store.canStart)
    }

    @Test func test_start_afterAnInterruptedDemo_rivalDancesThePhraseAgain() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstPhrase(store)
        transport.isPlaying = false
        player.tick()

        // Act
        store.start()

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.isPlaying)
    }

    @Test func test_interruption_whileChildsDancerPerforms_goesBackToTheTurnWithTheCards() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .stepTouch, .stomp, .clap])
        store.playAnswer()
        transport.isPlaying = false

        // Act
        player.tick()

        // Assert
        #expect(store.battle.phase == .childTurn && store.battle.answer.slots == [.stomp, .stepTouch, .stomp, .clap])
    }

    @Test func test_stop_whileChildsDancerPerforms_goesBackToTheTurnWithoutAMiss() async throws {
        // Arrange: the app went to the background.
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .stepTouch, .stomp, .clap])
        store.playAnswer()

        // Act
        store.stop()

        // Assert
        #expect(store.battle.phase == .childTurn && store.battle.hints == 0 && !store.isPlaying)
    }

    @Test func test_stop_duringTheIntro_keepsTheIntroForTheNextStart() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        store.stop()

        // Assert
        #expect(store.battle.phase == .intro && store.canStart)
    }

    @Test func test_playAnswer_whenTransportFails_staysOnTheChildsTurn() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, Self.copyFour)
        transport.startError = StubError()

        // Act
        store.playAnswer()

        // Assert
        #expect(store.battle.phase == .childTurn && store.canPlayAnswer)
    }

    // MARK: - The intro (guided battles)

    /// Rex was beaten in an earlier launch: the first battle of this one shows the intro again,
    /// then the rest is from memory.
    @Test func test_init_whenRivalWasBeatenInAnEarlierLaunch_opensWithTheIntroFromMemory() throws {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 2])

        // Act
        let store = try BattleStore(script: Self.script, player: player, questBook: QuestBook(repository: repository), session: session, clock: clock)

        // Assert
        #expect(store.battle.guidance == .fromMemory && store.battle.phase == .intro)
    }

    @Test func test_init_whenTheIntroWasSeenInThisLaunch_opensWithJetztDu() throws {
        // Arrange: a second battle in the same launch.
        session.markIntroSeen(of: .dino)

        // Act
        let store = try makeStore()

        // Assert
        #expect(store.battle.phase == .ready && store.battle.guidance == .guided)
    }

    @Test func test_start_whenTheIntroEnds_remembersItForThisLaunch() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        try finishPerformance()

        // Assert
        #expect(session.hasSeenIntro(of: .dino))
    }

    @Test func test_skipIntro_remembersItForThisLaunch() throws {
        // Arrange: the X during the intro counts as seen.
        let store = try makeStore()
        store.start()

        // Act
        store.skipIntro()

        // Assert
        #expect(session.hasSeenIntro(of: .dino))
    }

    @Test func test_stop_duringTheIntro_leavesItUnseen() throws {
        // Arrange: the battle closes while the intro plays; it shows again next time.
        let store = try makeStore()
        store.start()

        // Act
        store.stop()

        // Assert
        #expect(!session.hasSeenIntro(of: .dino))
    }

    @Test func test_skipIntro_whileTheIntroPlays_showsJetztDu() throws {
        // Arrange: the X during the intro.
        let store = try makeStore()
        store.start()

        // Act
        store.skipIntro()

        // Assert
        #expect(store.battle.phase == .ready && !store.isPlaying)
    }

    @Test func test_skipIntro_afterTheIntro_changesNothing() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        store.skipIntro()

        // Assert
        #expect(store.battle.phase == .childTurn && !store.isPlaying)
    }

    // MARK: - The X rests while "Jetzt du!" shows (I-028)

    @Test func test_isCloseEnabled_duringTheIntro_isTrue() throws {
        // Arrange
        let store = try makeStore()

        // Act
        store.start()

        // Assert
        #expect(store.isCloseEnabled)
    }

    @Test func test_isCloseEnabled_afterTheXSkipsTheIntro_isFalse() throws {
        // Arrange: a quick second tap on the X must not close the battle.
        let store = try makeStore()
        store.start()

        // Act
        store.skipIntro()

        // Assert
        #expect(!store.isCloseEnabled)
    }

    @Test func test_isCloseEnabled_whenTheIntroEndsByItself_isFalse() throws {
        // Arrange: a tap meant to skip, just as the intro ends, must not close the battle.
        let store = try makeStore()
        store.start()

        // Act
        try finishPerformance()

        // Assert
        #expect(!store.isCloseEnabled)
    }

    @Test func test_isCloseEnabled_whenJetztDuEnds_isTrue() async throws {
        // Arrange
        let store = try makeStore()
        store.start()
        store.skipIntro()

        // Act
        await store.playReady()

        // Assert
        #expect(store.isCloseEnabled)
    }

    @Test func test_isCloseEnabled_whenJetztDuIsCutShort_staysResting() async throws {
        // Arrange: the wait is cancelled; "Jetzt du!" shows again when the screen comes back.
        let store = try makeStore()
        store.start()
        store.skipIntro()
        clock.sleepError = CancellationError()

        // Act
        await store.playReady()

        // Assert
        #expect(!store.isCloseEnabled)
    }

    @Test func test_rivalCue_inTheIntrosFirstCount_dancesTheFirstMove() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hear(count: 0)

        // Assert
        #expect(store.rivalCue == .dance(DanceBeat(move: .stomp, beat: 4, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)))
    }

    @Test func test_dancerCue_inTheIntrosFifthCount_copiesTheFirstMove() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hear(count: 4)

        // Assert
        #expect(store.dancerCue == .dance(DanceBeat(move: .stomp, beat: 8, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)))
    }

    @Test(arguments: [(1, [MoveID?.none, nil]), (2, [.stomp, nil]), (3, [.stomp, .clap]), (6, [.stomp, .clap])])
    func test_answerSlots_inTheIntro_fillOneCardPerCount(count: Int, slots: [MoveID?]) throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hear(count: count)

        // Assert
        #expect(store.answerSlots == slots)
    }

    @Test func test_introTappedMove_onTheIntrosFourthCount_isTheSecondCard() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hear(count: 3)

        // Assert
        #expect(store.introTappedMove == .clap)
    }

    @Test func test_litAnswerCount_inTheIntro_followsTheDancersCopy() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hear(count: 5)

        // Assert
        #expect(store.litAnswerCount == 1 && store.litRivalCount == nil)
    }

    @Test func test_isIntroJoyful_onTheIntrosLastCounts_isTrue() throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hear(count: 6)

        // Assert
        #expect(store.isIntroJoyful)
    }

    @Test func test_showIntro_onTheChildsTurn_playsTheIntroAgainWithTheCardsKept() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .clap])

        // Act
        store.showIntro()

        // Assert
        #expect(store.battle.phase == .intro && store.isPlaying && store.battle.answer.slots == [.stomp, .clap, nil, nil])
    }

    // MARK: - Watching the rival again

    @Test func test_watchAgain_onTheChildsTurn_rivalDancesThePhraseAgain() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp])

        // Act
        store.watchAgain()

        // Assert
        #expect(store.battle.phase == .rivalDemo && store.isPlaying && store.battle.answer.slots == [.stomp, nil, nil, nil])
    }

    @Test func test_playAnswer_inACopyRound_startsWithoutCountIn() async throws {
        // Arrange: nothing to get ready for; the child's dancer starts at once.
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, Self.copyFour)

        // Act
        store.playAnswer()

        // Assert
        #expect(transport.startedClocks.last?.countInBeats == 0)
    }

    @Test func test_playAnswer_inAGrooveRound_keepsTheCountIn() async throws {
        // Arrange: the 5-6-7-8 gets the child ready to drum.
        let store = try makeStore()
        try await openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()

        // Act
        store.playAnswer()

        // Assert
        #expect(transport.startedClocks.last?.countInBeats == BeatClock.countInBeatCount)
    }

    @Test func test_watchAgain_onTheChildsTurn_skipsTheCountIn() async throws {
        // Arrange: the child asked, so Rex starts at once.
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        store.watchAgain()

        // Assert
        #expect(transport.startedClocks.last?.countInBeats == 0)
    }

    @Test func test_litRivalCount_inAReplayWithoutCountIn_followsTheCount() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        store.watchAgain()
        transport.currentFrame = Self.framesPerBeat

        // Act
        player.tick()

        // Assert
        #expect(store.litRivalCount == 1)
    }

    @Test func test_playReaction_afterAWobble_replaysWithTheCountIn() async throws {
        // Arrange: after a miss the count-in gives the child a moment to look at Rex again.
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        try await playCopy(store, [.stomp, .clap, .sway, .clap])

        // Assert
        #expect(store.battle.phase == .rivalDemo && transport.startedClocks.last?.countInBeats == BeatClock.countInBeatCount)
    }

    @Test func test_watchAgain_whileChildsDancerPerforms_changesNothing() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, Self.copyFour)
        store.playAnswer()

        // Act
        store.watchAgain()

        // Assert
        #expect(store.battle.phase == .childPlays)
    }

    // MARK: - The rival's cards in view

    @Test func test_rivalCards_inTheFirstBattle_showThePhrase() async throws {
        // Arrange
        let store = try makeStore()

        // Act
        try await openToFirstTurn(store)

        // Assert
        #expect(store.rivalCards?.map(\.id) == Self.copyFour)
    }

    @Test func test_rivalCards_inTheIntro_showItsTwoMoves() throws {
        // Arrange
        let store = try makeStore()

        // Act
        store.start()

        // Assert
        #expect(store.rivalCards?.map(\.id) == [.stomp, .clap])
    }

    @Test func test_rivalCards_inARematchBeforeAMiss_areHidden() async throws {
        // Arrange: a rematch later in the same launch, so no intro.
        repository.stored = QuestProgress(beaten: [.dino: 1])
        session.markIntroSeen(of: .dino)
        let store = try BattleStore(script: Self.script, player: player, questBook: QuestBook(repository: repository), session: session, clock: clock)
        await store.playReady()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.battle.phase == .childTurn && store.rivalCards == nil)
    }

    @Test func test_rivalCards_inARematchAfterAMiss_showThePhrase() async throws {
        // Arrange: a rematch later in the same launch, so no intro.
        repository.stored = QuestProgress(beaten: [.dino: 1])
        session.markIntroSeen(of: .dino)
        let store = try BattleStore(script: Self.script, player: player, questBook: QuestBook(repository: repository), session: session, clock: clock)
        await store.playReady()
        try finishPerformance()

        // Act
        try await playCopy(store, [.clap, .clap, .clap, .clap])

        // Assert
        #expect(store.rivalCards?.map(\.id) == Self.copyFour)
    }

    @Test func test_rivalCards_inAGrooveRound_areHidden() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        try await playCopy(store, Self.copyFour)

        // Assert
        #expect(store.battle.round.kind != .copy && store.rivalCards == nil)
    }

    // MARK: - The shorter phrase, shown (owner's play-test)

    @Test func test_isShowingShorter_whileTheRivalCountsInToTheShorterPhrase_isTrue() async throws {
        // Arrange
        let store = try makeStore()
        try await missTwiceInFirstRound(store)

        // Act
        hearCountIn()

        // Assert
        #expect(store.isShowingShorter)
    }

    /// Before the first count-in beat is heard the lost wagons already show, so the train never
    /// flickers shorter for a frame.
    @Test func test_isShowingShorter_beforeTheCountInIsHeard_isTrue() async throws {
        // Arrange
        let store = try makeStore()

        // Act
        try await missTwiceInFirstRound(store)

        // Assert
        #expect(store.isShowingShorter && store.droppedAnswerSlots.count == 2)
    }

    @Test func test_isShowingShorter_onceTheRivalDances_isFalse() async throws {
        // Arrange
        let store = try makeStore()
        try await missTwiceInFirstRound(store)

        // Act
        hear(count: 0)

        // Assert
        #expect(!store.isShowingShorter)
    }

    @Test func test_isShowingShorter_whileCountingInAfterAnOrdinaryMiss_isFalse() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        try await playCopy(store, [.clap, .clap, .clap, .clap])

        // Act
        hearCountIn()

        // Assert
        #expect(!store.isShowingShorter)
    }

    @Test func test_droppedAnswerSlots_whileCountingIn_areTheChildsLostCards() async throws {
        // Arrange
        let store = try makeStore()
        try await missTwiceInFirstRound(store)

        // Act
        hearCountIn()

        // Assert
        #expect(store.droppedAnswerSlots == [.clap, .sway])
    }

    @Test func test_droppedRivalCards_whileCountingIn_areTheRivalsLostMoves() async throws {
        // Arrange
        let store = try makeStore()
        try await missTwiceInFirstRound(store)

        // Act
        hearCountIn()

        // Assert
        #expect(store.droppedRivalCards.map(\.id) == [.stomp, .clap])
    }

    @Test func test_droppedRivalCards_onceTheRivalDances_areEmpty() async throws {
        // Arrange
        let store = try makeStore()
        try await missTwiceInFirstRound(store)

        // Act
        hear(count: 0)

        // Assert
        #expect(store.droppedRivalCards.isEmpty && store.droppedAnswerSlots.isEmpty)
    }

    // MARK: - The right cards ticked

    @Test func test_rightAnswerCounts_whileTheAnswerIsDanced_tickTheRightOnesDancedSoFar() async throws {
        // Arrange: counts 1, 3 and 4 are right; the dancer is on count 2.
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .stepTouch, .stomp, .clap])
        store.playAnswer()

        // Act
        hearWithoutCountIn(count: 1)

        // Assert
        #expect(store.rightAnswerCounts == [0])
    }

    @Test func test_rightAnswerCounts_whileTheRivalReacts_tickEveryRightCard() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        answer(store, [.stomp, .stepTouch, .stomp, .clap])
        store.playAnswer()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.rightAnswerCounts == [0, 2, 3])
    }

    @Test func test_rightAnswerCounts_onTheChildsTurn_areEmpty() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)

        // Act
        answer(store, Self.copyFour)

        // Assert
        #expect(store.rightAnswerCounts.isEmpty)
    }

    // MARK: - The drum's demo and dots

    @Test func test_demoDrumBeat_whileRivalShowsTheGroove_followsTheBeat() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)

        // Act
        hear(count: 2)

        // Assert
        #expect(store.demoDrumBeat == 2 && store.filledBeats == [0, 1, 2])
    }

    @Test func test_filledBeats_whileChildDrums_areTheBeatsHit() async throws {
        // Arrange
        let store = try makeStore()
        try await openToFirstTurn(store)
        try await playCopy(store, Self.copyFour)
        try finishPerformance()
        store.playAnswer()
        hear(count: 1)
        store.drumTap()

        // Act
        hear(count: 4)
        store.drumTap()

        // Assert
        #expect(store.filledBeats == [1, 4] && store.demoDrumBeat == nil)
    }

    // MARK: - The prize

    @Test func test_playReaction_whenTheBattleIsWon_rivalDancesItsOwnMove() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)
        try await playCopy(store, Self.copySix)

        // Act
        hear(count: 0)

        // Assert
        #expect(store.isPlaying && store.rivalCue == .dance(DanceBeat(move: .roar, beat: 4, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)))
    }

    /// The finale's win still counts in to the champion's own dance: it joins the crew (I-037).
    @Test func test_playReaction_whenTheBattleIsWon_countsInToTheChampionsDance() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)

        // Act
        try await playCopy(store, Self.copySix)

        // Assert
        #expect(transport.startedClocks.last?.countInBeats == BeatClock.countInBeatCount)
    }

    @Test func test_rivalCue_afterTheVictoryDance_waves() async throws {
        // Arrange
        let store = try makeStore()
        try await winFirstTwoRounds(store)
        try await playCopy(store, Self.copySix)

        // Act
        try finishPerformance()

        // Assert
        #expect(!store.isPlaying && store.rivalCue == BattleStore.wave && store.battle.phase == .victory(stars: 3))
    }

    // MARK: - Long cards (F20)

    /// A store whose only round is a Copy of `phrase`.
    private func makeStore(copying phrase: [MoveID]) throws -> BattleStore {
        let script = RivalScript(rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar], rounds: [.copy(phrase)])
        return try BattleStore(script: script, player: player, questBook: book, session: session, clock: clock)
    }

    @Test func test_rivalCards_whenPhraseHasALongCard_showItOnce() async throws {
        // Arrange
        let store = try makeStore(copying: [.stomp, .clap, .jump])
        try await openToFirstTurn(store)

        // Act
        let cards = store.rivalCards

        // Assert
        #expect(cards?.map(\.id) == [.stomp, .clap, .jump])
    }

    @Test func test_litRivalCard_onTheSecondCountOfALongCard_staysOnThatCard() async throws {
        // Arrange
        let store = try makeStore(copying: [.stomp, .clap, .jump])
        try await openToFirstPhrase(store)

        // Act: count 4, the long jump's second count.
        hearWithoutCountIn(count: 3)

        // Assert
        #expect(store.litRivalCount == 3 && store.litRivalCard == 2)
    }

    @Test func test_answerWagons_whenALongCardIsOn_isOneWagonOverItsPair() async throws {
        // Arrange
        let store = try makeStore(copying: [.stomp, .clap, .jump])
        try await openToFirstTurn(store)

        // Act
        store.tapTrayCard(.jump)

        // Assert
        #expect(store.answerWagons.map(\.counts) == [0..<2, 2..<3, 3..<4] && store.answerWagons.first?.move == .jump)
    }

    @Test func test_answerWagons_inTheIntro_areOneCountEach() async throws {
        // Arrange
        let store = try makeStore()
        store.start()

        // Act
        hearWithoutCountIn(count: 3)

        // Assert
        #expect(store.answerWagons.allSatisfy { $0.counts.count == 1 } && store.answerWagons.count == Battle.Intro.cardCounts.count)
    }
}
