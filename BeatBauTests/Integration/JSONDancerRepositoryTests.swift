import AvatarKit
import Foundation
import Testing
@testable import BeatBauCore

/// Real dancer repository against a real, throwaway directory.
@Suite(.tags(.integration))
struct JSONDancerRepositoryTests {
    private let directory: URL
    private let repository: JSONDancerRepository

    init() {
        directory = FileManager.default.temporaryDirectory.appending(path: "BeatBauTests-\(UUID().uuidString)")
        repository = JSONDancerRepository(fileURL: directory.appending(path: "nested/dancer.json"))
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

    @Test func test_load_whenDancerWasSaved_returnsSameDancer() throws {
        // Arrange
        defer { try? cleanUp() }
        let dancer = DancerSelection(avatar: .bau, skin: .ocean)
        try repository.save(dancer)

        // Act
        let loaded = try repository.load()

        // Assert
        #expect(loaded == dancer)
    }

    @Test func test_load_whenFileIsDamaged_keepsOriginalBytesAside() throws {
        // Arrange
        defer { try? cleanUp() }
        let damaged = Data("{ half a dancer".utf8)
        try FileStorage.write(damaged, to: repository.fileURL)

        // Act
        let error = #expect(throws: UnreadableFileKept.self) { try repository.load() }

        // Assert
        #expect(try error.map { try Data(contentsOf: $0.keptAs) } == damaged)
    }
}

