import AvatarKit
import Foundation
import Testing
@testable import BeatBauCore

struct RoutineTests {
    @Test func test_place_whenSlotIsValid_storesMove() throws {
        // Arrange
        var routine = Routine()

        // Act
        try routine.place(.jump, at: 3)

        // Assert
        #expect(routine.move(at: 3) == .jump)
    }

    @Test func test_place_whenSlotIsOutOfRange_throws() {
        // Arrange
        var routine = Routine()

        // Act / Assert
        #expect(throws: RoutineError.slotOutOfRange(8)) {
            try routine.place(.jump, at: 8)
        }
    }

    // MARK: - Adding to the first empty count (F8)

    @Test func test_firstEmptySlot_whenNew_isFirstCount() {
        // Arrange
        let routine = Routine()

        // Act
        let slot = routine.firstEmptySlot

        // Assert
        #expect(slot == 0)
    }

    @Test func test_firstEmptySlot_whenGapInTheMiddle_isTheGap() throws {
        // Arrange
        var routine = Routine()
        for index in 0..<4 {
            try routine.place(.clap, at: index)
        }
        try routine.clear(at: 2)

        // Act
        let slot = routine.firstEmptySlot

        // Assert
        #expect(slot == 2)
    }

    @Test func test_firstEmptySlot_whenFull_isNil() throws {
        // Arrange
        let routine = try Self.fullRoutine()

        // Act
        let slot = routine.firstEmptySlot

        // Assert
        #expect(slot == nil)
    }

    @Test func test_add_whenCountsAreFree_placesMoveOnFirstEmptyCount() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.clap, at: 0)

        // Act
        try routine.add(.jump)

        // Assert
        #expect(routine.move(at: 1) == .jump)
    }

    @Test func test_add_whenCountsAreFree_returnsCountItPlacedOn() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.clap, at: 0)

        // Act
        let slot = try routine.add(.jump)

        // Assert
        #expect(slot == 1)
    }

    @Test func test_add_whenFull_throws() throws {
        // Arrange
        var routine = try Self.fullRoutine()

        // Act / Assert
        #expect(throws: RoutineError.full) {
            try routine.add(.jump)
        }
    }

    @Test func test_add_whenFull_leavesRoutineUnchanged() throws {
        // Arrange
        var routine = try Self.fullRoutine()
        let before = routine

        // Act
        _ = try? routine.add(.jump)

        // Assert
        #expect(routine == before)
    }

    private static func fullRoutine() throws -> Routine {
        var routine = Routine()
        for index in 0..<Routine.slotCount {
            try routine.place(.clap, at: index)
        }
        return routine
    }

    // MARK: - Clearing

    @Test func test_clear_whenSlotIsOccupied_emptiesSlot() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.clap, at: 0)

        // Act
        try routine.clear(at: 0)

        // Assert
        #expect(routine.move(at: 0) == nil)
    }

    @Test func test_clearAll_whenCardsArePlaced_emptiesEverySlot() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.clap, at: 0)
        try routine.place(.jump, at: 7)

        // Act
        routine.clearAll()

        // Assert
        #expect(routine.slots.allSatisfy { $0 == nil })
    }

    @Test func test_clearAll_whenRepeatIsSet_keepsRepeatCount() throws {
        // Arrange
        var routine = Routine(repeatCount: .fourTimes)
        try routine.place(.clap, at: 0)

        // Act
        routine.clearAll()

        // Assert
        #expect(routine.repeatCount == .fourTimes)
    }

    @Test func test_isEmpty_whenNew_isTrue() {
        // Arrange / Act
        let routine = Routine()

        // Assert
        #expect(routine.isEmpty)
    }

    @Test func test_isEmpty_whenOneCardIsPlaced_isFalse() throws {
        // Arrange
        var routine = Routine()

        // Act
        try routine.place(.wave, at: 5)

        // Assert
        #expect(!routine.isEmpty)
    }

    @Test func test_moveCard_whenDestinationIsEmpty_leavesSourceEmpty() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.spin, at: 1)

        // Act
        try routine.moveCard(from: 1, to: 6)

        // Assert
        #expect(routine.slots == [nil, nil, nil, nil, nil, nil, .spin, nil])
    }

    @Test func test_moveCard_whenDestinationIsOccupied_swapsCards() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.spin, at: 1)
        try routine.place(.wave, at: 2)

        // Act
        try routine.moveCard(from: 1, to: 2)

        // Assert
        #expect(routine.slots == [nil, .wave, .spin, nil, nil, nil, nil, nil])
    }

    @Test func test_moveCard_whenDestinationIsOutOfRange_throws() {
        // Arrange
        var routine = Routine()

        // Act / Assert
        #expect(throws: RoutineError.slotOutOfRange(-1)) {
            try routine.moveCard(from: 0, to: -1)
        }
    }

    @Test func test_move_whenIndexIsOutOfRange_returnsNil() {
        // Arrange
        let routine = Routine()

        // Act
        let move = routine.move(at: 99)

        // Assert
        #expect(move == nil)
    }

    @Test(arguments: [
        (RepeatCount.once, RepeatCount.twice),
        (RepeatCount.twice, RepeatCount.fourTimes),
        (RepeatCount.fourTimes, RepeatCount.once),
    ])
    func test_next_whenCycling_returnsFollowingRepeatCount(current: RepeatCount, expected: RepeatCount) {
        // Arrange / Act
        let next = current.next

        // Assert
        #expect(next == expected)
    }

    @Test func test_codable_whenRoundTripped_returnsEqualRoutine() throws {
        // Arrange
        var routine = Routine(repeatCount: .fourTimes)
        try routine.place(.shake, at: 7)

        // Act
        let data = try JSONEncoder().encode(routine)
        let decoded = try JSONDecoder().decode(Routine.self, from: data)

        // Assert
        #expect(decoded == routine)
    }

    @Test func test_codable_whenSlotHasUnknownMove_keepsItThroughRoundTrip() throws {
        // Arrange
        let json = Data("""
        {"slots":["moonwalk",null,null,null,null,null,null,"clap"],"repeatCount":1,"isMirrored":false,"hasCountIn":true}
        """.utf8)

        // Act
        let decoded = try JSONDecoder().decode(Routine.self, from: json)
        let roundTripped = try JSONDecoder().decode(Routine.self, from: try JSONEncoder().encode(decoded))

        // Assert
        #expect(roundTripped.move(at: 0) == MoveID(rawValue: "moonwalk"))
    }

    @Test func test_decode_whenRepeatCountIsUnknown_readsItAsOnce() throws {
        // Arrange
        let json = Data("""
        {"slots":[null,null,null,null,null,null,null,null],"repeatCount":0,"isMirrored":false,"hasCountIn":true}
        """.utf8)

        // Act
        let routine = try JSONDecoder().decode(Routine.self, from: json)

        // Assert
        #expect(routine.repeatCount == .once)
    }

    @Test func test_decode_whenRepeatCountIsUnknown_keepsCards() throws {
        // Arrange
        let json = Data("""
        {"slots":["clap",null,null,null,null,null,null,"jump"],"repeatCount":99,"isMirrored":false,"hasCountIn":true}
        """.utf8)

        // Act
        let routine = try JSONDecoder().decode(Routine.self, from: json)

        // Assert
        #expect(routine.slots == [.clap, nil, nil, nil, nil, nil, nil, .jump])
    }

    @Test func test_decode_whenRepeatCountIsNotANumber_throws() {
        // Arrange
        let json = Data("""
        {"slots":[null,null,null,null,null,null,null,null],"repeatCount":"lots","isMirrored":false,"hasCountIn":true}
        """.utf8)

        // Act / Assert
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Routine.self, from: json)
        }
    }

    @Test func test_decode_whenSlotCountIsWrong_throws() {
        // Arrange
        let json = Data("""
        {"slots":[null,"clap"],"repeatCount":1,"isMirrored":false,"hasCountIn":true}
        """.utf8)

        // Act / Assert
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Routine.self, from: json)
        }
    }
}
