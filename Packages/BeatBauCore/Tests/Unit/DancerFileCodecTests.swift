import AvatarKit
import Foundation
import Testing
@testable import BeatBauCore

struct DancerFileCodecTests {
    @Test func test_decode_whenEncodedDancer_returnsSameDancer() throws {
        // Arrange
        let dancer = DancerSelection(avatar: .bau, skin: .ocean)

        // Act
        let decoded = try DancerFileCodec.decode(try DancerFileCodec.encode(dancer))

        // Assert
        #expect(decoded == dancer)
    }

    @Test func test_encode_whenDancer_writesVersionOneFormat() throws {
        // Arrange
        let dancer = DancerSelection(avatar: .bau, skin: .berry)

        // Act
        let json = try JSONSerialization.jsonObject(with: try DancerFileCodec.encode(dancer)) as? [String: AnyHashable]

        // Assert
        #expect(json == ["schemaVersion": 1, "avatar": "bau", "skin": "berry"])
    }

    @Test func test_encode_whenChildAvatar_writesItsStableID() throws {
        // Arrange
        let dancer = DancerSelection(avatar: .girl, skin: .ocean)

        // Act
        let json = try JSONSerialization.jsonObject(with: try DancerFileCodec.encode(dancer)) as? [String: AnyHashable]

        // Assert
        #expect(json == ["schemaVersion": 1, "avatar": "girl", "skin": "ocean"])
    }

    @Test func test_decode_whenFileIsFromNewerVersion_throwsUnsupportedVersion() {
        // Arrange
        let data = Data(#"{"schemaVersion":2,"avatar":"bau","skin":"berry"}"#.utf8)

        // Act / Assert
        #expect(throws: FileFormatError.newerVersion(found: 2, newestSupported: 1)) {
            try DancerFileCodec.decode(data)
        }
    }

    @Test func test_decode_whenFileIsNotJSON_throws() {
        // Arrange
        let data = Data("not json".utf8)

        // Act / Assert
        #expect(throws: DecodingError.self) {
            try DancerFileCodec.decode(data)
        }
    }

    @Test func test_decode_whenFileHasNoVersion_throwsInvalidVersion() {
        // Arrange
        let data = Data(#"{"avatar":"bau","skin":"berry"}"#.utf8)

        // Act / Assert
        #expect(throws: FileFormatError.invalidVersion(found: nil)) {
            try DancerFileCodec.decode(data)
        }
    }
}
