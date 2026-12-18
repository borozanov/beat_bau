import AvatarKit
import Foundation
import WorldKit

/// Stores the child's dancer.
public protocol DancerRepository {
    /// The saved dancer, or `nil` if none has been saved yet.
    func load() throws -> DancerSelection?
    func save(_ dancer: DancerSelection) throws
}

/// Converts the dancer to and from `dancer.json`. Pure: no disk access.
///
/// Format v1: `{ "schemaVersion": 1, "avatar": "bau", "skin": "ocean", "place": "jungle" }`.
/// `place` (F22) is optional: a file without it, from before F22, dances in the studio, and a
/// build from before F22 reads a file with it and ignores the place (docs/ARCHITECTURE.md §9).
enum DancerFileCodec {
    static let currentVersion = 1

    private struct FileV1: Codable {
        let schemaVersion: Int
        let avatar: AvatarID
        let skin: SkinID
        let place: WorldID?
    }

    static func encode(_ dancer: DancerSelection) throws -> Data {
        try encoder.encode(FileV1(
            schemaVersion: currentVersion,
            avatar: dancer.avatar,
            skin: dancer.skin,
            place: dancer.place
        ))
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    static func decode(_ data: Data) throws -> DancerSelection {
        try FileFormatError.check(try SchemaVersionProbe.version(of: data), newestSupported: currentVersion)
        let file = try JSONDecoder().decode(FileV1.self, from: data)
        return DancerSelection(avatar: file.avatar, skin: file.skin, place: file.place ?? .studio)
    }
}

/// Keeps the dancer as a JSON file on the device. Nothing leaves the device.
public struct JSONDancerRepository: DancerRepository {
    public static let fileName = "dancer.json"
    public static let defaultFileURL = URL.applicationSupportDirectory.appending(path: fileName)

    public let fileURL: URL
    public let now: @Sendable () -> Date

    public init(fileURL: URL, now: @escaping @Sendable () -> Date = { Date() }) {
        self.fileURL = fileURL
        self.now = now
    }

    /// - Throws: `UnreadableFileKept` after setting an unreadable file aside, so the next
    ///   save starts a new file instead of overwriting it.
    public func load() throws -> DancerSelection? {
        guard let data = try FileStorage.read(fileURL) else { return nil }
        do {
            return try DancerFileCodec.decode(data)
        } catch {
            let keptAs = try FileStorage.setAside(fileURL, at: now())
            throw UnreadableFileKept(keptAs: keptAs, reason: SetAsideReason(error))
        }
    }

    public func save(_ dancer: DancerSelection) throws {
        try FileStorage.write(try DancerFileCodec.encode(dancer), to: fileURL)
    }
}
