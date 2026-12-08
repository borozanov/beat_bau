import Foundation
import Testing
@testable import BeatBauCore

struct StorageDirectoryTests {
    private let base = URL(filePath: "/base", directoryHint: .isDirectory)

    @Test func test_resolve_withoutArgument_returnsBase() {
        // Arrange
        let arguments = ["/path/to/BeatBau"]

        // Act
        let directory = StorageDirectory.resolve(base: base, arguments: arguments)

        // Assert
        #expect(directory.path == "/base")
    }

    @Test func test_resolve_withValidName_returnsFolderInsideBase() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "smoke-1A_b"]

        // Act
        let directory = StorageDirectory.resolve(base: base, arguments: arguments)

        // Assert
        #expect(directory.path == "/base/UITests/smoke-1A_b")
    }

    @Test func test_resolve_whenNameIsMissing_returnsBase() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder"]

        // Act
        let directory = StorageDirectory.resolve(base: base, arguments: arguments)

        // Assert
        #expect(directory.path == "/base")
    }

    @Test(arguments: ["", "..", "../real", "a/b", "spaced name", "ü", String(repeating: "a", count: 65)])
    func test_resolve_whenNameIsInvalid_returnsBase(name: String) {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", name]

        // Act
        let directory = StorageDirectory.resolve(base: base, arguments: arguments)

        // Assert
        #expect(directory.path == "/base")
    }
}
