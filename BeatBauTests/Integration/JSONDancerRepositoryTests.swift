import AvatarKit
import Foundation
import Testing
@testable import BeatBau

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
}
