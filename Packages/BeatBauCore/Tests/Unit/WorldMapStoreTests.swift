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

    @Test func test_champion_isRexInGreen() {
        // Arrange
        let (store, _) = makeStore()

        // Act / Assert
        #expect(store.championAvatar == .dino && store.championSkin == .leaf)
    }
}
