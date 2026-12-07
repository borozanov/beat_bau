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
        try FileStorage.read(fileURL).map { try JSONDecoder().decode(Routine.self, from: $0) }
    }

    func save(_ routine: Routine) throws {
        try FileStorage.write(try JSONEncoder().encode(routine), to: fileURL)
    }
}
