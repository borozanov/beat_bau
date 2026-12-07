import Foundation

/// Why a saved file can't be read by this app version.
enum FileFormatError: Error, Equatable {
    /// The file was written by a newer app version.
    case newerVersion(found: Int, newestSupported: Int)
    /// A version no app version writes: missing where one is required, zero or negative.
    case invalidVersion(found: Int?)

    /// Checks a file's version against the newest one this app version reads.
    /// Versions below `newestSupported` must be handled by the codec before calling this.
    static func check(_ version: Int?, newestSupported: Int) throws {
        guard let version, version > 0 else { throw invalidVersion(found: version) }
        guard version <= newestSupported else {
            throw newerVersion(found: version, newestSupported: newestSupported)
        }
    }
}

/// Reads only the `schemaVersion` of a saved file, so a codec can pick the right format.
/// Files written before versioning have none.
struct SchemaVersionProbe: Decodable {
    let schemaVersion: Int?

    static func version(of data: Data) throws -> Int? {
        try JSONDecoder().decode(Self.self, from: data).schemaVersion
    }
}

/// Small file helpers shared by the JSON repositories. Every write is atomic.
enum FileStorage {
    /// The file's contents, or `nil` if there is no file.
    static func read(_ url: URL) throws -> Data? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        return try Data(contentsOf: url)
    }

    static func write(_ data: Data, to url: URL) throws {
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: url, options: .atomic)
    }
}
