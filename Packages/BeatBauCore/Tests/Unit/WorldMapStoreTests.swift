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

    /// The world is whole from the start (D20), and a stop passed changes nothing in it.
    @Test func test_layers_atTheStartAndAfterAStop_areWhole() {
        // Arrange
        let (store, book) = makeStore()
        let atTheStart = store.layers

        // Act
        book.recordStop(.copy, in: .jungle, stars: 1)

        // Assert
        #expect(atTheStart == .all && store.layers == .all)
    }

    @Test func test_battle_forAClosedStep_isNil() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let battle = store.battle(for: .finale)

        // Assert
        #expect(battle == nil)
    }

    @Test func test_battle_forTheNextStep_opensThatStop() throws {
        // Arrange
        let (store, book) = makeStore()
        book.recordStop(.copy, in: .jungle, stars: 3)

        // Act
        let battle = try #require(store.battle(for: .stop(.groove)))

        // Assert
        #expect(battle.goal == .stop(.groove))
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
        #expect(store.showState == .passed(stars: 3))
    }

    @Test func test_showVisit_atTheStart_opensTheJunglesShow() throws {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let visit = try #require(store.showVisit())

        // Assert
        #expect(visit.world == .jungle && visit.show == WorldScript.jungle.show)
    }

    @Test func test_showVisit_inIceOnceItsOpen_opensIcesShow() throws {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (store, _) = makeStore()
        store.goToNextWorld()

        // Act
        let visit = try #require(store.showVisit())

        // Assert
        #expect(visit.world == .ice && visit.show == WorldScript.ice.show)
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

    /// The way to Ice shows Ice grey and still while it is closed, its calm lock (D16).
    @Test func test_layersOf_ice_whileItIsClosed_areAsleep() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let layers = store.layers(of: .ice)

        // Assert
        #expect(layers == .asleep)
    }

    /// Once Rex is beaten, the way to Ice shows Ice whole (D20).
    @Test func test_layersOf_ice_onceItIsOpen_areWhole() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (store, _) = makeStore()

        // Act
        let layers = store.layers(of: .ice)

        // Assert
        #expect(layers == .all)
    }

    @Test func test_goToNextWorld_whileItIsClosed_staysInTheJungle() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .jungle)
    }

    @Test func test_goToNextWorld_onceRexIsBeaten_showsIceWholeWithItsFirstStopNext() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (store, _) = makeStore()

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .ice && store.layers == .all && store.steps.map(\.isNext) == [true, false, false])
    }

    @Test func test_goToNextWorld_fromIceOnceThePenguinIsBeaten_showsCandyWhole() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3, .penguin: 2])
        let store = WorldMapStore(world: .ice, book: QuestBook(repository: repository))

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .candy && store.layers == .all)
    }

    @Test func test_goToNextWorld_fromCandyOnceTheGingerbreadManIsBeaten_showsCloudsWhole() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3, .penguin: 2, .gingerbread: 1])
        let store = WorldMapStore(world: .candy, book: QuestBook(repository: repository))

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .clouds && store.layers == .all)
    }

    @Test func test_goToNextWorld_inTheLastWorld_staysThere() {
        // Arrange
        let store = WorldMapStore(world: .clouds, book: QuestBook(repository: repository))

        // Act
        store.goToNextWorld()

        // Assert
        #expect(store.world == .clouds && store.nextWorld == nil)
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

    @Test func test_champion_inCandy_isTheGingerbreadManInBlue() {
        // Arrange
        let store = WorldMapStore(world: .candy, book: QuestBook(repository: repository))

        // Act / Assert
        #expect(store.championAvatar == .gingerbread && store.championSkin == .ocean)
    }

    @Test func test_champion_inClouds_isTheUnicornInPink() {
        // Arrange
        let store = WorldMapStore(world: .clouds, book: QuestBook(repository: repository))

        // Act / Assert
        #expect(store.championAvatar == .unicorn && store.championSkin == .berry)
    }

    @Test func test_champion_isRexInGreen() {
        // Arrange
        let (store, _) = makeStore()

        // Act / Assert
        #expect(store.championAvatar == .dino && store.championSkin == .leaf)
    }
}
