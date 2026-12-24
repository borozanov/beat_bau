import Foundation
import Testing
import WorldKit
@testable import BeatBauCore

/// Real quest progress repository against a real, throwaway directory (F18).
@MainActor
@Suite(.tags(.integration))
struct JSONQuestProgressRepositoryTests {
    private let directory: URL
    private let repository: JSONQuestProgressRepository

    init() {
        directory = FileManager.default.temporaryDirectory.appending(path: "BeatBauTests-\(UUID().uuidString)")
        repository = JSONQuestProgressRepository(
            fileURL: directory.appending(path: "nested/quest.json"),
            now: { Date(timeIntervalSince1970: 1_796_675_400) } // 2026-12-07 20:30:00 UTC
        )
    }

    private func cleanUp() throws {
        if FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.removeItem(at: directory)
        }
    }

    @Test func test_load_whenNothingWasSaved_returnsNil() throws {
        // Arrange
        defer { try? cleanUp() }

        // Act
        let loaded = try repository.load()

        // Assert
        #expect(loaded == nil)
    }

    @Test func test_load_whenWinWasSaved_returnsSameProgress() throws {
        // Arrange
        defer { try? cleanUp() }
        let progress = QuestProgress(beaten: [.dino: 3])
        try repository.save(progress)

        // Act
        let loaded = try repository.load()

        // Assert
        #expect(loaded == progress)
    }

    /// Each stone passed is on the disk the moment it is passed (I-045): a new launch reads it from
    /// the file and goes on at the next stone, long before the champion is beaten.
    @Test func test_worldMap_afterARelaunchWithBothStopsPassed_goesOnAtTheFinale() throws {
        // Arrange
        defer { try? cleanUp() }
        let firstLaunch = QuestBook(repository: repository)
        firstLaunch.recordStop(.copy, in: .jungle, stars: 3)
        firstLaunch.recordStop(.groove, in: .jungle, stars: 2)

        // Act
        let relaunched = QuestBook(repository: JSONQuestProgressRepository(fileURL: repository.fileURL))

        // Assert
        let steps = WorldMapStore(world: .jungle, book: relaunched).steps
        #expect(steps.map(\.state) == [.passed(stars: 3), .passed(stars: 2), .open])
    }

    /// The real loss of I-046: a good file that can't be read for a moment at launch. The next win used
    /// to write over it.
    @Test func test_recordStop_afterTheFileCouldNotBeReadAtLaunch_keepsTheEarlierWins() throws {
        // Arrange
        defer { try? cleanUp() }
        try repository.save(QuestProgress(beaten: [.dino: 3]))
        let path = repository.fileURL.path
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: path)
        let book = QuestBook(repository: repository)
        try #require(!book.hasBeaten(.dino), "The file could be read, so this proves nothing")
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: path)

        // Act
        book.recordStop(.copy, in: .ice, stars: 2)

        // Assert
        #expect(try repository.load() == QuestProgress(beaten: [.dino: 3], stops: [.ice: [.copy: 2]]))
    }

    @Test func test_load_whenFileIsDamaged_keepsOriginalBytesAside() throws {
        // Arrange
        defer { try? cleanUp() }
        let damaged = Data("{ half a quest".utf8)
        try FileStorage.write(damaged, to: repository.fileURL)

        // Act
        let error = #expect(throws: UnreadableFileKept.self) { try repository.load() }

        // Assert
        #expect(try error.map { try Data(contentsOf: $0.keptAs) } == damaged)
    }

    @Test func test_save_afterFileWasSetAside_leavesKeptFileUntouched() throws {
        // Arrange: a newer app version's file is kept, and the next win starts a new file.
        defer { try? cleanUp() }
        let newer = Data(#"{"schemaVersion":2,"beaten":{"dino":3}}"#.utf8)
        try FileStorage.write(newer, to: repository.fileURL)
        let keptAs = try #require(#expect(throws: UnreadableFileKept.self) { try repository.load() }).keptAs

        // Act
        try repository.save(QuestProgress(beaten: [.dino: 1]))

        // Assert
        #expect(try Data(contentsOf: keptAs) == newer)
    }
}
