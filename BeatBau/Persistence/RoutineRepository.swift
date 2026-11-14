import Foundation

/// Stores the single autosaved routine.
protocol RoutineRepository {
    /// The saved routine, or `nil` if nothing has been saved yet.
    func load() throws -> Routine?
    func save(_ routine: Routine) throws
}

/// Keeps the routine as a JSON file on the device. Nothing leaves the device.
struct JSONRoutineRepository: RoutineRepository {
    static let defaultFileURL = URL.applicationSupportDirectory.appending(path: "routine.json")

    let fileURL: URL

    func load() throws -> Routine? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode(Routine.self, from: data)
    }

    func save(_ routine: Routine) throws {
        let data = try JSONEncoder().encode(routine)
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: fileURL, options: .atomic)
    }
}
