import Testing
@testable import BeatBauCore

struct StarsTests {
    @Test func test_earned_whenNoHintsOrRetries_isThree() {
        // Act
        let stars = Stars.earned(hints: 0, retries: 0)

        // Assert
        #expect(stars == 3)
    }

    @Test func test_earned_whenOneHint_isTwo() {
        // Act
        let stars = Stars.earned(hints: 1, retries: 0)

        // Assert
        #expect(stars == 2)
    }

    @Test func test_earned_whenOneHintAndOneRetry_isTwo() {
        // Act
        let stars = Stars.earned(hints: 1, retries: 1)

        // Assert
        #expect(stars == 2)
    }

    @Test func test_earned_whenThreeHints_isOne() {
        // Act
        let stars = Stars.earned(hints: 3, retries: 0)

        // Assert
        #expect(stars == 1)
    }

    @Test func test_earned_whenManyRetries_isStillOne() {
        // Arrange: a win always earns a star; there is no failure.
        let retries = 40

        // Act
        let stars = Stars.earned(hints: 0, retries: retries)

        // Assert
        #expect(stars == Stars.fewest)
    }
}
