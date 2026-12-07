import AvatarKit
import Foundation
import Testing
@testable import BeatBau

extension Tag {
    /// Tests that touch real boundaries (disk). Skip with `-skip-test-tag integration`
    /// or `-skip-testing:BeatBauTests/JSONRoutineRepositoryTests` for the fast loop.
    @Tag static var integration: Self
}

/// Real repository against a real, throwaway directory.
@Suite(.tags(.integration))
struct JSONRoutineRepositoryTests {
    private let directory: URL
    private let repository: JSONRoutineRepository

    init() {
        directory = FileManager.default.temporaryDirectory.appending(path: "BeatBauTests-\(UUID().uuidString)")
        repository = JSONRoutineRepository(fileURL: directory.appending(path: "nested/routine.json"))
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

    @Test func test_load_whenRoutineWasSaved_returnsSameRoutine() throws {
        // Arrange
        defer { try? cleanUp() }
        var routine = Routine(repeatCount: .fourTimes, isMirrored: true, hasCountIn: false, characterColor: .berry)
        try routine.place(.sway, at: 5)
        try repository.save(routine)

        // Act
        let loaded = try repository.load()

        // Assert
        #expect(loaded == routine)
    }

    @Test func test_load_whenFileIsCorrupt_throws() throws {
        // Arrange
        defer { try? cleanUp() }
        try FileManager.default.createDirectory(
            at: repository.fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try Data("not json".utf8).write(to: repository.fileURL)

        // Act / Assert
        #expect(throws: DecodingError.self) {
            try repository.load()
        }
    }
}
