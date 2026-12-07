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
    private static let fixedNow = Date(timeIntervalSince1970: 1_796_675_400) // 2026-12-07 20:30:00 UTC
    private static let damaged = Data("not json".utf8)

    private let directory: URL
    private let repository: JSONRoutineRepository

    init() {
        directory = FileManager.default.temporaryDirectory.appending(path: "BeatBauTests-\(UUID().uuidString)")
        repository = JSONRoutineRepository(
            fileURL: directory.appending(path: "nested/routine.json"),
            now: { Self.fixedNow }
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

    @Test func test_load_whenRoutineWasSaved_returnsSameRoutine() throws {
        // Arrange
        defer { try? cleanUp() }
        var routine = Routine(repeatCount: .fourTimes, isMirrored: true, hasCountIn: false)
        try routine.place(.sway, at: 5)
        try repository.save(routine)

        // Act
        let loaded = try repository.load()

        // Assert
        #expect(loaded == routine)
    }

    private func writeDamagedFile() throws {
        try FileStorage.write(Self.damaged, to: repository.fileURL)
    }

    @Test func test_load_whenFileIsDamaged_throwsWhereItWasKept() throws {
        // Arrange
        defer { try? cleanUp() }
        try writeDamagedFile()
        let expected = UnreadableFileKept(
            keptAs: repository.fileURL.deletingLastPathComponent().appending(path: "routine.unreadable-20261207T203000Z.json"),
            reason: .damaged
        )

        // Act / Assert
        #expect(throws: expected) {
            try repository.load()
        }
    }

    @Test func test_load_whenFileIsDamaged_keepsOriginalBytes() throws {
        // Arrange
        defer { try? cleanUp() }
        try writeDamagedFile()

        // Act
        let error = #expect(throws: UnreadableFileKept.self) { try repository.load() }

        // Assert
        #expect(try error.map { try Data(contentsOf: $0.keptAs) } == Self.damaged)
    }

    @Test func test_save_afterDamagedFileWasKept_leavesKeptFileUntouched() throws {
        // Arrange
        defer { try? cleanUp() }
        try writeDamagedFile()
        let error = #expect(throws: UnreadableFileKept.self) { try repository.load() }

        // Act
        try repository.save(Routine())

        // Assert
        #expect(try error.map { try Data(contentsOf: $0.keptAs) } == Self.damaged)
    }
}
