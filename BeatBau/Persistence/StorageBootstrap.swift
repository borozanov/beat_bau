import AvatarKit
import Foundation
import os

/// The files the app keeps.
enum StoredFile: Equatable, Sendable {
    case routine
    case dancer
}

/// Why a file was set aside, so the log says what happened.
enum SetAsideReason: Equatable, Sendable {
    case newerVersion(found: Int)
    case invalidVersion(found: Int?)
    /// Not valid JSON, or not the shape its version promises.
    case damaged

    init(_ error: any Error) {
        switch error as? FileFormatError {
        case let .newerVersion(found, _)?: self = .newerVersion(found: found)
        case let .invalidVersion(found)?: self = .invalidVersion(found: found)
        case nil: self = .damaged
        }
    }
}

/// One change to the files on disk.
enum StorageAction: Equatable, Sendable {
    /// Rename a file this app version can't read, so it is kept and never overwritten.
    case setAside(StoredFile, SetAsideReason)
    case write(StoredFile, Data)
}

/// Decides how to bring the saved files up to the current formats. Pure: it only looks at
/// the files' contents, so every case is unit-tested without a disk.
///
/// - A file this version can't read (damaged, or written by a newer version) is set aside
///   first, so the app starts fresh without ever overwriting it.
/// - A v0 routine is rewritten as v1; its colour becomes the dancer if there is no readable dancer.
///
/// Order matters: the dancer is written before the routine is rewritten, so if the app stops
/// in between, the old routine (with its colour) is still there and the next launch finishes.
/// Planning again after the actions were applied yields no actions.
enum StoragePlanner {
    /// - Throws: only if a migrated file can't be encoded; then nothing should be written.
    static func plan(routine routineData: Data?, dancer dancerData: Data?) throws -> [StorageAction] {
        var actions: [StorageAction] = []

        let routine = routineData.map { data in Result { try RoutineFileCodec.decode(data) } }
        if case let .failure(error) = routine {
            actions.append(.setAside(.routine, SetAsideReason(error)))
        }
        let dancer = dancerData.map { data in Result { try DancerFileCodec.decode(data) } }
        if case let .failure(error) = dancer {
            actions.append(.setAside(.dancer, SetAsideReason(error)))
        }

        guard case let .success(contents)? = routine, contents.needsMigration else { return actions }
        let hasReadableDancer = if case .success? = dancer { true } else { false }
        if !hasReadableDancer, let legacySkin = contents.legacySkin {
            let migrated = DancerSelection(avatar: .bau, skin: legacySkin).resolved()
            actions.append(.write(.dancer, try DancerFileCodec.encode(migrated)))
        }
        actions.append(.write(.routine, try RoutineFileCodec.encode(contents.routine)))
        return actions
    }
}

/// Runs once at launch, before any store reads a file, so stores only ever see current formats.
struct StorageBootstrap {
    let routineURL: URL
    let dancerURL: URL
    var now: @Sendable () -> Date = { Date() }

    /// Applies the plan in order and stops at the first failure, leaving the remaining
    /// files untouched for the next launch.
    func run() throws {
        let actions = try StoragePlanner.plan(
            routine: try FileStorage.read(routineURL),
            dancer: try FileStorage.read(dancerURL)
        )
        for action in actions {
            switch action {
            case let .setAside(file, reason):
                let source = url(for: file)
                let destination = Self.asideURL(for: source, at: now()) { FileManager.default.fileExists(atPath: $0.path) }
                try FileManager.default.moveItem(at: source, to: destination)
                Logger(subsystem: "BeatBau", category: "StorageBootstrap")
                    .error("Kept an unreadable file (\(String(describing: reason))) as \(destination.lastPathComponent); starting fresh.")
            case let .write(file, data):
                try FileStorage.write(data, to: url(for: file))
            }
        }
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

    private func url(for file: StoredFile) -> URL {
        switch file {
        case .routine: routineURL
        case .dancer: dancerURL
        }
    }
}
