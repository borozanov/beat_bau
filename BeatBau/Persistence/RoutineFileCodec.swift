import AvatarKit
import Foundation

/// What a routine file contained.
struct RoutineFileContents: Equatable {
    let routine: Routine
    /// The format the file was written in. 0 is the unversioned proof-of-concept format.
    let version: Int
    /// The character colour saved by the v0 format, as a skin of the starter avatar.
    /// It belongs to the dancer now; `nil` for v1 files.
    let legacySkin: SkinID?

    var needsMigration: Bool { version < RoutineFileCodec.currentVersion }
}

/// Converts the routine to and from `routine.json`. Pure: no disk access.
///
/// - v0 (proof of concept, unversioned): the bare routine, including `characterColor`.
/// - v1: `{ "schemaVersion": 1, "routine": { "slots", "repeatCount", "isMirrored", "hasCountIn" } }`
enum RoutineFileCodec {
    static let currentVersion = 1
    private static let legacyVersion = 0

    private struct FileV1: Codable {
        let schemaVersion: Int
        let routine: Routine
    }

    private struct LegacyColor: Decodable {
        let characterColor: String?

        private enum CodingKeys: CodingKey {
            case characterColor
        }

        /// Lenient on purpose: the colour is cosmetic, so a value that isn't text is ignored
        /// rather than making the routine (and its cards) unreadable.
        init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            characterColor = try? container.decodeIfPresent(String.self, forKey: .characterColor)
        }
    }

    /// Always writes the current format.
    static func encode(_ routine: Routine) throws -> Data {
        try encoder.encode(FileV1(schemaVersion: currentVersion, routine: routine))
    }

    /// Reads any format this app version knows; throws for a newer or damaged file.
    static func decode(_ data: Data) throws -> RoutineFileContents {
        switch try SchemaVersionProbe.version(of: data) {
        case nil:
            let routine = try JSONDecoder().decode(Routine.self, from: data)
            let color = try JSONDecoder().decode(LegacyColor.self, from: data).characterColor
            return RoutineFileContents(routine: routine, version: legacyVersion, legacySkin: color.map(SkinID.init))
        case currentVersion:
            let file = try JSONDecoder().decode(FileV1.self, from: data)
            return RoutineFileContents(routine: file.routine, version: currentVersion, legacySkin: nil)
        case let version?:
            try FileFormatError.check(version, newestSupported: currentVersion)
            throw FileFormatError.invalidVersion(found: version)
        }
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()
}
