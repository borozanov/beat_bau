import AvatarKit
import Testing
@testable import BeatBau

@MainActor
struct StudioStoreTests {
    private static let framesPerBeat: Int64 = 26_460

    private let transport = TransportDouble()
    private let ticker = TickerDouble()
    private let repository = RepositoryDouble()

    private func makeStore() -> StudioStore {
        StudioStore(transport: transport, repository: repository, ticker: ticker)
    }

    // MARK: - Restoring

    @Test func test_init_whenRoutineWasSaved_restoresIt() throws {
        // Arrange
        var saved = Routine(repeatCount: .twice, isMirrored: true, hasCountIn: false, characterColor: .berry)
        try saved.place(.stomp, at: 4)
        repository.stored = saved

        // Act
        let store = makeStore()

        // Assert
        #expect(store.routine == saved)
    }

    @Test func test_init_whenLoadingFails_startsWithEmptyRoutine() {
        // Arrange
        repository.loadError = StubError()

        // Act
        let store = makeStore()

        // Assert
        #expect(store.routine == Routine())
    }

    // MARK: - Building

    @Test func test_tapSlot_whenCardIsSelected_placesCard() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.clap)

        // Act
        store.tapSlot(2)

        // Assert
        #expect(store.routine.move(at: 2) == .clap)
    }

    @Test func test_tapSlot_whenNothingIsSelected_clearsSlot() {
        // Arrange
        let store = makeStore()
        store.drop(.clap, from: .tray, onSlot: 2)

        // Act
        store.tapSlot(2)

        // Assert
        #expect(store.routine.move(at: 2) == nil)
    }

    @Test func test_tapSlot_whenSlotAlreadyShowsSelectedCard_clearsSlot() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.clap)
        store.tapSlot(2)

        // Act
        store.tapSlot(2)

        // Assert
        #expect(store.routine.move(at: 2) == nil)
    }

    @Test func test_tapTrayCard_whenTappedTwice_deselects() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.clap)

        // Act
        store.tapTrayCard(.clap)

        // Assert
        #expect(store.selectedMove == nil)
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
        store.drop(.spin, from: .tray, onSlot: 0)

        // Act
        store.drop(.spin, from: .slot(0), onSlot: 5)

        // Assert
        #expect(store.routine.slots == [nil, nil, nil, nil, nil, .spin, nil, nil])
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

    @Test func test_drop_whenNothingChanges_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.drop(.wave, from: .tray, onSlot: nil)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_toggleMirror_whenCalled_savesMirroredRoutine() {
        // Arrange
        let store = makeStore()

        // Act
        store.toggleMirror()

        // Assert
        #expect(repository.saved.last?.isMirrored == true)
    }

    @Test func test_cycleRepeat_whenCalled_savesNextRepeatCount() {
        // Arrange
        let store = makeStore()

        // Act
        store.cycleRepeat()

        // Assert
        #expect(repository.saved.last?.repeatCount == .twice)
    }

    @Test func test_toggleCountIn_whenCalled_savesCountInOff() {
        // Arrange
        let store = makeStore()

        // Act
        store.toggleCountIn()

        // Assert
        #expect(repository.saved.last?.hasCountIn == false)
    }

    @Test func test_setSkin_whenSkinIsKnown_savesMatchingColor() {
        // Arrange
        let store = makeStore()

        // Act
        store.setSkin(.ocean)

        // Assert
        #expect(repository.saved.last?.characterColor == .ocean)
    }

    @Test func test_setSkin_whenSkinIsUnknown_doesNotSave() {
        // Arrange
        let store = makeStore()

        // Act
        store.setSkin(SkinID(rawValue: "plaid"))

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_currentSkin_whenRoutineWasSavedWithColor_isMatchingSkin() {
        // Arrange
        repository.stored = Routine(characterColor: .berry)
        let store = makeStore()

        // Act
        let skin = store.currentSkin

        // Assert
        #expect(skin == .berry)
    }

    @Test func test_toggleMirror_whenSavingFails_stillUpdatesRoutine() {
        // Arrange
        repository.saveError = StubError()
        let store = makeStore()

        // Act
        store.toggleMirror()

        // Assert
        #expect(store.routine.isMirrored)
    }

    // MARK: - Playback

    @Test func test_play_whenRepeatIsFourTimes_startsTransportWithMatchingClock() {
        // Arrange
        repository.stored = Routine(repeatCount: .fourTimes, hasCountIn: true)
        let store = makeStore()

        // Act
        store.play()

        // Assert
        let expected = BeatClock(sampleRate: 44_100, tempoBPM: 100, hasCountIn: true, repeats: 4)
        #expect(transport.startedClocks == [expected])
    }

    @Test func test_play_whenTransportFails_staysStopped() {
        // Arrange
        transport.startError = StubError()
        let store = makeStore()

        // Act
        store.play()

        // Assert
        #expect(!store.isPlaying)
    }

    @Test func test_play_whenStarted_runsTicker() {
        // Arrange
        let store = makeStore()

        // Act
        store.play()

        // Assert
        #expect(ticker.isRunning)
    }

    @Test func test_tick_whenAudioReachesSecondRoutineBeat_movesPlayheadThere() {
        // Arrange
        repository.stored = Routine(hasCountIn: false)
        let store = makeStore()
        store.play()
        transport.currentFrame = Self.framesPerBeat

        // Act
        store.tick()

        // Assert
        #expect(store.playhead?.count == 1)
    }

    @Test func test_tick_whenAudioHasNotBeenHeardYet_keepsPlayheadEmpty() {
        // Arrange
        let store = makeStore()
        store.play()
        transport.currentFrame = -500

        // Act
        store.tick()

        // Assert
        #expect(store.playhead == nil)
    }

    @Test func test_tick_whenPerformanceIsOver_stopsPlayback() {
        // Arrange
        repository.stored = Routine(hasCountIn: false)
        let store = makeStore()
        store.play()
        transport.currentFrame = 8 * Self.framesPerBeat

        // Act
        store.tick()

        // Assert
        #expect(!store.isPlaying)
    }

    @Test func test_tick_whenAudioWasInterrupted_stopsPlayback() {
        // Arrange
        let store = makeStore()
        store.play()
        transport.isPlaying = false

        // Act
        store.tick()

        // Assert
        #expect(!store.isPlaying)
    }

    @Test func test_stop_whenPlaying_clearsPlayhead() {
        // Arrange
        let store = makeStore()
        store.play()
        store.tick()

        // Act
        store.stop()

        // Assert
        #expect(store.playhead == nil)
    }

    @Test func test_stop_whenPlaying_stopsTicker() {
        // Arrange
        let store = makeStore()
        store.play()

        // Act
        store.stop()

        // Assert
        #expect(!ticker.isRunning)
    }

    @Test func test_togglePlayback_whenPlaying_stopsTransport() {
        // Arrange
        let store = makeStore()
        store.play()

        // Act
        store.togglePlayback()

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
        repository.stored = Routine(hasCountIn: false)
        let store = makeStore()
        store.drop(.jump, from: .tray, onSlot: 0)
        store.play()

        // Act
        store.tick()

        // Assert
        #expect(store.stageCue == .dance(DanceBeat(
            move: .jump, beat: 0, isOffBeat: false, isMirrored: false, beatDuration: StudioStore.beatDuration
        )))
    }

    @Test func test_upcomingPosition_whenCountingInOnEight_isFirstRoutineCount() {
        // Arrange
        let store = makeStore()
        store.play()
        transport.currentFrame = 3 * Self.framesPerBeat
        store.tick()

        // Act
        let upcoming = store.upcomingPosition

        // Assert
        #expect(upcoming?.section == .routine)
    }

    @Test func test_upcomingPosition_whenOnLastBeat_isNil() {
        // Arrange
        repository.stored = Routine(hasCountIn: false)
        let store = makeStore()
        store.play()
        transport.currentFrame = 7 * Self.framesPerBeat
        store.tick()

        // Act
        let upcoming = store.upcomingPosition

        // Assert
        #expect(upcoming == nil)
    }
}
