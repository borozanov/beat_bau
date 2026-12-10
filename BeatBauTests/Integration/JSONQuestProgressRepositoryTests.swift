import Foundation
import Testing
@testable import BeatBauCore

/// Real quest progress repository against a real, throwaway directory (F18).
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
