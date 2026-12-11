import AvatarKit
import Testing
@testable import BeatBauCore

struct CopyCheckTests {
    private static let phrase: [MoveID] = [.stomp, .clap, .stomp, .clap]

    @Test func test_check_whenAnswerEqualsPhrase_matches() {
        // Act
        let result = CopyCheck.check(answer: [.stomp, .clap, .stomp, .clap], phrase: Self.phrase)

        // Assert
        #expect(result == .match)
    }

    @Test func test_check_whenThirdCardIsWrong_pointsAtThirdCount() {
        // Act
        let result = CopyCheck.check(answer: [.stomp, .clap, .jump, .clap], phrase: Self.phrase)

        // Assert
        #expect(result == .wrong(firstCount: 2))
    }

    @Test func test_check_whenTwoCardsAreWrong_pointsAtTheFirst() {
        // Act
        let result = CopyCheck.check(answer: [.stomp, .spin, .stomp, .jump], phrase: Self.phrase)

        // Assert
        #expect(result == .wrong(firstCount: 1))
    }

    @Test func test_check_whenAnswerIsEmpty_pointsAtFirstCount() {
        // Act
        let result = CopyCheck.check(answer: [nil, nil, nil, nil], phrase: Self.phrase)

        // Assert
        #expect(result == .wrong(firstCount: 0))
    }

    @Test func test_check_whenLastCardIsMissing_pointsAtLastCount() {
        // Act
        let result = CopyCheck.check(answer: [.stomp, .clap, .stomp, nil], phrase: Self.phrase)

        // Assert
        #expect(result == .wrong(firstCount: 3))
    }

    @Test func test_check_whenAnswerHasCardAfterThePhrase_pointsAtThatCount() {
        // Arrange: the rival danced nothing there.
        let answer: [MoveID?] = [.stomp, .clap, .stomp, .clap, .jump]

        // Act
        let result = CopyCheck.check(answer: answer, phrase: Self.phrase)

        // Assert
        #expect(result == .wrong(firstCount: 4))
    }

    @Test func test_check_whenAnswerHasEmptyCountsAfterThePhrase_matches() {
        // Arrange: a whole bar with the phrase on its first counts.
        let answer: [MoveID?] = [.stomp, .clap, .stomp, .clap, nil, nil, nil, nil]

        // Act
        let result = CopyCheck.check(answer: answer, phrase: Self.phrase)

        // Assert
        #expect(result == .match)
    }

    @Test func test_check_whenAnswerIsShorterThanPhrase_pointsAtFirstMissingCount() {
        // Act
        let result = CopyCheck.check(answer: [.stomp, .clap], phrase: Self.phrase)

        // Assert
        #expect(result == .wrong(firstCount: 2))
    }

    // MARK: - The cards already right

    @Test func test_rightCounts_whenSomeCardsMatch_listsTheirCounts() {
        // Act
        let right = CopyCheck.rightCounts(answer: [.stomp, .spin, .stomp, .clap], phrase: Self.phrase)

        // Assert
        #expect(right == [0, 2, 3])
    }

    @Test func test_rightCounts_whenAnswerIsEmpty_isEmpty() {
        // Act
        let right = CopyCheck.rightCounts(answer: [nil, nil, nil, nil], phrase: Self.phrase)

        // Assert
        #expect(right.isEmpty)
    }

    @Test func test_rightCounts_whenAnswerIsLongerThanThePhrase_ignoresTheRest() {
        // Act
        let right = CopyCheck.rightCounts(answer: [.stomp, .clap, .stomp, .clap, .stomp], phrase: Self.phrase)

        // Assert
        #expect(right == [0, 1, 2, 3])
    }
}
