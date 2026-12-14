import AvatarKit
import Foundation
import Testing
@testable import BeatBauCore

struct RoutineFileCodecTests {
    private static let legacyFile = Data("""
    {"slots":["jump",null,null,null,null,null,null,"clap"],"repeatCount":2,"isMirrored":true,"hasCountIn":false,"characterColor":"ocean"}
    """.utf8)

    private static func routine() throws -> Routine {
        var routine = Routine(repeatCount: .twice)
        try routine.place(.jump, at: 0)
        try routine.place(.clap, at: 7)
        return routine
    }

    @Test func test_decode_whenEncodedRoutine_returnsSameRoutine() throws {
        // Arrange
        let routine = try Self.routine()

        // Act
        let contents = try RoutineFileCodec.decode(try RoutineFileCodec.encode(routine))

        // Assert
        #expect(contents == RoutineFileContents(routine: routine, version: RoutineFileCodec.currentVersion, legacySkin: nil))
    }

    /// Golden file: the exact v2 bytes. A change here is a format change (see §9 of the architecture
    /// doc). F20 added `placements`, an optional field, so the version stays 2.
    @Test func test_encode_whenRoutine_writesExactVersionTwoFormat() throws {
        // Arrange
        var routine = Routine(repeatCount: .twice)
        try routine.place(.clap, at: 0)
        let expected = #"{"routine":{"placements":[{"length":1,"move":"clap","start":0}],"repeatCount":2,"slots":["clap",null,null,null,null,null,null,null]},"schemaVersion":2}"#

        // Act
        let json = String(decoding: try RoutineFileCodec.encode(routine), as: UTF8.self)

        // Assert
        #expect(json == expected)
    }

    @Test func test_decode_whenVersionTwoFileFromBeforePlacements_readsEveryCard() throws {
        // Arrange
        let data = Data(#"{"routine":{"repeatCount":2,"slots":["jump",null,null,null,null,null,null,"clap"]},"schemaVersion":2}"#.utf8)

        // Act
        let contents = try RoutineFileCodec.decode(data)

        // Assert
        #expect(contents.routine == (try Self.routine()))
    }

    @Test func test_decode_whenVersionTwoFileFromBeforePlacements_needsNoMigration() throws {
        // Arrange
        let data = Data(#"{"routine":{"repeatCount":2,"slots":["jump",null,null,null,null,null,null,"clap"]},"schemaVersion":2}"#.utf8)

        // Act
        let contents = try RoutineFileCodec.decode(data)

        // Assert
        #expect(!contents.needsMigration)
    }

    @Test func test_decode_whenEncodedLongCard_keepsItLong() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.wave, length: .two, at: 4)

        // Act
        let contents = try RoutineFileCodec.decode(try RoutineFileCodec.encode(routine))

        // Assert
        #expect(contents.routine.placement(covering: 5) == Placement(move: .wave, start: 4, length: .two))
    }

    @Test func test_decode_whenLegacyFile_returnsRoutine() throws {
        // Arrange / Act
        let contents = try RoutineFileCodec.decode(Self.legacyFile)

        // Assert
        #expect(contents.routine == (try Self.routine()))
    }

    @Test func test_decode_whenLegacyFileHasColour_returnsItAsSkin() throws {
        // Arrange / Act
        let contents = try RoutineFileCodec.decode(Self.legacyFile)

        // Assert
        #expect(contents.legacySkin == .ocean)
    }

    @Test func test_decode_whenLegacyFile_needsMigration() throws {
        // Arrange / Act
        let contents = try RoutineFileCodec.decode(Self.legacyFile)

        // Assert
        #expect(contents.needsMigration)
    }

    @Test func test_decode_whenLegacyFileHasNoColour_returnsNoSkin() throws {
        // Arrange
        let data = Data(#"{"slots":[null,null,null,null,null,null,null,null],"repeatCount":1,"isMirrored":false,"hasCountIn":true}"#.utf8)

        // Act
        let contents = try RoutineFileCodec.decode(data)

        // Assert
        #expect(contents.legacySkin == nil)
    }

    @Test func test_decode_whenLegacyColourIsNotText_keepsRoutineWithoutSkin() throws {
        // Arrange
        let data = Data("""
        {"slots":["jump",null,null,null,null,null,null,"clap"],"repeatCount":2,"isMirrored":true,"hasCountIn":false,"characterColor":7}
        """.utf8)

        // Act
        let contents = try RoutineFileCodec.decode(data)

        // Assert
        #expect(contents == RoutineFileContents(routine: try Self.routine(), version: 0, legacySkin: nil))
    }

    @Test func test_decode_whenFileIsFromNewerVersion_throwsUnsupportedVersion() {
        // Arrange
        let data = Data(#"{"schemaVersion":3,"routine":{}}"#.utf8)

        // Act / Assert
        #expect(throws: FileFormatError.newerVersion(found: 3, newestSupported: 2)) {
            try RoutineFileCodec.decode(data)
        }
    }

    @Test func test_decode_whenFileIsNotJSON_throws() {
        // Arrange
        let data = Data("not json".utf8)

        // Act / Assert
        #expect(throws: DecodingError.self) {
            try RoutineFileCodec.decode(data)
        }
    }

    @Test func test_decode_whenVersionIsZero_throwsInvalidVersion() {
        // Arrange
        let data = Data(#"{"schemaVersion":0,"routine":{}}"#.utf8)

        // Act / Assert
        #expect(throws: FileFormatError.invalidVersion(found: 0)) {
            try RoutineFileCodec.decode(data)
        }
    }

    @Test func test_decode_whenVersionOneFile_readsRoutineAndNeedsMigration() throws {
        // Arrange
        let data = Data("""
        {"schemaVersion":1,"routine":{"slots":["jump",null,null,null,null,null,null,"clap"],"repeatCount":2,"isMirrored":true,"hasCountIn":false}}
        """.utf8)

        // Act
        let contents = try RoutineFileCodec.decode(data)

        // Assert
        #expect(contents == RoutineFileContents(routine: try Self.routine(), version: 1, legacySkin: nil))
    }
}
