import Testing
@testable import BeatBauCore

struct QuestProgressTests {
    @Test func test_hasBeaten_whenNoWin_isFalse() {
        // Arrange
        let progress = QuestProgress()

        // Act
        let hasBeaten = progress.hasBeaten(.dino)

        // Assert
        #expect(!hasBeaten)
    }

    @Test func test_recordWin_whenRivalIsNew_keepsItsStars() {
        // Arrange
        var progress = QuestProgress()

        // Act
        progress.recordWin(.dino, stars: 2)

        // Assert
        #expect(progress.stars(for: .dino) == 2 && progress.hasBeaten(.dino))
    }

    @Test func test_recordWin_whenRematchEarnsMoreStars_raisesTheBest() {
        // Arrange
        var progress = QuestProgress(beaten: [.dino: 1])

        // Act
        progress.recordWin(.dino, stars: 3)

        // Assert
        #expect(progress.stars(for: .dino) == 3)
    }

    @Test func test_recordWin_whenRematchEarnsFewerStars_keepsTheBest() {
        // Arrange: the best never goes down.
        var progress = QuestProgress(beaten: [.dino: 3])

        // Act
        progress.recordWin(.dino, stars: 1)

        // Assert
        #expect(progress.stars(for: .dino) == 3)
    }

    @Test(arguments: [(0, 1), (-2, 1), (4, 3)])
    func test_recordWin_whenStarsAreOutOfRange_clampsToOneToThree(stars: Int, kept: Int) {
        // Arrange
        var progress = QuestProgress()

        // Act
        progress.recordWin(.dino, stars: stars)

        // Assert
        #expect(progress.stars(for: .dino) == kept)
    }

    @Test(arguments: [(0, 1), (9, 3)])
    func test_init_whenStarsAreOutOfRange_clampsToOneToThree(stars: Int, kept: Int) {
        // Act
        let progress = QuestProgress(beaten: [.dino: stars])

        // Assert
        #expect(progress.stars(for: .dino) == kept)
    }
}
