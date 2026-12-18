import Foundation
import WorldKit

/// Stores what the child has won in Dance-Off Quest.
public protocol QuestProgressRepository {
    /// The saved progress, or `nil` if nothing has been won yet.
    func load() throws -> QuestProgress?
    func save(_ progress: QuestProgress) throws
}

/// Converts quest progress to and from `quest.json`. Pure: no disk access.
///
/// Format v1: `{ "schemaVersion": 1, "beaten": { "dino": 3 }, "worlds": { "jungle": { "stops":
/// { "copy": 3 } } } }`: each beaten rival with its best stars and, since F21, each stop passed on
/// a world's path. `worlds` is optional (written only once a stop is passed), so a file from before
/// F21 reads as no stops passed, and a build from before F21 reads a newer file and ignores them
/// (docs/ARCHITECTURE.md §9). Unknown rivals, worlds and stops are kept; stars are brought into 1…3.
enum QuestFileCodec {
    static let currentVersion = 1

    private struct FileV1: Codable {
        let schemaVersion: Int
        /// Keyed by `RivalID.rawValue`, so the file holds a plain JSON object.
        let beaten: [String: Int]
        /// Keyed by `WorldID.rawValue`.
        let worlds: [String: WorldFile]?
    }

    private struct WorldFile: Codable {
        /// Keyed by `StopID.rawValue`.
        let stops: [String: Int]
    }

    static func encode(_ progress: QuestProgress) throws -> Data {
        let beaten = Dictionary(uniqueKeysWithValues: progress.beaten.map { ($0.key.rawValue, $0.value) })
        let worlds = Dictionary(uniqueKeysWithValues: progress.stops.map { world, stops in
            (world.rawValue, WorldFile(stops: Dictionary(uniqueKeysWithValues: stops.map { ($0.key.rawValue, $0.value) })))
        })
        return try encoder.encode(FileV1(schemaVersion: currentVersion, beaten: beaten, worlds: worlds.isEmpty ? nil : worlds))
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()

    static func decode(_ data: Data) throws -> QuestProgress {
        try FileFormatError.check(try SchemaVersionProbe.version(of: data), newestSupported: currentVersion)
        let file = try JSONDecoder().decode(FileV1.self, from: data)
        let beaten = Dictionary(uniqueKeysWithValues: file.beaten.map { (RivalID(rawValue: $0.key), $0.value) })
        let stops = Dictionary(uniqueKeysWithValues: (file.worlds ?? [:]).map { world, file in
            (WorldID(rawValue: world), Dictionary(uniqueKeysWithValues: file.stops.map { (StopID(rawValue: $0.key), $0.value) }))
        })
        return QuestProgress(beaten: beaten, stops: stops)
    }
}

/// Keeps quest progress as a JSON file on the device. Nothing leaves the device.
public struct JSONQuestProgressRepository: QuestProgressRepository {
    public static let fileName = "quest.json"
    public static let defaultFileURL = URL.applicationSupportDirectory.appending(path: fileName)

    public let fileURL: URL
    public let now: @Sendable () -> Date

    public init(fileURL: URL, now: @escaping @Sendable () -> Date = { Date() }) {
        self.fileURL = fileURL
        self.now = now
    }

    /// - Throws: `UnreadableFileKept` after setting an unreadable file aside, so the next
    ///   save starts a new file instead of overwriting it.
    public func load() throws -> QuestProgress? {
        guard let data = try FileStorage.read(fileURL) else { return nil }
        do {
            return try QuestFileCodec.decode(data)
        } catch {
            let keptAs = try FileStorage.setAside(fileURL, at: now())
            throw UnreadableFileKept(keptAs: keptAs, reason: SetAsideReason(error))
        }
    }

    /// Written atomically, so a win is either saved whole or not at all.
    public func save(_ progress: QuestProgress) throws {
        try FileStorage.write(try QuestFileCodec.encode(progress), to: fileURL)
    }
}
