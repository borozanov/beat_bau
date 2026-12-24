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

    @Test func test_islands_atFirstLaunch_areTheStudioTheJungleOpenTheOtherWorldsClosedAndTheFog() {
        // Arrange
        let (store, _) = makeStore()

        // Act
        let islands = store.islands.map { [$0.id: $0.state] }

        // Assert
        #expect(islands == [
            [.studio: .open], [.world(.jungle): .open], [.world(.ice): .closed], [.world(.candy): .closed],
            [.world(.clouds): .closed], [.fog: .closed],
        ])
    }

    @Test func test_islands_whenTheBookRecordsRexsDefeat_followAtOnce() {
        // Arrange
        let (store, book) = makeStore()

        // Act
        book.recordWin(.dino, stars: 3)

        // Assert
        #expect(store.islands.map(\.state) == [.open, .beaten(stars: 3), .open, .closed, .closed, .closed])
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

    // MARK: - The path growing after a new win

    @Test func test_arrival_atFirstLaunchWithRexBeatenInASavedGame_isNothing() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 1])
        let (store, _) = makeStore()

        // Act
        store.show()

        // Assert
        #expect(store.arrival == nil)
    }

    @Test func test_arrival_afterANewWin_isTheWorldItOpened() {
        // Arrange
        let (store, book) = makeStore()
        store.show()

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(store.arrival == .ice)
    }

    @Test func test_islands_afterANewWin_holdIceBackUntilTheOverworldShows() {
        // Arrange
        let (store, book) = makeStore()
        store.show()

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(store.islands.map(\.state) == [.open, .beaten(stars: 2), .closed, .closed, .closed, .closed])
    }

    @Test func test_currentWorld_afterANewWin_staysTheJungleUntilTheOverworldShows() {
        // Arrange
        let (store, book) = makeStore()
        store.show()

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(store.currentWorld == .jungle)
    }

    @Test func test_destination_ofIceHeldBack_isNothing() {
        // Arrange
        let (store, book) = makeStore()
        store.show()
        book.recordWin(.dino, stars: 2)

        // Act
        let destination = store.destination(of: .world(.ice))

        // Assert
        #expect(destination == nil)
    }

    @Test func test_show_afterANewWin_growsThePathToIce() {
        // Arrange
        let (store, book) = makeStore()
        store.show()
        book.recordWin(.dino, stars: 2)

        // Act
        store.show()

        // Assert
        #expect(store.islands[2].state == .open && store.currentWorld == .ice)
    }

    @Test func test_arrival_afterTheOverworldShowedTheWin_isNothing() {
        // Arrange
        let (store, book) = makeStore()
        store.show()
        book.recordWin(.dino, stars: 2)

        // Act
        store.show()

        // Assert
        #expect(store.arrival == nil)
    }

    /// Wins that couldn't be read at launch come back after the overworld first showed (I-046). They
    /// aren't new, so once it shows again no world is held back.
    @Test func test_arrival_afterEarlierWinsCameBackAndTheOverworldShowed_isNothing() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        repository.loadError = StubError()
        let (store, book) = makeStore()
        store.show()
        repository.loadError = nil
        book.restoreIfNeeded()

        // Act
        store.show()

        // Assert
        #expect(store.arrival == nil && store.currentWorld == .ice)
    }

    @Test func test_arrival_afterARematch_isNothing() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 1])
        let (store, book) = makeStore()
        store.show()

        // Act
        book.recordWin(.dino, stars: 3)

        // Assert
        #expect(store.arrival == nil)
    }
}
