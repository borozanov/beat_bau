import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// The jungle's Show (F24) with the real player and quest book over test doubles: the music is
/// moved by hand (`TransportDouble`), the Show lands in a test repository.
@MainActor
struct ShowStoreTests {
    private static let framesPerBeat = Int64(44_100 * 60 / PerformancePlayer.tempoBPM)
    private static let countInFrames = 4 * framesPerBeat
    private static let jungleShow = WorldShow(moves: [.stomp, .clap, .jump, .spin])

    private let transport = TransportDouble()
    private let ticker = TickerDouble()
    private let repository = QuestProgressRepositoryDouble()
    private let player: PerformancePlayer
    private let book: QuestBook

    init() {
        player = PerformancePlayer(transport: transport, ticker: ticker)
        book = QuestBook(repository: repository)
    }

    private func makeStore(layers: WorldLayers = [.bass, .drums], routine: Routine = Routine()) -> ShowStore {
        ShowStore(
            visit: ShowVisit(world: .jungle, show: Self.jungleShow, layers: layers),
            player: player,
            questBook: book,
            routine: routine
        )
    }

    /// A store with one stomp on count 1.
    private func makeStoreWithACard(layers: WorldLayers = [.bass, .drums]) -> ShowStore {
        let store = makeStore(layers: layers)
        store.tapTrayCard(.stomp)
        return store
    }

    /// Plays the current performance to its end.
    private func finishPerformance() throws {
        transport.currentFrame = try #require(transport.startedClocks.last).totalFrames
        player.tick()
    }

    // MARK: - The tray and ▶

    @Test func test_trayMoves_areTheWorldsCardsInOrder() {
        // Arrange
        let store = makeStore()

        // Act
        let moves = store.trayMoves.map(\.id)

        // Assert
        #expect(moves == [.stomp, .clap, .jump, .spin])
    }

    @Test func test_canDance_withAnEmptyTrain_isFalse() {
        // Arrange / Act
        let store = makeStore()

        // Assert
        #expect(!store.canDance)
    }

    /// One card is a dance: nothing is judged, and the empty counts are rests.
    @Test func test_canDance_withOneCard_isTrue() {
        // Arrange / Act
        let store = makeStoreWithACard()

        // Assert
        #expect(store.canDance)
    }

    @Test func test_toggleDance_withAnEmptyTrain_playsNothing() {
        // Arrange
        let store = makeStore()

        // Act
        store.toggleDance()

        // Assert
        #expect(transport.startedClocks.isEmpty && store.phase == .building)
    }

    @Test func test_toggleDance_withACard_playsTheBarOnceAfterTheCountIn() throws {
        // Arrange
        let store = makeStoreWithACard()

        // Act
        store.toggleDance()

        // Assert
        let clock = try #require(transport.startedClocks.last)
        #expect(clock.repeats == 1 && clock.countInBeats == 4 && store.phase == .dancing)
    }

    @Test func test_toggleDance_playsInTheWorldAsAwakeAsItIs() {
        // Arrange
        let store = makeStoreWithACard(layers: .bass)

        // Act
        store.toggleDance()

        // Assert
        #expect(transport.startedMusic == [WorldMusic(world: .jungle, layers: .bass)])
    }

    @Test func test_toggleDance_whileDancing_stopsAndRecordsNothing() {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()

        // Act
        store.toggleDance()

        // Assert
        #expect(!store.isPlaying && store.phase == .building && !store.isDanced)
    }

    @Test func test_toggleDance_whenTheMusicCantStart_staysBuilding() {
        // Arrange
        let store = makeStoreWithACard()
        transport.startError = StubError()

        // Act
        store.toggleDance()

        // Assert
        #expect(!store.isPlaying && store.phase == .building)
    }

    // MARK: - The melody wakes

    @Test func test_danceEnded_theFirstTime_recordsTheShowWithThreeStars() throws {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()

        // Act
        try finishPerformance()

        // Assert
        #expect(book.stars(forStop: .show, in: .jungle) == Stars.most && repository.saved.count == 1)
    }

    @Test func test_danceEnded_theFirstTime_wakesTheMelodyAndDancesAgainWithItAtOnce() throws {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()

        // Act
        try finishPerformance()

        // Assert
        let clock = try #require(transport.startedClocks.last)
        #expect(store.layers == [.bass, .drums, .melody] && store.phase == .waking && clock.countInBeats == 0)
        #expect(transport.startedMusic.last == WorldMusic(world: .jungle, layers: [.bass, .drums, .melody]))
    }

    @Test func test_wakingDanceEnded_goesBackToBuildingWithTheCardsKept() throws {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()
        try finishPerformance()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.phase == .building && !store.isPlaying && store.routine.move(at: 0) == .stomp)
    }

    @Test func test_danceEnded_afterTheMelodyWoke_playsInTheWokenWorld() throws {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()
        try finishPerformance()
        try finishPerformance()

        // Act
        store.toggleDance()

        // Assert
        #expect(transport.startedMusic.last == WorldMusic(world: .jungle, layers: [.bass, .drums, .melody]))
    }

    @Test func test_danceEnded_whenTheShowWasDancedBefore_wakesNothingNew() throws {
        // Arrange: the melody woke on an earlier visit.
        repository.stored = QuestProgress(stops: [.jungle: [.show: 3]])
        let book = QuestBook(repository: repository)
        let store = ShowStore(
            visit: ShowVisit(world: .jungle, show: Self.jungleShow, layers: .melody),
            player: player,
            questBook: book
        )
        store.tapTrayCard(.clap)
        store.toggleDance()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.phase == .building && transport.startedClocks.count == 1 && repository.saved.isEmpty)
    }

    /// With the champion beaten the world is fully awake: the Show still gets its tick, and there is
    /// no melody left to wake.
    @Test func test_danceEnded_inAWorldAlreadyAwake_recordsTheShowWithoutDancingAgain() throws {
        // Arrange
        let store = makeStoreWithACard(layers: .all)
        store.toggleDance()

        // Act
        try finishPerformance()

        // Assert
        #expect(store.isDanced && store.phase == .building && transport.startedClocks.count == 1)
    }

    @Test func test_interruption_midDance_recordsNothingAndKeepsTheCards() {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()
        transport.isPlaying = false

        // Act
        player.tick()

        // Assert
        #expect(!store.isDanced && store.phase == .building && store.routine.move(at: 0) == .stomp)
    }

    @Test func test_stop_midDance_recordsNothingAndKeepsTheCards() {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()

        // Act
        store.stop()

        // Assert
        #expect(!store.isDanced && !store.isPlaying && store.routine.move(at: 0) == .stomp)
    }

    // MARK: - What is danced

    @Test func test_stageCue_onTheFirstCount_dancesItsCard() {
        // Arrange
        let store = makeStoreWithACard()
        store.toggleDance()

        // Act
        transport.currentFrame = Self.countInFrames
        player.tick()

        // Assert
        guard case let .dance(beat) = store.stageCue else {
            Issue.record("The dancer isn't dancing: \(store.stageCue)")
            return
        }
        #expect(beat.move == .stomp)
    }

    /// The train lights as the studio's does (`TrainBoard`): a long card for both its counts.
    @Test func test_litCounts_onTheSecondCountOfALongCard_lightTheWholePair() {
        // Arrange
        let store = makeStore()
        store.tapTrayCard(.jump)
        store.toggleDance()

        // Act
        transport.currentFrame = Self.countInFrames + Self.framesPerBeat
        player.tick()

        // Assert
        #expect(store.litCounts == 0..<2 && store.countInLitMove == 1)
    }

    @Test func test_sceneCue_whileStopped_isStill() {
        // Arrange / Act
        let store = makeStoreWithACard()

        // Assert
        #expect(store.sceneCue == .still)
    }

    // MARK: - Building the train

    @Test func test_tapTrayCard_aLongCard_coversAPair() {
        // Arrange
        let store = makeStore()

        // Act
        let landedOn = store.tapTrayCard(.jump)

        // Assert
        #expect(landedOn == 0 && store.routine.placement(covering: 1)?.move == .jump)
    }

    @Test func test_tapTrayCard_whenTheTrainIsFull_countsTheTapAndKeepsTheCards() {
        // Arrange
        let store = makeStore()
        for _ in 0..<Routine.slotCount {
            store.tapTrayCard(.clap)
        }
        let full = store.routine

        // Act
        let landedOn = store.tapTrayCard(.stomp)

        // Assert
        #expect(landedOn == nil && store.fullTrainTaps == 1 && store.routine == full)
    }

    @Test func test_tapSlot_takesTheCardOff() {
        // Arrange
        let store = makeStoreWithACard()

        // Act
        store.tapSlot(0)

        // Assert
        #expect(store.routine.isEmpty && !store.canDance)
    }

    @Test func test_drop_aTrainCardOffTheTrain_takesItOff() {
        // Arrange
        let store = makeStoreWithACard()

        // Act
        store.drop(.stomp, from: .slot(0), onSlot: nil)

        // Assert
        #expect(store.routine.isEmpty)
    }

    @Test func test_drop_aTrayCardOnACount_putsItThere() {
        // Arrange
        let store = makeStore()

        // Act
        store.drop(.clap, from: .tray, onSlot: 5)

        // Assert
        #expect(store.routine.move(at: 5) == .clap)
    }
}
