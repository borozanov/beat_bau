import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// The overworld's store (F23) over a real quest book with a test repository.
@MainActor
struct OverworldStoreTests {
    private let repository = QuestProgressRepositoryDouble()

    private func makeStore() -> (OverworldStore, QuestBook) {
        let book = QuestBook(repository: repository)
        return (OverworldStore(book: book), book)
    }

    @Test func test_islands_atFirstLaunch_areTheStudioTheJungleOpenIceClosedAndTheFog() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let islands = store.islands.map { [$0.id: $0.state] }

        // Assert
        #expect(islands == [[.studio: .open], [.world(.jungle): .open], [.world(.ice): .closed], [.fog: .closed]])
    }

    @Test func test_islands_whenTheBookRecordsRexsDefeat_followAtOnce() {
        // Arrange
        let (store, book) = makeStore()

        // Act
        book.recordWin(.dino, stars: 3)

        // Assert
        #expect(store.islands.map(\.state) == [.open, .beaten(stars: 3), .open, .closed])
    }

    @Test func test_currentWorld_atFirstLaunch_isTheJungle() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let world = store.currentWorld

        // Assert
        #expect(world == .jungle)
    }

    @Test func test_currentWorld_withRexBeatenInASavedGame_isIce() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 1])
        let (store, _) = makeStore()

        // Act
        let world = store.currentWorld

        // Assert
        #expect(world == .ice)
    }

    @Test func test_destination_ofTheJungle_isTheJunglesMap() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let destination = store.destination(of: .world(.jungle))

        // Assert
        #expect(destination == .world(.jungle))
    }

    @Test func test_destination_ofIceBeforeRexIsBeaten_isNothing() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let destination = store.destination(of: .world(.ice))

        // Assert
        #expect(destination == nil)
    }
}
