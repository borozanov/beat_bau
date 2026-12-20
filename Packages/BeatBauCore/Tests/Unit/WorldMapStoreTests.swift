import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// The jungle's map (F21) over a real quest book with a test repository.
@MainActor
struct WorldMapStoreTests {
    private let repository = QuestProgressRepositoryDouble()

    private func makeStore() -> (WorldMapStore, QuestBook) {
        let book = QuestBook(repository: repository)
        return (WorldMapStore(world: .jungle, book: book), book)
    }

    @Test func test_steps_atTheStart_openOnlyTheCopyStopAsNext() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let steps = store.steps

        // Assert
        #expect(steps.map(\.state) == [.open, .closed, .closed] && steps.map(\.isNext) == [true, false, false])
    }

    @Test func test_steps_showWhatEachStepIs() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let kinds = store.steps.map(\.kind)

        // Assert
        #expect(kinds == [.copy, .groove, .finale])
    }

    @Test func test_steps_whenTheBookRecordsAStop_followAtOnce() {
        // Arrange
        let (store, book) = makeStore()

        // Act
        book.recordStop(.copy, in: .jungle, stars: 2)

        // Assert
        #expect(store.steps.map(\.state) == [.passed(stars: 2), .open, .closed] && store.steps[1].isNext)
    }

    @Test func test_layers_followTheStopsPassed() {
        // Arrange
        let (store, book) = makeStore()

        // Act
        book.recordStop(.copy, in: .jungle, stars: 1)

        // Assert
        #expect(store.layers == .bass)
    }

    @Test func test_battle_forAClosedStep_isNil() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let battle = store.battle(for: .finale)

        // Assert
        #expect(battle == nil)
    }

    @Test func test_battle_forTheNextStep_opensItAsAwakeAsTheWorldIs() throws {
        // Arrange
        let (store, book) = makeStore()
        book.recordStop(.copy, in: .jungle, stars: 3)

        // Act
        let battle = try #require(store.battle(for: .stop(.groove)))

        // Assert
        #expect(battle.goal == .stop(.groove, wakes: .drums) && battle.layers == .bass)
    }

    // MARK: - The Show (F24)

    @Test func test_showState_atTheStart_isOpenBesideTheFirstStop() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let state = store.showState

        // Assert
        #expect(state == .open && store.steps.map(\.isNext) == [true, false, false])
    }

    @Test func test_showState_whenTheBookRecordsTheShow_followsAtOnce() {
        // Arrange
        let (store, book) = makeStore()

        // Act
        book.recordStop(.show, in: .jungle, stars: 3)

        // Assert
        #expect(store.showState == .passed(stars: 3) && store.layers == .melody)
    }

    @Test func test_showVisit_opensTheJunglesShowAsAwakeAsItIs() throws {
        // Arrange
        repository.stored = QuestProgress(stops: [.jungle: [.copy: 3, .groove: 1]])
        let (store, _) = makeStore()

        // Act
        let visit = try #require(store.showVisit())

        // Assert
        #expect(visit.world == .jungle && visit.layers == [.bass, .drums] && visit.show == WorldScript.jungle.show)
    }

    @Test func test_showVisit_inIceOnceItsOpen_opensIcesShow() throws {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (store, _) = makeStore()
        store.goToNextWorld()

        // Act
        let visit = try #require(store.showVisit())

        // Assert
        #expect(visit.world == .ice && visit.layers == .asleep)
    }

    // MARK: - The way to the next world

    @Test func test_neighbours_inTheJungle_areNoneBeforeAndIceAfter() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let previous = store.previousWorld
        let next = store.nextWorld

        // Assert
        #expect(previous == nil && next == .ice)
    }

    @Test func test_isNextWorldOpen_untilRexIsBeaten_isFalse() {
        // Arrange
        repository.stored = QuestProgress(stops: [.jungle: [.copy: 3, .groove: 3]])
        let (store, _) = makeStore()

        // Act
        let isOpen = store.isNextWorldOpen

        // Assert
        #expect(!isOpen)
    }

    @Test func test_isNextWorldOpen_whenTheBookRecordsRexsDefeat_followsAtOnce() {
        // Arrange
        let (store, book) = makeStore()

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(store.isNextWorldOpen)
    }

    /// The way to Ice shows Ice as the child has made it, not the jungle's layers.
    @Test func test_layersOf_ice_followIcesOwnStops() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3], stops: [.ice: [.copy: 2]])
        let (store, _) = makeStore()

        // Act
        let layers = store.layers(of: .ice)

        // Assert
        #expect(layers == .bass && store.layers == .all)
    }

    @Test func test_goToNextWorld_whileItIsClosed_staysInTheJungle() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .jungle)
    }

    @Test func test_goToNextWorld_onceRexIsBeaten_showsIceAsleepWithItsFirstStopNext() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (store, _) = makeStore()

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .ice && store.layers == .asleep && store.steps.map(\.isNext) == [true, false, false])
    }

    @Test func test_goToNextWorld_inIce_staysInIce() {
        // Arrange
        let store = WorldMapStore(world: .ice, book: QuestBook(repository: repository))

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .ice && store.nextWorld == nil)
    }

    @Test func test_goToPreviousWorld_fromIce_showsTheJungle() {
        // Arrange
        let store = WorldMapStore(world: .ice, book: QuestBook(repository: repository))

        // Act
        store.goToPreviousWorld()

        // Assert
        #expect(store.world == .jungle)
    }

    @Test func test_goToPreviousWorld_inTheJungle_staysInTheJungle() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        store.goToPreviousWorld()

        // Assert
        #expect(store.world == .jungle)
    }

    @Test func test_champion_inIce_isThePenguinInBerry() {
        // Arrange
        let store = WorldMapStore(world: .ice, book: QuestBook(repository: repository))

        // Act / Assert
        #expect(store.championAvatar == .penguin && store.championSkin == .berry)
    }

    @Test func test_champion_isRexInGreen() {
        // Arrange
        let (store, _) = makeStore()

        // Act / Assert
        #expect(store.championAvatar == .dino && store.championSkin == .leaf)
    }
}
