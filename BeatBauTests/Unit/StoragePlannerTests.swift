import AvatarKit
import Foundation
import Testing
@testable import BeatBau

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
}
