import Foundation
import Testing
import WorldKit

struct WorldIDTests {
    @Test func test_encode_studio_isAPlainString() throws {
        // Arrange / Act
        let data = try JSONEncoder().encode(WorldID.studio)

        // Assert
        #expect(String(decoding: data, as: UTF8.self) == "\"studio\"")
    }

    @Test func test_decode_unknownWorld_keepsItsName() throws {
        // Arrange
        let data = Data("\"volcanoIsland\"".utf8)

        // Act
        let world = try JSONDecoder().decode(WorldID.self, from: data)

        // Assert
        #expect(world.rawValue == "volcanoIsland")
    }

    @Test func test_decode_notAString_throws() {
        // Arrange
        let data = Data("42".utf8)

        // Act / Assert
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(WorldID.self, from: data)
        }
    }

    @Test func test_studioMusic_playsEveryLayer() {
        // Arrange / Act
        let music = WorldMusic.studio

        // Assert
        #expect(music.world == .studio && music.layers == .all)
    }
}
