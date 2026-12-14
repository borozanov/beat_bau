import AvatarKit
import Testing
@testable import BeatBauCore

struct AnswerTrainTests {
    // MARK: - Making a train

    @Test func test_init_whenFourCounts_startsWithFourEmptyCounts() throws {
        // Arrange & Act
        let train = try AnswerTrain(counts: 4)

        // Assert
        #expect(train.slots == [nil, nil, nil, nil])
    }

    @Test(arguments: [0, Routine.slotCount + 1])
    func test_init_whenCountsDoNotFitTheBar_throws(counts: Int) {
        // Act & Assert
        #expect(throws: RoutineError.slotOutOfRange(counts)) { try AnswerTrain(counts: counts) }
    }

    // MARK: - Adding

    @Test func test_add_whenEmpty_putsCardOnFirstCount() throws {
        // Arrange
        var train = try AnswerTrain(counts: 4)

        // Act
        let landedOn = try train.add(.stomp)

        // Assert
        #expect(landedOn == 0 && train.slots == [.stomp, nil, nil, nil])
    }

    @Test func test_add_whenGapInTheMiddle_fillsTheGap() throws {
        // Arrange
        var train = try AnswerTrain(counts: 4)
        try train.add(.stomp)
        try train.add(.clap)
        try train.add(.jump)
        try train.clear(at: 1)

        // Act
        let landedOn = try train.add(.spin)

        // Assert
        #expect(landedOn == 1)
    }

    @Test func test_add_whenEveryAnswerCountIsTaken_throwsFull() throws {
        // Arrange: the bar has room for eight, the answer only for two.
        var train = try AnswerTrain(counts: 2)
        try train.add(.stomp)
        try train.add(.clap)

        // Act & Assert
        #expect(throws: RoutineError.full) { try train.add(.jump) }
    }

    @Test func test_add_whenFull_keepsTheCards() throws {
        // Arrange
        var train = try AnswerTrain(counts: 2)
        try train.add(.stomp)
        try train.add(.clap)

        // Act
        _ = try? train.add(.jump)

        // Assert
        #expect(train.slots == [.stomp, .clap])
    }

    // MARK: - Taking a card off

    @Test func test_clear_whenCountHasCard_takesItOff() throws {
        // Arrange
        var train = try AnswerTrain(counts: 4)
        try train.add(.stomp)

        // Act
        try train.clear(at: 0)

        // Assert
        #expect(train.slots == [nil, nil, nil, nil])
    }

    @Test func test_clear_whenCountIsPastTheAnswer_throws() throws {
        // Arrange
        var train = try AnswerTrain(counts: 4)

        // Act & Assert
        #expect(throws: RoutineError.slotOutOfRange(4)) { try train.clear(at: 4) }
    }

    // MARK: - Complete

    @Test func test_isComplete_whenEveryCountHasCard_isTrue() throws {
        // Arrange
        var train = try AnswerTrain(counts: 2)
        try train.add(.stomp)
        try train.add(.clap)

        // Act
        let isComplete = train.isComplete

        // Assert
        #expect(isComplete)
    }

    @Test func test_isComplete_whenOneCountIsEmpty_isFalse() throws {
        // Arrange
        var train = try AnswerTrain(counts: 2)
        try train.add(.stomp)

        // Act
        let isComplete = train.isComplete

        // Assert
        #expect(!isComplete)
    }

    // MARK: - What the dancer performs

    @Test func test_routine_whenAnswered_holdsCardsOnTheFirstCountsAndNothingAfter() throws {
        // Arrange
        var train = try AnswerTrain(counts: 2)
        try train.add(.stomp)
        try train.add(.clap)

        // Act
        let routine = train.routine

        // Assert
        #expect(routine.slots == [.stomp, .clap, nil, nil, nil, nil, nil, nil])
    }

    // MARK: - Shortening

    @Test func test_shorten_whenToTwoCounts_keepsTheFirstTwoCards() throws {
        // Arrange
        var train = try AnswerTrain(counts: 4)
        for move in [MoveID.stomp, .clap, .jump, .spin] {
            try train.add(move)
        }

        // Act
        try train.shorten(to: 2)

        // Assert
        #expect(train.slots == [.stomp, .clap] && train.routine.move(at: 2) == nil)
    }

    @Test func test_shorten_whenLongerThanTheTrain_throws() throws {
        // Arrange
        var train = try AnswerTrain(counts: 2)

        // Act & Assert
        #expect(throws: RoutineError.slotOutOfRange(3)) { try train.shorten(to: 3) }
    }

    // MARK: - Long cards (F20)

    @Test func test_add_whenLongCardFitsInAPair_coversBothCounts() throws {
        // Arrange
        var train = try AnswerTrain(counts: 4)

        // Act
        try train.add(.wave, length: .two)

        // Assert
        #expect(train.slots == [.wave, .wave, nil, nil])
    }

    @Test func test_add_whenOnlyTheLastCountOfAnOddAnswerIsFree_throwsFullForALongCard() throws {
        // Arrange: three counts, the first pair taken; count 3 has no partner inside the answer.
        var train = try AnswerTrain(counts: 3)
        try train.add(.clap)
        try train.add(.stomp)

        // Act / Assert
        #expect(throws: RoutineError.full) { try train.add(.wave, length: .two) }
    }

    @Test func test_shorten_whenNewEndCutsALongCard_takesItOffWhole() throws {
        // Arrange
        var train = try AnswerTrain(counts: 4)
        try train.add(.clap)
        try train.add(.stomp)
        try train.add(.wave, length: .two)

        // Act
        try train.shorten(to: 3)

        // Assert
        #expect(train.slots == [.clap, .stomp, nil])
    }
}
