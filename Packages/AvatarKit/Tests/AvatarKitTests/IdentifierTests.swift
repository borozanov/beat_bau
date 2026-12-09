import Foundation
import Testing
@testable import AvatarKit

struct IdentifierTests {
    @Test func test_encode_whenAvatarID_writesPlainString() throws {
        // Arrange
        let id = AvatarID.bau

        // Act
        let json = String(decoding: try JSONEncoder().encode(id), as: UTF8.self)

        // Assert
        #expect(json == "\"bau\"")
    }

    @Test func test_rawValue_whenShippedAvatar_neverChanges() {
        // Arrange
        let avatars: [AvatarID] = [.bau, .boy, .girl, .dog, .cat, .robot]

        // Act
        let saved = avatars.map(\.rawValue)

        // Assert
        #expect(saved == ["bau", "boy", "girl", "dog", "cat", "robot"])
    }

    @Test func test_decode_whenSkinIDIsPlainString_readsIt() throws {
        // Arrange
        let json = Data("\"ocean\"".utf8)

        // Act
        let id = try JSONDecoder().decode(SkinID.self, from: json)

        // Assert
        #expect(id == SkinID(rawValue: "ocean"))
    }

    @Test func test_decode_whenAvatarIDIsNotAString_throws() {
        // Arrange
        let json = Data("42".utf8)

        // Act / Assert
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(AvatarID.self, from: json)
        }
    }
}
