import AvatarKit
import Foundation

/// Stores the child's dancer.
protocol DancerRepository {
    /// The saved dancer, or `nil` if none has been saved yet.
    func load() throws -> DancerSelection?
    func save(_ dancer: DancerSelection) throws
}

/// Converts the dancer to and from `dancer.json`. Pure: no disk access.
///
/// Format v1: `{ "schemaVersion": 1, "avatar": "bau", "skin": "ocean" }`
enum DancerFileCodec {
    static let currentVersion = 1

    private struct FileV1: Codable {
        let schemaVersion: Int
        let avatar: AvatarID
        let skin: SkinID
    }

    static func encode(_ dancer: DancerSelection) throws -> Data {
        try encoder.encode(FileV1(schemaVersion: currentVersion, avatar: dancer.avatar, skin: dancer.skin))
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    static func decode(_ data: Data) throws -> DancerSelection {
        let version = try SchemaVersionProbe.version(of: data)
        guard version == currentVersion else {
            throw FileFormatError.unsupportedVersion(found: version ?? 0, newestSupported: currentVersion)
        }
        let file = try JSONDecoder().decode(FileV1.self, from: data)
        return DancerSelection(avatar: file.avatar, skin: file.skin)
    }
}

/// Keeps the dancer as a JSON file on the device. Nothing leaves the device.
struct JSONDancerRepository: DancerRepository {
    static let defaultFileURL = URL.applicationSupportDirectory.appending(path: "dancer.json")

    let fileURL: URL

    func load() throws -> DancerSelection? {
        try FileStorage.read(fileURL).map(DancerFileCodec.decode)
    }

    func save(_ dancer: DancerSelection) throws {
        try FileStorage.write(try DancerFileCodec.encode(dancer), to: fileURL)
    }
}
