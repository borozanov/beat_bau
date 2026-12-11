import Foundation
import Testing
@testable import BeatBauCore

/// `quest.json` at launch (F18): treated like `dancer.json`, so a set-aside win comes back.
struct StoragePlannerQuestTests {
    private static let damaged = Data("{ half a quest".utf8)
    private static let newer = Data(#"{"schemaVersion":2,"beaten":{"dino":3}}"#.utf8)

    private static func quest(_ stars: Int) throws -> Data {
        try QuestFileCodec.encode(QuestProgress(beaten: [.dino: stars]))
    }

    @Test func test_plan_whenQuestFileIsCurrent_doesNothing() throws {
        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, quest: try Self.quest(3))

        // Assert
        #expect(actions.isEmpty)
    }

    @Test func test_plan_whenQuestFileIsDamaged_setsItAside() throws {
        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, quest: Self.damaged)

        // Assert
        #expect(actions == [.setAside(.quest, .damaged)])
    }

    @Test func test_plan_whenQuestFileIsFromNewerVersion_setsItAside() throws {
        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, quest: Self.newer)

        // Assert
        #expect(actions == [.setAside(.quest, .newerVersion(found: 2))])
    }

    @Test func test_plan_whenNoQuestFileButReadableKeptCopy_restoresIt() throws {
        // Arrange
        let kept = KeptFile(name: "quest.unreadable-20261210T120000Z.json", data: try Self.quest(2))

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, quest: nil, keptQuests: [kept])

        // Assert
        #expect(actions == [.restore(.quest, fromKept: kept.name)])
    }

    @Test func test_plan_whenQuestFileIsDamagedAndKeptCopyIsReadable_setsAsideThenRestores() throws {
        // Arrange
        let kept = KeptFile(name: "quest.unreadable-20261210T120000Z.json", data: try Self.quest(2))

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, quest: Self.damaged, keptQuests: [kept])

        // Assert
        #expect(actions == [.setAside(.quest, .damaged), .restore(.quest, fromKept: kept.name)])
    }

    @Test func test_plan_whenQuestFileIsCurrent_leavesKeptCopiesKept() throws {
        // Arrange: a current file is never replaced.
        let kept = KeptFile(name: "quest.unreadable-20261210T120000Z.json", data: try Self.quest(3))

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, quest: try Self.quest(1), keptQuests: [kept])

        // Assert
        #expect(actions.isEmpty)
    }

    @Test func test_plan_whenNewestKeptQuestIsUnreadable_restoresTheNextOne() throws {
        // Arrange: kept copies come newest first.
        let unreadable = KeptFile(name: "quest.unreadable-20261210T130000Z.json", data: Self.newer)
        let readable = KeptFile(name: "quest.unreadable-20261210T120000Z.json", data: try Self.quest(2))

        // Act
        let actions = try StoragePlanner.plan(routine: nil, dancer: nil, quest: nil, keptQuests: [unreadable, readable])

        // Assert
        #expect(actions == [.restore(.quest, fromKept: readable.name)])
    }
}
