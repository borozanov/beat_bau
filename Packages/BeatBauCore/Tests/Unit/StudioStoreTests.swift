import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

@MainActor
struct StudioStoreTests {
    /// The test transport's sample rate (`TransportDouble`).
    private static let sampleRate = 44_100.0
    /// Derived from the app's tempo, so these tests follow a tempo change.
    private static let framesPerBeat = Int64(sampleRate * 60 / StudioStore.tempoBPM)
    /// Every performance counts in for four beats before count 1.
    private static let countInFrames = 4 * framesPerBeat

    private let transport = TransportDouble()
    private let ticker = TickerDouble()
    private let repository = RepositoryDouble()

    private func makeStore(routine: Routine = Routine()) -> StudioStore {
        StudioStore(transport: transport, repository: repository, ticker: ticker, routine: routine)
    }

    // MARK: - Starting

    @Test func test_init_whenRoutineWasSaved_startsWithEmptyTrain() throws {
        // Arrange
        var saved = Routine(repeatCount: .twice)
        try saved.place(.stomp, at: 4)
        repository.stored = saved

        // Act
        let store = StudioStore(transport: transport, repository: repository, ticker: ticker)

        // Assert
        #expect(store.routine == Routine())
    }

    @Test func test_init_whenSavedRoutineIsUnreadable_startsWithEmptyTrain() {
        // Arrange
        repository.loadError = StubError()

        // Act
        let store = StudioStore(transport: transport, repository: repository, ticker: ticker)

        // Assert
        #expect(store.routine == Routine())
    }

    @Test func test_init_whenStarted_savesNothing() throws {
        // Arrange
        var saved = Routine()
        try saved.place(.clap, at: 0)
        repository.stored = saved

        // Act
        _ = StudioStore(transport: transport, repository: repository, ticker: ticker)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_tapTrayCard_whenOlderRoutineWasSaved_savesOverItWithNewTrain() throws {
        // Arrange
        var saved = Routine(repeatCount: .twice)
        try saved.place(.stomp, at: 4)
        repository.stored = saved
        let store = StudioStore(transport: transport, repository: repository, ticker: ticker)
        var expected = Routine()
        try expected.place(.clap, at: 0)

        // Act
        store.tapTrayCard(.clap)

        // Assert
        #expect(repository.saved == [expected])
    }

    // MARK: - Building

    @Test func test_tapTrayCard_whenTrainIsEmpty_addsCardToFirstCount() {
        // Arrange
        let store = makeStore()

        // Act
        store.tapTrayCard(.clap)

        // Assert
        #expect(store.routine.move(at: 0) == .clap)
    }

    @Test func test_tapTrayCard_whenCountsAreFree_returnsCountTheCardLandedOn() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.clap)

        // Act
        let slot = store.tapTrayCard(.sway)

        // Assert
        #expect(slot == 1)
    }

    @Test func test_tapTrayCard_whenGapInTheMiddle_fillsTheGap() {
        // Arrange
        let store = makeStore()
        for _ in 0..<3 {
            store.tapTrayCard(.clap)
        }
        store.tapSlot(1)

        // Act
        store.tapTrayCard(.sway)

        // Assert
        #expect(store.routine.slots == [.clap, .sway, .clap, nil, nil, nil, nil, nil])
    }

    @Test func test_tapTrayCard_whenCardIsAdded_savesRoutine() {
        // Arrange
        let store = makeStore()

        // Act
        store.tapTrayCard(.clap)

        // Assert
        #expect(repository.saved.last?.move(at: 0) == .clap)
    }

    @Test func test_tapTrayCard_whenTrainIsFull_keepsRoutine() throws {
        // Arrange
        let store = try makeFullStore()
        let before = store.routine

        // Act
        store.tapTrayCard(.jump)

        // Assert
        #expect(store.routine == before)
    }

    @Test func test_tapTrayCard_whenTrainIsFull_doesNotSave() throws {
        // Arrange
        let store = try makeFullStore()

        // Act
        store.tapTrayCard(.jump)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_tapTrayCard_whenTrainIsFull_returnsNil() throws {
        // Arrange
        let store = try makeFullStore()

        // Act
        let slot = store.tapTrayCard(.jump)

        // Assert
        #expect(slot == nil)
    }

    @Test func test_tapTrayCard_whenTrainIsFull_countsTheTapSoTheTrainCanShake() throws {
        // Arrange
        let store = try makeFullStore()

        // Act
        store.tapTrayCard(.jump)

        // Assert
        #expect(store.fullTrainTaps == 1)
    }

    @Test func test_tapTrayCard_whenCardIsAdded_doesNotCountAFullTrain() {
        // Arrange
        let store = makeStore()

        // Act
        store.tapTrayCard(.clap)

        // Assert
        #expect(store.fullTrainTaps == 0)
    }

    @Test func test_tapSlot_whenSlotHasCard_clearsSlot() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.clap)

        // Act
        store.tapSlot(0)

        // Assert
        #expect(store.routine.move(at: 0) == nil)
    }

    @Test func test_tapSlot_whenSlotIsEmpty_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.tapSlot(3)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    private func makeFullStore() throws -> StudioStore {
        var routine = Routine()
        for index in 0..<Routine.slotCount {
            try routine.place(.clap, at: index)
        }
        return makeStore(routine: routine)
    }

    @Test func test_drop_whenTrayCardLandsOnSlot_placesCard() {
        // Arrange
        let store = makeStore()

        // Act
        store.drop(.spin, from: .tray, onSlot: 7)

        // Assert
        #expect(store.routine.move(at: 7) == .spin)
    }

    @Test func test_drop_whenSlotCardLandsOnOtherSlot_movesCard() {
        // Arrange
        let store = makeStore()
        store.drop(.stepTouch, from: .tray, onSlot: 0)

        // Act
        store.drop(.stepTouch, from: .slot(0), onSlot: 5)

        // Assert
        #expect(store.routine.slots == [nil, nil, nil, nil, nil, .stepTouch, nil, nil])
    }

    @Test func test_drop_whenSlotCardLandsOutsideTrain_clearsSlot() {
        // Arrange
        let store = makeStore()
        store.drop(.spin, from: .tray, onSlot: 0)

        // Act
        store.drop(.spin, from: .slot(0), onSlot: nil)

        // Assert
        #expect(store.routine.move(at: 0) == nil)
    }

    @Test func test_drop_whenSlotIsOutOfRange_leavesRoutineUnchanged() {
        // Arrange
        let store = makeStore()

        // Act
        store.drop(.spin, from: .tray, onSlot: 42)

        // Assert
        #expect(store.routine == Routine())
    }

    // MARK: - Autosave

    @Test func test_drop_whenRoutineChanges_savesRoutine() {
        // Arrange
        let store = makeStore()

        // Act
        store.drop(.wave, from: .tray, onSlot: 1)

        // Assert
        #expect(repository.saved.last == store.routine)
    }

    // MARK: - Long cards (F20)

    @Test func test_tapTrayCard_whenWave_coversTheFirstPair() {
        // Arrange
        let store = makeStore()

        // Act
        let landedOn = store.tapTrayCard(.wave)

        // Assert
        #expect(landedOn == 0 && store.routine.slots == [.wave, .wave, nil, nil, nil, nil, nil, nil])
    }

    @Test func test_tapTrayCard_whenWaveHasNoFreePair_countsTheTapSoTheTrainCanShake() {
        // Arrange: counts 2, 4, 6 and 8 are free, but no pair is.
        let store = makeStore()
        for count in [0, 2, 4, 6] {
            store.drop(.clap, from: .tray, onSlot: count)
        }

        // Act
        let landedOn = store.tapTrayCard(.wave)

        // Assert
        #expect(landedOn == nil && store.fullTrainTaps == 1)
    }

    @Test func test_tapSlot_whenSecondCountOfWave_takesTheWholeCardOff() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.wave)

        // Act
        store.tapSlot(1)

        // Assert
        #expect(store.routine.isEmpty)
    }

    @Test func test_drop_whenWaveFromTrayOnCountSix_snapsToFiveAndSix() {
        // Arrange
        let store = makeStore()

        // Act
        store.drop(.wave, from: .tray, onSlot: 5)

        // Assert
        #expect(store.routine.placements == [Placement(move: .wave, start: 4, length: .two)])
    }

    @Test func test_drop_whenWaveFromSlotOntoTwoCards_swapsThem() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.wave)
        store.drop(.clap, from: .tray, onSlot: 2)
        store.drop(.stomp, from: .tray, onSlot: 3)

        // Act
        store.drop(.wave, from: .slot(1), onSlot: 2)

        // Assert
        #expect(store.routine.slots == [.clap, .stomp, .wave, .wave, nil, nil, nil, nil])
    }

    @Test func test_drop_whenCardDoesNotFitWhereTheOtherWas_leavesRoutine() {
        // Arrange: a clap dropped on the wave would push the wave onto count 5 alone.
        let store = makeStore()
        store.tapTrayCard(.wave)
        store.drop(.clap, from: .tray, onSlot: 4)
        let before = store.routine

        // Act
        store.drop(.clap, from: .slot(4), onSlot: 0)

        // Assert
        #expect(store.routine == before)
    }

    @Test func test_cardCounts_whenCountIsHalfOfWave_isTheWholePair() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.wave)

        // Act
        let counts = store.cardCounts(covering: 1)

        // Assert
        #expect(counts == 0..<2)
    }

    @Test func test_cardCounts_whenCountIsEmpty_isNil() {
        // Arrange
        let store = makeStore()

        // Act
        let counts = store.cardCounts(covering: 3)

        // Assert
        #expect(counts == nil)
    }

    @Test func test_dropTarget_whenWaveHoversCountTwo_isTheFirstPair() {
        // Arrange
        let store = makeStore()

        // Act
        let target = store.dropTarget(for: .wave, hovering: 1)

        // Assert
        #expect(target == 0..<2)
    }

    @Test func test_dropTarget_whenClapHoversCountTwo_isJustThatCount() {
        // Arrange
        let store = makeStore()

        // Act
        let target = store.dropTarget(for: .clap, hovering: 1)

        // Assert
        #expect(target == 1..<2)
    }

    @Test func test_dropTarget_whenNotOverTheTrain_isNil() {
        // Arrange
        let store = makeStore()

        // Act
        let target = store.dropTarget(for: .wave, hovering: nil)

        // Assert
        #expect(target == nil)
    }

    @Test func test_drop_whenNothingChanges_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.drop(.wave, from: .tray, onSlot: nil)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_cycleRepeat_whenCalled_savesNextRepeatCount() {
        // Arrange
        let store = makeStore()

        // Act
        store.cycleRepeat()

        // Assert
        #expect(repository.saved.last?.repeatCount == .twice)
    }

    @Test func test_cycleRepeat_whenSavingFails_stillUpdatesRoutine() {
        // Arrange
        repository.saveError = StubError()
        let store = makeStore()

        // Act
        store.cycleRepeat()

        // Assert
        #expect(store.routine.repeatCount == .twice)
    }

    // MARK: - Clear all

    /// A store whose train holds a clap on count 1 and a jump on count 5, repeated twice.
    private func makeStoreWithCards() throws -> StudioStore {
        var routine = Routine(repeatCount: .twice)
        try routine.place(.clap, at: 0)
        try routine.place(.jump, at: 4)
        return makeStore(routine: routine)
    }

    @Test func test_clearAll_whenCardsArePlaced_emptiesTrainAndKeepsRepeat() throws {
        // Arrange
        let store = try makeStoreWithCards()

        // Act
        store.clearAll()

        // Assert
        #expect(store.routine == Routine(repeatCount: .twice))
    }

    @Test func test_clearAll_whenCardsArePlaced_savesEmptyTrain() throws {
        // Arrange
        let store = try makeStoreWithCards()

        // Act
        store.clearAll()

        // Assert
        #expect(repository.saved.last?.isEmpty == true)
    }

    @Test func test_clearAll_whenCardsArePlaced_offersUndo() throws {
        // Arrange
        let store = try makeStoreWithCards()

        // Act
        store.clearAll()

        // Assert
        #expect(store.canUndoClearAll)
    }

    @Test func test_clearAll_whenTrainIsEmpty_offersNoUndo() {
        // Arrange
        let store = makeStore()

        // Act
        store.clearAll()

        // Assert
        #expect(!store.canUndoClearAll)
    }

    @Test func test_clearAll_whenTrainIsEmpty_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.clearAll()

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_undoClearAll_afterClearAll_bringsCardsBack() throws {
        // Arrange
        let store = try makeStoreWithCards()
        let original = store.routine
        store.clearAll()

        // Act
        store.undoClearAll()

        // Assert
        #expect(store.routine == original)
    }

    @Test func test_undoClearAll_afterClearAll_savesCardsAgain() throws {
        // Arrange
        let store = try makeStoreWithCards()
        let original = store.routine
        store.clearAll()

        // Act
        store.undoClearAll()

        // Assert
        #expect(repository.saved.last == original)
    }

    @Test func test_undoClearAll_whenDone_offersNoFurtherUndo() throws {
        // Arrange
        let store = try makeStoreWithCards()
        store.clearAll()

        // Act
        store.undoClearAll()

        // Assert
        #expect(!store.canUndoClearAll)
    }

    @Test func test_undoClearAll_whenCardPlacedAfterClear_keepsNewCard() throws {
        // Arrange
        let store = try makeStoreWithCards()
        store.clearAll()
        store.drop(.sway, from: .tray, onSlot: 3)

        // Act
        store.undoClearAll()

        // Assert
        #expect(store.routine.slots == [nil, nil, nil, .sway, nil, nil, nil, nil])
    }

    @Test func test_cycleRepeat_afterClearAll_endsUndo() throws {
        // Arrange
        let store = try makeStoreWithCards()
        store.clearAll()

        // Act
        store.cycleRepeat()

        // Assert
        #expect(!store.canUndoClearAll)
    }

    /// Adding a card is a change to the routine, so it ends the chance to bring the old cards back.
    @Test func test_tapTrayCard_afterClearAll_endsUndo() throws {
        // Arrange
        let store = try makeStoreWithCards()
        store.clearAll()

        // Act
        store.tapTrayCard(.clap)

        // Assert
        #expect(!store.canUndoClearAll)
    }

    @Test func test_undoClearAll_whenNothingWasCleared_leavesRoutineUnchanged() throws {
        // Arrange
        let store = try makeStoreWithCards()
        let original = store.routine

        // Act
        store.undoClearAll()

        // Assert
        #expect(store.routine == original)
        #expect(repository.saved.isEmpty)
    }

    // MARK: - Playback

    @Test func test_prepareAudio_whenCalled_preparesTransport() async {
        // Arrange
        let store = makeStore()

        // Act
        await store.prepareAudio()

        // Assert
        #expect(transport.prepareCount == 1)
    }

    @Test func test_play_inTheJungle_startsTheJunglesFullBand() {
        // Arrange
        let store = makeStore()

        // Act
        store.play(in: .jungle)

        // Assert
        #expect(transport.startedMusic == [WorldMusic(world: .jungle, layers: .all)])
    }

    @Test func test_changePlace_whilePlaying_startsAgainInTheNewPlace() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)

        // Act
        store.changePlace(to: .jungle)

        // Assert
        #expect(transport.startedMusic == [.studio, WorldMusic(world: .jungle, layers: .all)] && store.isPlaying)
    }

    @Test func test_changePlace_whileStopped_doesNotPlay() {
        // Arrange
        let store = makeStore()

        // Act
        store.changePlace(to: .jungle)

        // Assert
        #expect(transport.startedMusic.isEmpty && !store.isPlaying)
    }

    @Test func test_play_whenStarted_alwaysCountsIn() {
        // Arrange
        let store = makeStore()

        // Act
        store.play(in: .studio)

        // Assert
        #expect(transport.startedClocks.last?.countInBeats == BeatClock.countInBeatCount)
    }

    @Test func test_play_whenRepeatIsFourTimes_startsTransportWithMatchingClock() {
        // Arrange
        let store = makeStore(routine: Routine(repeatCount: .fourTimes))

        // Act
        store.play(in: .studio)

        // Assert
        let expected = BeatClock(sampleRate: Self.sampleRate, tempoBPM: StudioStore.tempoBPM, hasCountIn: true, repeats: 4)
        #expect(transport.startedClocks == [expected])
    }

    @Test func test_play_whenTransportFails_staysStopped() {
        // Arrange
        transport.startError = StubError()
        let store = makeStore()

        // Act
        store.play(in: .studio)

        // Assert
        #expect(!store.isPlaying)
    }

    @Test func test_play_whenStarted_runsTicker() {
        // Arrange
        let store = makeStore()

        // Act
        store.play(in: .studio)

        // Assert
        #expect(ticker.isRunning)
    }

    @Test func test_tick_whenAudioReachesSecondRoutineBeat_movesPlayheadThere() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)
        transport.currentFrame = Self.countInFrames + Self.framesPerBeat

        // Act
        store.tick()

        // Assert
        #expect(store.playhead?.count == 1)
    }

    @Test func test_tick_whenAudioHasNotBeenHeardYet_keepsPlayheadEmpty() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)
        transport.currentFrame = -500

        // Act
        store.tick()

        // Assert
        #expect(store.playhead == nil)
    }

    @Test func test_tick_whenTransportWaitsForAudioToBeReady_staysPlaying() {
        // Arrange: a play that waits for the warm-up reports playing, with no frame yet (I-022).
        let store = makeStore()
        store.play(in: .studio)
        transport.currentFrame = nil

        // Act
        store.tick()

        // Assert
        #expect(store.isPlaying)
    }

    @Test func test_tick_whenPerformanceIsOver_stopsPlayback() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)
        transport.currentFrame = Self.countInFrames + 8 * Self.framesPerBeat

        // Act
        store.tick()

        // Assert
        #expect(!store.isPlaying)
    }

    @Test func test_tick_whenAudioWasInterrupted_stopsPlayback() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)
        transport.isPlaying = false

        // Act
        store.tick()

        // Assert
        #expect(!store.isPlaying)
    }

    @Test func test_stop_whenPlaying_clearsPlayhead() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)
        store.tick()

        // Act
        store.stop()

        // Assert
        #expect(store.playhead == nil)
    }

    @Test func test_stop_whenPlaying_stopsTicker() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)

        // Act
        store.stop()

        // Assert
        #expect(!ticker.isRunning)
    }

    @Test func test_togglePlayback_whenPlaying_stopsTransport() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)

        // Act
        store.togglePlayback(in: .studio)

        // Assert
        #expect(transport.stopCount == 1)
    }

    // MARK: - Derived state

    @Test func test_stageCue_whenStopped_isIdle() {
        // Arrange
        let store = makeStore()

        // Act
        let cue = store.stageCue

        // Assert
        #expect(cue == .idle)
    }

    @Test func test_stageCue_whenPlayheadIsOnPlacedMove_dancesThatMove() {
        // Arrange
        let store = makeStore()
        store.drop(.sway, from: .tray, onSlot: 0)
        store.play(in: .studio)
        transport.currentFrame = Self.countInFrames

        // Act
        store.tick()

        // Assert
        #expect(store.stageCue == .dance(DanceBeat(
            move: .sway, beat: BeatClock.countInBeatCount, isOffBeat: false,
            beatDuration: StudioStore.beatDuration
        )))
    }

    @Test func test_trayMoves_whenStarterDancer_offersEveryCoreMove() {
        // Arrange
        let store = makeStore()

        // Act
        let tray = store.trayMoves(for: .bau)

        // Assert
        #expect(tray.map(\.id) == MoveCatalog.standard.moves.filter(\.isCore).map(\.id))
    }

    @Test func test_trayMoves_whenRobotDances_addsRobotDanceAfterCoreMoves() {
        // Arrange
        let store = makeStore()

        // Act
        let tray = store.trayMoves(for: .robot)

        // Assert
        #expect(tray.map(\.id) == MoveCatalog.standard.moves.filter(\.isCore).map(\.id) + [.robotDance])
    }

    @Test func test_upcomingPosition_whenCountingInOnEight_isFirstRoutineCount() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)
        transport.currentFrame = 3 * Self.framesPerBeat
        store.tick()

        // Act
        let upcoming = store.upcomingPosition

        // Assert
        #expect(upcoming?.section == .routine)
    }

    @Test func test_upcomingPosition_whenOnLastBeat_isNil() {
        // Arrange
        let store = makeStore()
        store.play(in: .studio)
        transport.currentFrame = Self.countInFrames + 7 * Self.framesPerBeat
        store.tick()

        // Act
        let upcoming = store.upcomingPosition

        // Assert
        #expect(upcoming == nil)
    }
}
