import Foundation
import Testing
import WorldKit
@testable import BeatBauCore

struct QuestFileCodecTests {
    private static func data(_ json: String) -> Data {
        Data(json.utf8)
    }

    @Test func test_encode_whenDinoBeatenWithThreeStars_writesVersionOne() throws {
        // Arrange
        let progress = QuestProgress(beaten: [.dino: 3])

        // Act
        let data = try QuestFileCodec.encode(progress)

        // Assert
        #expect(String(decoding: data, as: UTF8.self) == #"{"beaten":{"dino":3},"schemaVersion":1}"#)
    }

    @Test func test_decode_whenEncoded_readsTheSameProgress() throws {
        // Arrange
        let progress = QuestProgress(beaten: [.dino: 2])

        // Act
        let decoded = try QuestFileCodec.decode(try QuestFileCodec.encode(progress))

        // Assert
        #expect(decoded == progress)
    }

    @Test func test_decode_whenNothingBeaten_isEmpty() throws {
        // Act
        let progress = try QuestFileCodec.decode(Self.data(#"{"schemaVersion":1,"beaten":{}}"#))

        // Assert
        #expect(progress == QuestProgress())
    }

    @Test func test_decode_whenRivalIsUnknown_keepsIt() throws {
        // Arrange: a rival from a newer app version.
        let data = Self.data(#"{"schemaVersion":1,"beaten":{"dino":3,"yeti":2}}"#)

        // Act
        let progress = try QuestFileCodec.decode(data)

        // Assert
        #expect(progress.stars(for: RivalID(rawValue: "yeti")) == 2)
    }

    @Test func test_encode_whenRivalIsUnknown_writesItBack() throws {
        // Arrange
        let data = Self.data(#"{"schemaVersion":1,"beaten":{"yeti":2}}"#)

        // Act
        let written = try QuestFileCodec.encode(try QuestFileCodec.decode(data))

        // Assert
        #expect(String(decoding: written, as: UTF8.self).contains(#""yeti":2"#))
    }

    @Test func test_decode_whenStarsAreOutOfRange_clampsThem() throws {
        // Arrange
        let data = Self.data(#"{"schemaVersion":1,"beaten":{"dino":7}}"#)

        // Act
        let progress = try QuestFileCodec.decode(data)

        // Assert
        #expect(progress.stars(for: .dino) == 3)
    }

    @Test func test_decode_whenNewerVersion_throwsNewerVersion() {
        // Arrange
        let data = Self.data(#"{"schemaVersion":2,"beaten":{"dino":3}}"#)

        // Act & Assert
        #expect(throws: FileFormatError.newerVersion(found: 2, newestSupported: 1)) {
            try QuestFileCodec.decode(data)
        }
    }

    @Test func test_decode_whenVersionIsMissing_throwsInvalidVersion() {
        // Arrange
        let data = Self.data(#"{"beaten":{"dino":3}}"#)

        // Act & Assert
        #expect(throws: FileFormatError.invalidVersion(found: nil)) { try QuestFileCodec.decode(data) }
    }

    @Test func test_decode_whenVersionIsZero_throwsInvalidVersion() {
        // Arrange
        let data = Self.data(#"{"schemaVersion":0,"beaten":{}}"#)

        // Act & Assert
        #expect(throws: FileFormatError.invalidVersion(found: 0)) { try QuestFileCodec.decode(data) }
    }

    @Test func test_decode_whenDamaged_throws() {
        // Arrange
        let data = Self.data(#"{"schemaVersion":1,"beaten":"#)

        // Act & Assert
        #expect(throws: (any Error).self) { try QuestFileCodec.decode(data) }
    }

    // MARK: - Stops (F21)

    @Test func test_encode_whenNoStopIsPassed_writesNoWorlds() throws {
        // Arrange
        let progress = QuestProgress(beaten: [.dino: 3])

        // Act
        let json = String(decoding: try QuestFileCodec.encode(progress), as: UTF8.self)

        // Assert
        #expect(!json.contains("worlds"))
    }

    @Test func test_encode_whenAStopIsPassed_writesItUnderItsWorld() throws {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 2]])

        // Act
        let data = try QuestFileCodec.encode(progress)

        // Assert
        #expect(String(decoding: data, as: UTF8.self) == #"{"beaten":{},"schemaVersion":1,"worlds":{"jungle":{"stops":{"copy":2}}}}"#)
    }

    @Test func test_decode_whenStopsWereEncoded_readsTheSameProgress() throws {
        // Arrange
        let progress = QuestProgress(beaten: [.dino: 1], stops: [.jungle: [.copy: 3, .groove: 2]])

        // Act
        let decoded = try QuestFileCodec.decode(try QuestFileCodec.encode(progress))

        // Assert
        #expect(decoded == progress)
    }

    /// The Show (F24) is saved as the stop `"show"`: a name, never to be renamed.
    @Test func test_encode_whenTheShowWasDanced_writesItAsTheStopShow() throws {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.show: 3]])

        // Act
        let data = try QuestFileCodec.encode(progress)

        // Assert
        #expect(String(decoding: data, as: UTF8.self) == #"{"beaten":{},"schemaVersion":1,"worlds":{"jungle":{"stops":{"show":3}}}}"#)
    }

    @Test func test_decode_whenWorldAndStopAreUnknown_keepsThem() throws {
        // Arrange: from a newer app version.
        let json = #"{"schemaVersion":1,"beaten":{},"worlds":{"ice":{"stops":{"fixIt":2}}}}"#

        // Act
        let progress = try QuestFileCodec.decode(Self.data(json))

        // Assert
        #expect(progress.stars(forStop: StopID(rawValue: "fixIt"), in: WorldID(rawValue: "ice")) == 2)
    }
}
