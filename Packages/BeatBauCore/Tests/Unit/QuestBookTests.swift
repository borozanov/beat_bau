import Testing
import WorldKit
@testable import BeatBauCore

@MainActor
struct QuestBookTests {
    private let repository = QuestProgressRepositoryDouble()

    private func makeBook() -> QuestBook {
        QuestBook(repository: repository)
    }

    // MARK: - Starting

    @Test func test_init_whenProgressWasSaved_restoresIt() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 2])

        // Act
        let book = makeBook()

        // Assert
        #expect(book.stars(for: .dino) == 2)
    }

    @Test func test_init_whenNothingWasSaved_startsWithNoWins() {
        // Act
        let book = makeBook()

        // Assert
        #expect(book.progress == QuestProgress())
    }

    @Test func test_init_whenLoadingFails_startsWithNoWins() {
        // Arrange: the repository has already set the unreadable file aside.
        repository.stored = QuestProgress(beaten: [.dino: 2])
        repository.loadError = StubError()

        // Act
        let book = makeBook()

        // Assert
        #expect(!book.hasBeaten(.dino))
    }

    // MARK: - Winning

    @Test func test_recordWin_whenFirstWin_marksRivalBeaten() {
        // Arrange
        let book = makeBook()

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(book.hasBeaten(.dino))
    }

    @Test func test_recordWin_whenFirstWin_savesItAtOnce() {
        // Arrange
        let book = makeBook()

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(repository.saved == [QuestProgress(beaten: [.dino: 2])])
    }

    @Test func test_recordWin_whenRematchEarnsMoreStars_savesTheBest() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 1])
        let book = makeBook()

        // Act
        book.recordWin(.dino, stars: 3)

        // Assert
        #expect(repository.saved == [QuestProgress(beaten: [.dino: 3])])
    }

    @Test func test_recordWin_whenRematchEarnsFewerStars_doesNotSave() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let book = makeBook()

        // Act
        book.recordWin(.dino, stars: 1)

        // Assert
        #expect(repository.saved.isEmpty && book.stars(for: .dino) == 3)
    }

    @Test func test_recordWin_whenSavingFails_stillCountsTheWin() {
        // Arrange: the win counts for this session; the error is logged.
        repository.saveError = StubError()
        let book = makeBook()

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(book.hasBeaten(.dino))
    }

    // MARK: - Stops (F21)

    @Test func test_recordStop_whenFirstPassed_savesItOnce() {
        // Arrange
        let book = makeBook()

        // Act
        book.recordStop(.copy, in: .jungle, stars: 2)

        // Assert
        #expect(repository.saved == [QuestProgress(stops: [.jungle: [.copy: 2]])])
    }

    @Test func test_recordStop_whenPlayedAgainWithFewerStars_savesNothing() {
        // Arrange
        repository.stored = QuestProgress(stops: [.jungle: [.copy: 3]])
        let book = makeBook()

        // Act
        book.recordStop(.copy, in: .jungle, stars: 1)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_recordStop_whenSavingFails_stillCountsIt() {
        // Arrange
        repository.saveError = StubError()
        let book = makeBook()

        // Act
        book.recordStop(.groove, in: .jungle, stars: 3)

        // Assert
        #expect(book.stars(forStop: .groove, in: .jungle) == 3)
    }
}
