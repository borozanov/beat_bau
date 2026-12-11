import AvatarKit
import Foundation
import os

/// The files the app keeps.
enum StoredFile: Equatable, Sendable {
    case routine
    case dancer
    /// What the child has won in Dance-Off Quest (F18).
    case quest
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

/// A set-aside copy of a file, as found next to it on disk.
struct KeptFile: Equatable, Sendable {
    /// The file name, for example `routine.unreadable-20261207T203000Z.json`.
    let name: String
    let data: Data
}

/// One change to the files on disk.
enum StorageAction: Equatable, Sendable {
    /// Rename a file this app version can't read, so it is kept and never overwritten.
    case setAside(StoredFile, SetAsideReason)
    /// Move a kept copy back into place, because there is no current file of that kind.
    case restore(StoredFile, fromKept: String)
    case write(StoredFile, Data)
}

/// Decides how to bring the saved files up to the current formats. Pure: it only looks at
/// the files' contents, so every case is unit-tested without a disk.
///
/// 1. A file this version can't read (damaged, or written by a newer version) is set aside,
///    so the app starts fresh without ever overwriting it.
/// 2. If there is then no current file of a kind (missing, or just set aside), the newest
///    kept copy this version **can** read is restored. A current file is never replaced, so
///    whatever the child is working on stays.
/// 3. An older routine (v0 or v1) is rewritten in the current format. A v0 routine's colour
///    becomes the dancer if there is no readable dancer.
///
/// `quest.json` (F18) gets steps 1 and 2 like the dancer, so a win that was set aside comes back.
///
/// Order matters: the dancer is written before the routine is rewritten, so if the app stops
/// in between, the old routine (with its colour) is still there and the next launch finishes.
/// Planning again after the actions were applied yields no actions.
enum StoragePlanner {
    /// - Parameters:
    ///   - keptRoutines, keptDancers, keptQuests: set-aside copies, newest first.
    /// - Throws: only if a migrated file can't be encoded; then nothing should be written.
    static func plan(
        routine routineData: Data?,
        dancer dancerData: Data?,
        quest questData: Data? = nil,
        keptRoutines: [KeptFile] = [],
        keptDancers: [KeptFile] = [],
        keptQuests: [KeptFile] = []
    ) throws -> [StorageAction] {
        var actions: [StorageAction] = []

        var routine = try current(.routine, routineData, actions: &actions, decode: RoutineFileCodec.decode)
        var dancer = try current(.dancer, dancerData, actions: &actions, decode: DancerFileCodec.decode)
        let quest = try current(.quest, questData, actions: &actions, decode: QuestFileCodec.decode)
        if routine == nil, let kept = newestReadable(keptRoutines, decode: RoutineFileCodec.decode) {
            actions.append(.restore(.routine, fromKept: kept.file.name))
            routine = kept.contents
        }
        if dancer == nil, let kept = newestReadable(keptDancers, decode: DancerFileCodec.decode) {
            actions.append(.restore(.dancer, fromKept: kept.file.name))
            dancer = kept.contents
        }
        if quest == nil, let kept = newestReadable(keptQuests, decode: QuestFileCodec.decode) {
            actions.append(.restore(.quest, fromKept: kept.file.name))
        }

        guard let routine, routine.needsMigration else { return actions }
        if dancer == nil, let legacySkin = routine.legacySkin {
            let migrated = DancerSelection(avatar: .bau, skin: legacySkin).resolved()
            actions.append(.write(.dancer, try DancerFileCodec.encode(migrated)))
        }
        actions.append(.write(.routine, try RoutineFileCodec.encode(routine.routine)))
        return actions
    }

    /// The decoded current file, or `nil` if there is none or it had to be set aside.
    private static func current<Contents>(
        _ file: StoredFile,
        _ data: Data?,
        actions: inout [StorageAction],
        decode: (Data) throws -> Contents
    ) throws -> Contents? {
        guard let data else { return nil }
        do {
            return try decode(data)
        } catch {
            actions.append(.setAside(file, SetAsideReason(error)))
            return nil
        }
    }

    /// The newest kept copy this version can read. Unreadable copies stay where they are.
    private static func newestReadable<Contents>(
        _ kept: [KeptFile],
        decode: (Data) throws -> Contents
    ) -> (file: KeptFile, contents: Contents)? {
        for file in kept {
            // A copy this version still can't read is simply skipped; it stays kept on disk.
            guard let contents = try? decode(file.data) else { continue }
            return (file, contents)
        }
        return nil
    }
}

/// Runs once at launch, before any store reads a file, so stores only ever see current formats.
public struct StorageBootstrap {
    public let routineURL: URL
    public let dancerURL: URL
    public let questURL: URL
    public let now: @Sendable () -> Date

    private let logger = Logger(subsystem: "BeatBau", category: "StorageBootstrap")

    public init(routineURL: URL, dancerURL: URL, questURL: URL, now: @escaping @Sendable () -> Date = { Date() }) {
        self.routineURL = routineURL
        self.dancerURL = dancerURL
        self.questURL = questURL
        self.now = now
    }

    /// Applies the plan in order and stops at the first failure, leaving the remaining
    /// files untouched for the next launch.
    public func run() throws {
        let actions = try StoragePlanner.plan(
            routine: try FileStorage.read(routineURL),
            dancer: try FileStorage.read(dancerURL),
            quest: try FileStorage.read(questURL),
            keptRoutines: try keptFiles(of: routineURL),
            keptDancers: try keptFiles(of: dancerURL),
            keptQuests: try keptFiles(of: questURL)
        )
        for action in actions {
            switch action {
            case let .setAside(file, reason):
                let destination = try FileStorage.setAside(url(for: file), at: now())
                logger.error("Kept an unreadable file (\(String(describing: reason))) as \(destination.lastPathComponent); starting fresh.")
            case let .restore(file, name):
                let destination = url(for: file)
                // `moveItem` refuses to overwrite, so a current file can never be lost here.
                try FileManager.default.moveItem(at: destination.deletingLastPathComponent().appending(path: name), to: destination)
                logger.notice("Restored \(name) as \(destination.lastPathComponent).")
            case let .write(file, data):
                try FileStorage.write(data, to: url(for: file))
            }
        }
    }

    /// The set-aside copies of a file, newest first.
    private func keptFiles(of url: URL) throws -> [KeptFile] {
        let directory = url.deletingLastPathComponent()
        guard FileManager.default.fileExists(atPath: directory.path) else { return [] }
        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        return try FileStorage.keptNames(of: url.lastPathComponent, among: names).map { name in
            KeptFile(name: name, data: try Data(contentsOf: directory.appending(path: name)))
        }
    }

    private func url(for file: StoredFile) -> URL {
        switch file {
        case .routine: routineURL
        case .dancer: dancerURL
        case .quest: questURL
        }
    }
}
