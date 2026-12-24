import Foundation
import Testing
import WorldKit
@testable import BeatBauCore

/// The quest book when the saved progress can't be read at launch (I-046): a good file is never
/// overwritten, and nothing won meanwhile is lost once it can be read.
@MainActor
struct QuestBookRestoreTests {
    private let repository = QuestProgressRepositoryDouble()

    /// A book made while the file, with Rex beaten, couldn't be read.
    private func makeBookThatCouldNotRead() -> QuestBook {
        repository.stored = QuestProgress(beaten: [.dino: 3])
        repository.loadError = StubError()
        return QuestBook(repository: repository)
    }

    @Test func test_recordStop_whileTheFileCannotBeRead_doesNotOverwriteIt() {
        // Arrange
        let book = makeBookThatCouldNotRead()

        // Act
        book.recordStop(.copy, in: .ice, stars: 2)

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_recordStop_whileTheFileCannotBeRead_stillCountsIt() {
        // Arrange
        let book = makeBookThatCouldNotRead()

        // Act
        book.recordStop(.copy, in: .ice, stars: 2)

        // Assert
        #expect(book.stars(forStop: .copy, in: .ice) == 2)
    }

    @Test func test_recordStop_onceTheFileCanBeRead_savesItWithTheEarlierWins() {
        // Arrange
        let book = makeBookThatCouldNotRead()
        repository.loadError = nil

        // Act
        book.recordStop(.copy, in: .ice, stars: 2)

        // Assert
        #expect(repository.saved.last == QuestProgress(beaten: [.dino: 3], stops: [.ice: [.copy: 2]]))
    }

    @Test func test_restoreIfNeeded_onceTheFileCanBeRead_bringsTheEarlierWinsBack() {
        // Arrange
        let book = makeBookThatCouldNotRead()
        repository.loadError = nil

        // Act
        let isRestored = book.restoreIfNeeded()

        // Assert
        #expect(isRestored && book.stars(for: .dino) == 3)
    }

    /// The win made meanwhile is saved with the earlier ones, and a rematch never lowers the best.
    @Test func test_restoreIfNeeded_afterWinsMadeMeanwhile_savesTheBestOfBoth() {
        // Arrange
        let book = makeBookThatCouldNotRead()
        book.recordWin(.dino, stars: 1)
        book.recordStop(.copy, in: .ice, stars: 2)
        repository.loadError = nil

        // Act
        book.restoreIfNeeded()

        // Assert
        #expect(repository.saved == [QuestProgress(beaten: [.dino: 3], stops: [.ice: [.copy: 2]])])
    }

    @Test func test_restoreIfNeeded_withNothingWonMeanwhile_savesNothing() {
        // Arrange
        let book = makeBookThatCouldNotRead()
        repository.loadError = nil

        // Act
        book.restoreIfNeeded()

        // Assert
        #expect(repository.saved.isEmpty)
    }

    @Test func test_restoreIfNeeded_whileTheFileStillCannotBeRead_keepsTheWinsMadeMeanwhile() {
        // Arrange
        let book = makeBookThatCouldNotRead()
        book.recordStop(.copy, in: .jungle, stars: 2)

        // Act
        let isRestored = book.restoreIfNeeded()

        // Assert
        #expect(!isRestored && book.stars(forStop: .copy, in: .jungle) == 2)
    }

    /// The app asks each time it becomes active: a book already read is left alone.
    @Test func test_restoreIfNeeded_whenAlreadyRead_changesNothing() {
        // Arrange
        let book = QuestBook(repository: repository)
        book.recordWin(.dino, stars: 2)

        // Act
        let isRestored = book.restoreIfNeeded()

        // Assert
        #expect(!isRestored && book.stars(for: .dino) == 2)
    }

    /// A damaged file, or one from a newer version, is already set aside: the next win starts a new one.
    @Test func test_recordWin_whenTheFileWasSetAside_savesAtOnce() {
        // Arrange
        repository.loadError = UnreadableFileKept(keptAs: URL(filePath: "/kept.json"), reason: .damaged)
        let book = QuestBook(repository: repository)

        // Act
        book.recordWin(.dino, stars: 2)

        // Assert
        #expect(repository.saved == [QuestProgress(beaten: [.dino: 2])])
    }
}
