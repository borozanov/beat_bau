import AvatarKit
import Foundation
import Testing
@testable import BeatBauCore

/// Real bootstrap against a real, throwaway directory.
@Suite(.tags(.integration))
struct StorageBootstrapTests {
    private let directory: URL
    private let bootstrap: StorageBootstrap

    init() {
        directory = FileManager.default.temporaryDirectory.appending(path: "BeatBauTests-\(UUID().uuidString)")
        bootstrap = StorageBootstrap(
            routineURL: directory.appending(path: "routine.json"),
            dancerURL: directory.appending(path: "dancer.json"),
            questURL: directory.appending(path: "quest.json"),
            now: { Date(timeIntervalSince1970: 1_796_675_400) } // 2026-12-07 20:30:00 UTC
        )
    }

    private func cleanUp() throws {
        if FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.removeItem(at: directory)
        }
    }

    private func writeLegacyRoutine() throws {
        try FileStorage.write(Data("""
        {"slots":["jump",null,null,null,null,null,null,"clap"],"repeatCount":4,"isMirrored":true,"hasCountIn":true,"characterColor":"ocean"}
        """.utf8), to: bootstrap.routineURL)
    }

    @Test func test_run_whenLegacyRoutineOnDisk_keepsItsCards() throws {
        // Arrange
        defer { try? cleanUp() }
        try writeLegacyRoutine()

        // Act
        try bootstrap.run()

        // Assert
        let routine = try JSONRoutineRepository(fileURL: bootstrap.routineURL).load()
        #expect(routine?.slots == [.jump, nil, nil, nil, nil, nil, nil, .clap])
    }

    @Test func test_run_whenLegacyRoutineOnDisk_writesCurrentFormat() throws {
        // Arrange
        defer { try? cleanUp() }
        try writeLegacyRoutine()

        // Act
        try bootstrap.run()

        // Assert
        let data = try #require(try FileStorage.read(bootstrap.routineURL))
        #expect(try RoutineFileCodec.decode(data).needsMigration == false)
    }

    @Test func test_run_whenLegacyRoutineOnDisk_movesColourToDancer() throws {
        // Arrange
        defer { try? cleanUp() }
        try writeLegacyRoutine()

        // Act
        try bootstrap.run()

        // Assert
        let dancer = try JSONDancerRepository(fileURL: bootstrap.dancerURL).load()
        #expect(dancer == DancerSelection(avatar: .bau, skin: .ocean))
    }

    @Test func test_run_whenNoFiles_createsNothing() throws {
        // Arrange
        defer { try? cleanUp() }

        // Act
        try bootstrap.run()

        // Assert
        #expect(!FileManager.default.fileExists(atPath: directory.path))
    }

    @Test func test_run_whenRoutineIsDamaged_keepsOriginalBytesAside() throws {
        // Arrange
        defer { try? cleanUp() }
        let damaged = Data("{ half a routine".utf8)
        try FileStorage.write(damaged, to: bootstrap.routineURL)

        // Act
        try bootstrap.run()

        // Assert
        let kept = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix("routine.unreadable-") }
            .map { try Data(contentsOf: $0) }
        #expect(kept == [damaged])
    }

    @Test func test_run_whenRoutineIsDamaged_nextSaveDoesNotTouchKeptFile() throws {
        // Arrange
        defer { try? cleanUp() }
        let damaged = Data("{ half a routine".utf8)
        try FileStorage.write(damaged, to: bootstrap.routineURL)
        try bootstrap.run()

        // Act
        try JSONRoutineRepository(fileURL: bootstrap.routineURL).save(Routine())

        // Assert
        let kept = try Data(contentsOf: directory.appending(path: "routine.unreadable-20261207T203000Z.json"))
        #expect(kept == damaged)
    }

    @Test func test_run_whenDancerIsDamaged_keepsOriginalBytesAside() throws {
        // Arrange
        defer { try? cleanUp() }
        let damaged = Data("{ half a dancer".utf8)
        try FileStorage.write(damaged, to: bootstrap.dancerURL)

        // Act
        try bootstrap.run()

        // Assert
        let kept = try Data(contentsOf: directory.appending(path: "dancer.unreadable-20261207T203000Z.json"))
        #expect(kept == damaged)
    }

    @Test func test_run_whenDancerIsDamaged_leavesNoCurrentDancerFile() throws {
        // Arrange
        defer { try? cleanUp() }
        try FileStorage.write(Data("{ half a dancer".utf8), to: bootstrap.dancerURL)

        // Act
        try bootstrap.run()

        // Assert
        #expect(try JSONDancerRepository(fileURL: bootstrap.dancerURL).load() == nil)
    }

    @Test func test_run_whenNoRoutineButReadableKeptCopy_restoresIt() throws {
        // Arrange
        defer { try? cleanUp() }
        var routine = Routine()
        try routine.place(.wave, at: 3)
        let keptURL = directory.appending(path: "routine.unreadable-20261207T203000Z.json")
        try FileStorage.write(try RoutineFileCodec.encode(routine), to: keptURL)

        // Act
        try bootstrap.run()

        // Assert
        #expect(try JSONRoutineRepository(fileURL: bootstrap.routineURL).load() == routine)
    }

    @Test func test_run_whenKeptCopyIsRestored_removesItFromKeptCopies() throws {
        // Arrange
        defer { try? cleanUp() }
        let keptURL = directory.appending(path: "routine.unreadable-20261207T203000Z.json")
        try FileStorage.write(try RoutineFileCodec.encode(Routine()), to: keptURL)

        // Act
        try bootstrap.run()

        // Assert
        #expect(!FileManager.default.fileExists(atPath: keptURL.path))
    }

    // MARK: - Quest progress (F18)

    @Test func test_run_whenQuestFileIsDamaged_keepsOriginalBytesAside() throws {
        // Arrange
        defer { try? cleanUp() }
        let damaged = Data("{ half a quest".utf8)
        try FileStorage.write(damaged, to: bootstrap.questURL)

        // Act
        try bootstrap.run()

        // Assert
        let kept = try Data(contentsOf: directory.appending(path: "quest.unreadable-20261207T203000Z.json"))
        #expect(kept == damaged)
    }

    @Test func test_run_whenNoQuestFileButReadableKeptCopy_restoresTheWin() throws {
        // Arrange: a win that was set aside comes back (the lesson of I-002).
        defer { try? cleanUp() }
        let progress = QuestProgress(beaten: [.dino: 2])
        let keptURL = directory.appending(path: "quest.unreadable-20261207T203000Z.json")
        try FileStorage.write(try QuestFileCodec.encode(progress), to: keptURL)

        // Act
        try bootstrap.run()

        // Assert
        #expect(try JSONQuestProgressRepository(fileURL: bootstrap.questURL).load() == progress)
    }
}

