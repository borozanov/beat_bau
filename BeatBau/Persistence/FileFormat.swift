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

    /// Renames a file this app version can't read, so it is kept and never overwritten.
    /// - Returns: where the file is now.
    @discardableResult
    static func setAside(_ url: URL, at date: Date) throws -> URL {
        let destination = asideURL(for: url, at: date) { FileManager.default.fileExists(atPath: $0.path) }
        try FileManager.default.moveItem(at: url, to: destination)
        return destination
    }

    /// Where an unreadable file is kept: `routine.unreadable-20261207T203000Z.json`,
    /// with `-2`, `-3`, … appended if that name is taken.
    static func asideURL(for url: URL, at date: Date, exists: (URL) -> Bool) -> URL {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"
        let stem = "\(url.deletingPathExtension().lastPathComponent).unreadable-\(formatter.string(from: date))"
        let directory = url.deletingLastPathComponent()
        var candidate = directory.appending(path: "\(stem).\(url.pathExtension)")
        var counter = 2
        while exists(candidate) {
            candidate = directory.appending(path: "\(stem)-\(counter).\(url.pathExtension)")
            counter += 1
        }
        return candidate
    }
}

/// A saved file couldn't be read. It has already been set aside, so saving again is safe.
struct UnreadableFileKept: Error, Equatable {
    let keptAs: URL
    let reason: SetAsideReason
}
