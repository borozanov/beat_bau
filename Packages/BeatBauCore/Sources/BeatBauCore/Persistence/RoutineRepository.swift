import Foundation

/// Stores the single autosaved routine.
public protocol RoutineRepository {
    /// The saved routine, or `nil` if nothing has been saved yet.
    func load() throws -> Routine?
    func save(_ routine: Routine) throws
}

/// Keeps the routine as a JSON file on the device. Nothing leaves the device.
public struct JSONRoutineRepository: RoutineRepository {
    public static let fileName = "routine.json"
    public static let defaultFileURL = URL.applicationSupportDirectory.appending(path: fileName)

    public let fileURL: URL
    public let now: @Sendable () -> Date

    public init(fileURL: URL, now: @escaping @Sendable () -> Date = { Date() }) {
        self.fileURL = fileURL
        self.now = now
    }

    /// - Throws: `UnreadableFileKept` after setting an unreadable file aside, so the next
    ///   save starts a new file instead of overwriting it.
    public func load() throws -> Routine? {
        guard let data = try FileStorage.read(fileURL) else { return nil }
        do {
            return try RoutineFileCodec.decode(data).routine
        } catch {
            let keptAs = try FileStorage.setAside(fileURL, at: now())
            throw UnreadableFileKept(keptAs: keptAs, reason: SetAsideReason(error))
        }
    }

    public func save(_ routine: Routine) throws {
        try FileStorage.write(try RoutineFileCodec.encode(routine), to: fileURL)
    }
}
