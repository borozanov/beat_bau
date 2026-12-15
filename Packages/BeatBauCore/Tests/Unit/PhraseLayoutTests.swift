import AvatarKit
import Testing
@testable import BeatBauCore

/// A rival's phrase laid out on the bar, long cards (F20) on pairs.
struct PhraseLayoutTests {
    private static let catalog = MoveCatalog.standard

    @Test func test_placements_whenPhraseHasLongCards_putsThemBackToBackOnTheirCounts() {
        // Arrange: Rex's round 3 (owner, 2026-12-15).
        let cards: [MoveID] = [.jump, .stomp, .clap, .spin]

        // Act
        let placements = PhraseLayout.placements(of: cards, catalog: Self.catalog)

        // Assert
        #expect(placements == [
            Placement(move: .jump, start: 0, length: .two),
            Placement(move: .stomp, start: 2),
            Placement(move: .clap, start: 3),
            Placement(move: .spin, start: 4, length: .two),
        ])
    }

    @Test func test_counts_whenPhraseHasALongCard_putsItOnBothItsCounts() {
        // Arrange
        let placements = PhraseLayout.placements(of: [.jump, .stomp, .clap], catalog: Self.catalog)

        // Act
        let counts = PhraseLayout.counts(of: placements)

        // Assert
        #expect(counts == [.jump, .jump, .stomp, .clap])
    }

    @Test func test_countTotal_whenPhraseIsEmpty_isZero() {
        // Arrange / Act
        let total = PhraseLayout.countTotal(of: [])

        // Assert
        #expect(total == 0)
    }

    @Test func test_firstMisaligned_whenLongCardFollowsOneCount_isThatCard() {
        // Arrange: after one stomp, the spin would start on count 2.
        let placements = PhraseLayout.placements(of: [.stomp, .spin], catalog: Self.catalog)

        // Act
        let misaligned = PhraseLayout.firstMisaligned(in: placements)

        // Assert
        #expect(misaligned?.move == .spin && misaligned?.start == 1)
    }

    @Test func test_firstMisaligned_whenLongCardsSitOnPairs_isNil() {
        // Arrange
        let placements = PhraseLayout.placements(of: [.stomp, .clap, .stomp, .clap, .jump, .spin], catalog: Self.catalog)

        // Act
        let misaligned = PhraseLayout.firstMisaligned(in: placements)

        // Assert
        #expect(misaligned == nil)
    }

    @Test func test_wholeCards_whenTheCutSplitsALongCard_dropsThatCard() {
        // Arrange: stomp, clap, spin on counts 3–4, clap; a cut after 3 counts splits the spin.
        let placements = PhraseLayout.placements(of: [.stomp, .clap, .spin, .clap], catalog: Self.catalog)

        // Act
        let kept = PhraseLayout.wholeCards(of: placements, within: 3)

        // Assert
        #expect(kept.map(\.move) == [.stomp, .clap])
    }

    @Test func test_repeated_whenShownTwice_startsTheSecondShowingRightAfterTheFirst() {
        // Arrange
        let placements = PhraseLayout.placements(of: [.jump, .stomp, .clap], catalog: Self.catalog)

        // Act
        let shown = PhraseLayout.repeated(placements, times: 2)

        // Assert
        #expect(shown.map(\.start) == [0, 2, 3, 4, 6, 7])
    }

    @Test func test_routine_whenLongCardsSitOnPairs_placesEachOnce() throws {
        // Arrange
        let placements = PhraseLayout.placements(of: [.jump, .stomp, .clap, .spin], catalog: Self.catalog)

        // Act
        let routine = try PhraseLayout.routine(of: placements)

        // Assert
        #expect(routine.placements.count == 4 && routine.slots == [.jump, .jump, .stomp, .clap, .spin, .spin, nil, nil])
    }

    @Test func test_routine_whenALongCardIsMisaligned_throws() {
        // Arrange
        let placements = PhraseLayout.placements(of: [.stomp, .spin], catalog: Self.catalog)

        // Act & Assert
        #expect(throws: RoutineError.misaligned(start: 1)) { try PhraseLayout.routine(of: placements) }
    }
}
