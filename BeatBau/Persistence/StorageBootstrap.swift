import AvatarKit
import Foundation
import os

/// The files the app keeps.
enum StoredFile: Equatable, Sendable {
    case routine
    case dancer
}

/// One change to the files on disk.
enum StorageAction: Equatable, Sendable {
    case write(StoredFile, Data)
}

/// Decides how to bring the saved files up to the current formats. Pure: it only looks at
/// the files' contents, so every case is unit-tested without a disk.
///
/// Order matters: the dancer is written before the routine is rewritten, so if the app stops
/// in between, the old routine (with its colour) is still there and the next launch finishes.
/// Planning again after the actions were applied yields no actions.
enum StoragePlanner {
    /// - Throws: only if a migrated file can't be encoded; then nothing should be written.
    static func plan(routine routineData: Data?, dancer dancerData: Data?) throws -> [StorageAction] {
        guard let routineData else { return [] }
        let contents: RoutineFileContents
        do {
            contents = try RoutineFileCodec.decode(routineData)
        } catch {
            // An unreadable routine is left exactly as it is; the repository reports it on load.
            return []
        }
        guard contents.needsMigration else { return [] }

        var actions: [StorageAction] = []
        if dancerData == nil, let legacySkin = contents.legacySkin {
            let dancer = DancerSelection(avatar: .bau, skin: legacySkin).resolved()
            actions.append(.write(.dancer, try DancerFileCodec.encode(dancer)))
        }
        actions.append(.write(.routine, try RoutineFileCodec.encode(contents.routine)))
        return actions
    }
}

/// Runs once at launch, before any store reads a file, so stores only ever see current formats.
struct StorageBootstrap {
    let routineURL: URL
    let dancerURL: URL

    /// Applies the plan in order and stops at the first failure, leaving the remaining
    /// files untouched for the next launch.
    func run() throws {
        let actions = try StoragePlanner.plan(
            routine: try FileStorage.read(routineURL),
            dancer: try FileStorage.read(dancerURL)
        )
        for action in actions {
            switch action {
            case let .write(file, data):
                try FileStorage.write(data, to: url(for: file))
            }
        }
    }

    private func url(for file: StoredFile) -> URL {
        switch file {
        case .routine: routineURL
        case .dancer: dancerURL
        }
    }
}
