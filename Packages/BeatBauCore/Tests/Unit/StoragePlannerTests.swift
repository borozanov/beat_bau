import AvatarKit
import Foundation
import Testing
@testable import BeatBauCore

struct StoragePlannerTests {
    private static let legacyRoutine = Data("""
    {"slots":["jump",null,null,null,null,null,null,null],"repeatCount":1,"isMirrored":false,"hasCountIn":true,"characterColor":"berry"}
    """.utf8)
    private static let legacyRoutineWithoutColour = Data("""
    {"slots":["jump",null,null,null,null,null,null,null],"repeatCount":1,"isMirrored":false,"hasCountIn":true}
    """.utf8)

    private static func migratedRoutine() throws -> Data {
        var routine = Routine()
        try routine.place(.jump, at: 0)
        return try RoutineFileCodec.encode(routine)
    }

    private static func dancer(_ skin: SkinID) throws -> Data {
        try DancerFileCodec.encode(DancerSelection(avatar: .bau, skin: skin))
    }

    @Test func test_plan_whenNoFiles_doesNothing() throws {
        // Arrange / Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil)

        // Assert
        #expect(actions.isEmpty)
    }

    @Test func test_plan_whenLegacyRoutineAndNoDancer_writesDancerFromColourThenRoutine() throws {
        // Arrange / Act
        let actions = try StoragePlanner.plan(routine: Self.legacyRoutine, dancer: nil)

        // Assert
        #expect(actions == [.write(.dancer, try Self.dancer(.berry)), .write(.routine, try Self.migratedRoutine())])
    }

    @Test func test_plan_whenLegacyRoutineAndDancerExists_rewritesOnlyRoutine() throws {
        // Arrange
        let existingDancer = try Self.dancer(.ocean)

        // Act
        let actions = try StoragePlanner.plan(routine: Self.legacyRoutine, dancer: existingDancer)

        // Assert
        #expect(actions == [.write(.routine, try Self.migratedRoutine())])
    }

    @Test func test_plan_whenLegacyRoutineHasNoColour_rewritesOnlyRoutine() throws {
        // Arrange / Act
        let actions = try StoragePlanner.plan(routine: Self.legacyRoutineWithoutColour, dancer: nil)

        // Assert
        #expect(actions == [.write(.routine, try Self.migratedRoutine())])
    }

    @Test func test_plan_whenLegacyColourIsUnknown_writesStarterDancer() throws {
        // Arrange
        let routine = Data("""
        {"slots":[null,null,null,null,null,null,null,null],"repeatCount":1,"isMirrored":false,"hasCountIn":true,"characterColor":"plaid"}
        """.utf8)

        // Act
        let actions = try StoragePlanner.plan(routine: routine, dancer: nil)

        // Assert
        #expect(actions.first == .write(.dancer, try DancerFileCodec.encode(.starter)))
    }

    @Test func test_plan_whenRoutineIsVersionOne_rewritesItAsCurrentVersion() throws {
        // Arrange
        let versionOne = Data("""
        {"schemaVersion":1,"routine":{"slots":["jump",null,null,null,null,null,null,null],"repeatCount":1,"isMirrored":true,"hasCountIn":false}}
        """.utf8)

        // Act
        let actions = try StoragePlanner.plan(routine: versionOne, dancer: try Self.dancer(.ocean))

        // Assert
        #expect(actions == [.write(.routine, try Self.migratedRoutine())])
    }

    @Test func test_plan_whenFilesAreCurrent_doesNothing() throws {
        // Arrange / Act
        let actions = try StoragePlanner.plan(routine: try Self.migratedRoutine(), dancer: try Self.dancer(.ocean))

        // Assert
        #expect(actions.isEmpty)
    }

    @Test func test_plan_whenRunAgainAfterApplyingActions_doesNothing() throws {
        // Arrange
        var files: [StoredFile: Data] = [.routine: Self.legacyRoutine]
        for case let .write(file, data) in try StoragePlanner.plan(routine: files[.routine], dancer: files[.dancer]) {
            files[file] = data
        }

        // Act
        let secondRun = try StoragePlanner.plan(routine: files[.routine], dancer: files[.dancer])

        // Assert
        #expect(secondRun.isEmpty)
    }

    @Test func test_plan_whenOnlyDancerWasWrittenBeforeAStop_finishesWithRoutine() throws {
        // Arrange: the previous launch wrote the dancer, then stopped before rewriting the routine.
        let dancerFromPreviousLaunch = try Self.dancer(.berry)

        // Act
        let actions = try StoragePlanner.plan(routine: Self.legacyRoutine, dancer: dancerFromPreviousLaunch)

        // Assert
        #expect(actions == [.write(.routine, try Self.migratedRoutine())])
    }

    // MARK: - Unreadable files are kept, never overwritten

    private static let garbage = Data("not json".utf8)

    @Test func test_plan_whenRoutineIsDamaged_setsItAside() throws {
        // Arrange / Act
        let actions = try StoragePlanner.plan(routine: Self.garbage, dancer: try Self.dancer(.ocean))

        // Assert
        #expect(actions == [.setAside(.routine, .damaged)])
    }

    @Test func test_plan_whenRoutineIsFromNewerVersion_setsItAside() throws {
        // Arrange
        let newer = Data(#"{"schemaVersion":3,"routine":{}}"#.utf8)

        // Act
        let actions = try StoragePlanner.plan(routine: newer, dancer: nil)

        // Assert
        #expect(actions == [.setAside(.routine, .newerVersion(found: 3))])
    }

    @Test func test_plan_whenDancerHasInvalidVersion_setsItAsideWithThatReason() throws {
        // Arrange
        let invalid = Data(#"{"schemaVersion":-1,"avatar":"bau","skin":"berry"}"#.utf8)

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: invalid)

        // Assert
        #expect(actions == [.setAside(.dancer, .invalidVersion(found: -1))])
    }

    @Test func test_plan_whenDancerIsDamaged_setsItAside() throws {
        // Arrange / Act
        let actions = try StoragePlanner.plan(routine: try Self.migratedRoutine(), dancer: Self.garbage)

        // Assert
        #expect(actions == [.setAside(.dancer, .damaged)])
    }

    @Test func test_plan_whenDancerIsDamagedAndRoutineIsLegacy_setsAsideThenMigratesColour() throws {
        // Arrange / Act
        let actions = try StoragePlanner.plan(routine: Self.legacyRoutine, dancer: Self.garbage)

        // Assert
        #expect(actions == [
            .setAside(.dancer, .damaged),
            .write(.dancer, try Self.dancer(.berry)),
            .write(.routine, try Self.migratedRoutine()),
        ])
    }

    @Test func test_plan_whenRunAgainAfterSettingAside_doesNothing() throws {
        // Arrange
        var files: [StoredFile: Data] = [.routine: Self.garbage, .dancer: Self.garbage]
        for action in try StoragePlanner.plan(routine: files[.routine], dancer: files[.dancer]) {
            switch action {
            case let .setAside(file, _): files[file] = nil
            case let .write(file, data): files[file] = data
            case .restore: Issue.record("Nothing was kept, so nothing should be restored")
            }
        }

        // Act
        let secondRun = try StoragePlanner.plan(routine: files[.routine], dancer: files[.dancer])

        // Assert
        #expect(secondRun.isEmpty)
    }
}

extension StoragePlannerTests {
    // MARK: - Kept copies come back when there is no current file

    private static func kept(_ name: String, _ data: Data) -> KeptFile {
        KeptFile(name: name, data: data)
    }

    @Test func test_plan_whenNoRoutineAndReadableKeptCopy_restoresIt() throws {
        // Arrange
        let kept = [Self.kept("routine.unreadable-20261207T203000Z.json", try Self.migratedRoutine())]

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: try Self.dancer(.ocean), keptRoutines: kept)

        // Assert
        #expect(actions == [.restore(.routine, fromKept: "routine.unreadable-20261207T203000Z.json")])
    }

    @Test func test_plan_whenNewestKeptCopyIsStillUnreadable_restoresNewestReadableOne() throws {
        // Arrange
        let kept = [
            Self.kept("routine.unreadable-20261208T090000Z.json", Self.garbage),
            Self.kept("routine.unreadable-20261207T203000Z.json", try Self.migratedRoutine()),
        ]

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: try Self.dancer(.ocean), keptRoutines: kept)

        // Assert
        #expect(actions == [.restore(.routine, fromKept: "routine.unreadable-20261207T203000Z.json")])
    }

    @Test func test_plan_whenCurrentRoutineExists_neverRestoresOverIt() throws {
        // Arrange
        let current = try RoutineFileCodec.encode(Routine())
        let kept = [Self.kept("routine.unreadable-20261207T203000Z.json", try Self.migratedRoutine())]

        // Act
        let actions = try StoragePlanner.plan(routine: current, dancer: try Self.dancer(.ocean), keptRoutines: kept)

        // Assert
        #expect(actions.isEmpty)
    }

    @Test func test_plan_whenRoutineIsDamagedAndReadableKeptCopyExists_setsAsideThenRestores() throws {
        // Arrange
        let kept = [Self.kept("routine.unreadable-20261207T203000Z.json", try Self.migratedRoutine())]

        // Act
        let actions = try StoragePlanner.plan(routine: Self.garbage, dancer: try Self.dancer(.ocean), keptRoutines: kept)

        // Assert
        #expect(actions == [
            .setAside(.routine, .damaged),
            .restore(.routine, fromKept: "routine.unreadable-20261207T203000Z.json"),
        ])
    }

    @Test func test_plan_whenRestoredRoutineIsLegacy_migratesIt() throws {
        // Arrange
        let kept = [Self.kept("routine.unreadable-20261207T203000Z.json", Self.legacyRoutine)]

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, keptRoutines: kept)

        // Assert
        #expect(actions == [
            .restore(.routine, fromKept: "routine.unreadable-20261207T203000Z.json"),
            .write(.dancer, try Self.dancer(.berry)),
            .write(.routine, try Self.migratedRoutine()),
        ])
    }

    @Test func test_plan_whenDancerIsRestored_doesNotOverwriteItWithLegacyColour() throws {
        // Arrange
        let kept = [Self.kept("dancer.unreadable-20261207T203000Z.json", try Self.dancer(.ocean))]

        // Act
        let actions = try StoragePlanner.plan(routine: Self.legacyRoutine, dancer: nil, keptDancers: kept)

        // Assert
        #expect(actions == [
            .restore(.dancer, fromKept: "dancer.unreadable-20261207T203000Z.json"),
            .write(.routine, try Self.migratedRoutine()),
        ])
    }

    @Test func test_plan_whenRunAgainAfterRestoring_doesNothing() throws {
        // Arrange
        var files: [StoredFile: Data] = [:]
        var kept = [Self.kept("routine.unreadable-20261207T203000Z.json", Self.legacyRoutine)]
        for action in try StoragePlanner.plan(routine: nil, dancer: nil, keptRoutines: kept) {
            switch action {
            case let .setAside(file, _): files[file] = nil
            case let .write(file, data): files[file] = data
            case let .restore(file, name):
                files[file] = kept.first { $0.name == name }?.data
                kept.removeAll { $0.name == name }
            }
        }

        // Act
        let secondRun = try StoragePlanner.plan(routine: files[.routine], dancer: files[.dancer], keptRoutines: kept)

        // Assert
        #expect(secondRun.isEmpty)
    }
}

struct KeptNamesTests {
    @Test func test_keptNames_whenSeveralKeptCopies_ordersNewestFirst() {
        // Arrange
        let names = [
            "routine.json",
            "routine.unreadable-20261207T203000Z.json",
            "routine.unreadable-20261208T090000Z.json",
            "routine.unreadable-20261207T203000Z-2.json",
            "dancer.unreadable-20261209T000000Z.json",
            ".DS_Store",
        ]

        // Act
        let kept = FileStorage.keptNames(of: "routine.json", among: names)

        // Assert
        #expect(kept == [
            "routine.unreadable-20261208T090000Z.json",
            "routine.unreadable-20261207T203000Z-2.json",
            "routine.unreadable-20261207T203000Z.json",
        ])
    }
}

struct AsideURLTests {
    private static let url = URL(filePath: "/data/routine.json")
    private static let date = Date(timeIntervalSince1970: 1_796_675_400) // 2026-12-07 20:30:00 UTC

    @Test func test_asideURL_whenNameIsFree_usesUTCTimestamp() {
        // Arrange / Act
        let aside = FileStorage.asideURL(for: Self.url, at: Self.date) { _ in false }

        // Assert
        #expect(aside.path == "/data/routine.unreadable-20261207T203000Z.json")
    }

    @Test func test_asideURL_whenNameIsTaken_appendsCounter() {
        // Arrange
        let taken = "/data/routine.unreadable-20261207T203000Z.json"

        // Act
        let aside = FileStorage.asideURL(for: Self.url, at: Self.date) { $0.path == taken }

        // Assert
        #expect(aside.path == "/data/routine.unreadable-20261207T203000Z-2.json")
    }
}
