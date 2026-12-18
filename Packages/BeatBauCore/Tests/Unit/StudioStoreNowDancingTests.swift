import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// What is being danced right now (`StudioStore+NowDancing`), as the train, "Jetzt du!" and the
/// TV stage read it.
@MainActor
struct StudioStoreNowDancingTests {
    /// The test transport's sample rate (`TransportDouble`).
    private static let sampleRate = 44_100.0
    /// Derived from the app's tempo, so these tests follow a tempo change.
    private static let framesPerBeat = Int64(sampleRate * 60 / StudioStore.tempoBPM)
    /// Every performance counts in for four beats before count 1.
    private static let countInFrames = 4 * framesPerBeat
    private static let lastCount = Routine.slotCount - 1

    private let transport = TransportDouble()
    private let ticker = TickerDouble()
    private let repository = RepositoryDouble()

    /// A store with a sway on count 1 and a clap on count 2; counts 3 to 8 are empty.
    private func makeStore() -> StudioStore {
        let store = StudioStore(transport: transport, repository: repository, ticker: ticker)
        store.drop(.sway, from: .tray, onSlot: 0)
        store.drop(.clap, from: .tray, onSlot: 1)
        return store
    }

    /// Plays from the top and moves the audio clock to the given frame.
    private func play(_ store: StudioStore, atFrame frame: Int64) {
        store.play(in: .studio)
        transport.currentFrame = frame
        store.tick()
    }

    // MARK: - sceneCue (D16)

    @Test func test_sceneCue_whenStopped_isStill() {
        // Arrange
        let store = makeStore()

        // Act
        let cue = store.sceneCue

        // Assert
        #expect(cue == .still)
    }

    @Test func test_sceneCue_whenOnTheFirstCount_followsTheBeatHeard() {
        // Arrange
        let store = makeStore()

        // Act
        play(store, atFrame: Self.countInFrames)

        // Assert
        let expected = SceneBeat(number: 4, isOffBeat: false, isCountIn: false, beatDuration: StudioStore.beatDuration)
        #expect(store.sceneCue == .beat(expected))
    }

    // MARK: - litCount

    @Test func test_litCount_whenOnSecondCount_isOne() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames + Self.framesPerBeat)

        // Act
        let lit = store.litCount

        // Assert
        #expect(lit == 1)
    }

    @Test func test_litCount_whenCountingIn_isNil() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.framesPerBeat)

        // Act
        let lit = store.litCount

        // Assert
        #expect(lit == nil)
    }

    @Test func test_litCount_whenStopped_isNil() {
        // Arrange
        let store = makeStore()

        // Act
        let lit = store.litCount

        // Assert
        #expect(lit == nil)
    }

    // MARK: - currentCard

    @Test func test_currentCard_whenOnPlacedMove_isThatMovesCard() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames)

        // Act
        let card = store.currentCard

        // Assert
        #expect(card?.id == .sway)
    }

    @Test func test_currentCard_whenOnEmptyCount_isNil() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames + 2 * Self.framesPerBeat)

        // Act
        let card = store.currentCard

        // Assert
        #expect(card == nil)
    }

    @Test func test_currentCard_whenCountingIn_isNil() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: 0)

        // Act
        let card = store.currentCard

        // Assert
        #expect(card == nil)
    }

    // MARK: - A long card (F20)

    /// A store with a wave on counts 1–2 and a clap on count 3.
    private func makeStoreWithWave() -> StudioStore {
        let store = StudioStore(transport: transport, repository: repository, ticker: ticker)
        store.tapTrayCard(.wave)
        store.tapTrayCard(.clap)
        return store
    }

    @Test func test_litCounts_whenOnSecondCountOfWave_isBothCounts() {
        // Arrange
        let store = makeStoreWithWave()
        play(store, atFrame: Self.countInFrames + Self.framesPerBeat)

        // Act
        let lit = store.litCounts

        // Assert
        #expect(lit == 0..<2)
    }

    @Test func test_litCounts_whenOnOneCountCard_isJustThatCount() {
        // Arrange
        let store = makeStoreWithWave()
        play(store, atFrame: Self.countInFrames + 2 * Self.framesPerBeat)

        // Act
        let lit = store.litCounts

        // Assert
        #expect(lit == 2..<3)
    }

    @Test func test_countInLitMove_whenOnSecondCountOfWave_isOne() {
        // Arrange
        let store = makeStoreWithWave()
        play(store, atFrame: Self.countInFrames + Self.framesPerBeat)

        // Act
        let count = store.countInLitMove

        // Assert
        #expect(count == 1)
    }

    @Test func test_countInLitMove_whenStopped_isNil() {
        // Arrange
        let store = makeStoreWithWave()

        // Act
        let count = store.countInLitMove

        // Assert
        #expect(count == nil)
    }

    @Test func test_upcomingCard_whenOnFirstCountOfWave_isTheCardAfterTheWave() {
        // Arrange
        let store = makeStoreWithWave()
        play(store, atFrame: Self.countInFrames)

        // Act
        let card = store.upcomingCard

        // Assert
        #expect(card?.id == .clap)
    }

    @Test func test_upcomingCard_whenOnSecondCountOfWave_isTheCardAfterTheWave() {
        // Arrange
        let store = makeStoreWithWave()
        play(store, atFrame: Self.countInFrames + Self.framesPerBeat)

        // Act
        let card = store.upcomingCard

        // Assert
        #expect(card?.id == .clap)
    }

    // MARK: - upcomingCard

    @Test func test_upcomingCard_whenNextCountHasCard_isThatCard() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames)

        // Act
        let card = store.upcomingCard

        // Assert
        #expect(card?.id == .clap)
    }

    @Test func test_upcomingCard_whenCountingInOnEight_isFirstCountsCard() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: 3 * Self.framesPerBeat)

        // Act
        let card = store.upcomingCard

        // Assert
        #expect(card?.id == .sway)
    }

    @Test func test_upcomingCard_whenStopped_isNil() {
        // Arrange
        let store = makeStore()

        // Act
        let card = store.upcomingCard

        // Assert
        #expect(card == nil)
    }

    // MARK: - isOnLastBeat

    @Test func test_isOnLastBeat_whenOnLastCount_isTrue() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames + Int64(Self.lastCount) * Self.framesPerBeat)

        // Act
        let isLast = store.isOnLastBeat

        // Assert
        #expect(isLast)
    }

    @Test func test_isOnLastBeat_whenOnFirstCount_isFalse() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames)

        // Act
        let isLast = store.isOnLastBeat

        // Assert
        #expect(!isLast)
    }

    @Test func test_isOnLastBeat_whenStopped_isFalse() {
        // Arrange
        let store = makeStore()

        // Act
        let isLast = store.isOnLastBeat

        // Assert
        #expect(!isLast)
    }

    // MARK: - isOnBeat

    @Test func test_isOnBeat_whenBeatJustLanded_isTrue() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames)

        // Act
        let onBeat = store.isOnBeat

        // Assert
        #expect(onBeat)
    }

    @Test func test_isOnBeat_whenInSecondHalfOfBeat_isFalse() {
        // Arrange
        let store = makeStore()
        play(store, atFrame: Self.countInFrames + Self.framesPerBeat / 2)

        // Act
        let onBeat = store.isOnBeat

        // Assert
        #expect(!onBeat)
    }

    @Test func test_isOnBeat_whenStopped_isFalse() {
        // Arrange
        let store = makeStore()

        // Act
        let onBeat = store.isOnBeat

        // Assert
        #expect(!onBeat)
    }
}
