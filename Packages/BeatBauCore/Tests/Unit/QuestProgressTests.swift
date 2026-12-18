import Testing
import WorldKit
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

    // MARK: - Stops (F21)

    @Test func test_starsForStop_whenNotPassed_isNil() {
        // Arrange / Act
        let stars = QuestProgress().stars(forStop: .copy, in: .jungle)

        // Assert
        #expect(stars == nil)
    }

    @Test func test_recordStop_whenPlayedAgainWithFewerStars_keepsTheBest() {
        // Arrange
        var progress = QuestProgress(stops: [.jungle: [.copy: 3]])

        // Act
        progress.recordStop(.copy, in: .jungle, stars: 1)

        // Assert
        #expect(progress.stars(forStop: .copy, in: .jungle) == 3)
    }

    @Test func test_recordStop_whenStarsAreOutOfRange_bringsThemIntoOneToThree() {
        // Arrange
        var progress = QuestProgress()

        // Act
        progress.recordStop(.groove, in: .jungle, stars: 9)

        // Assert
        #expect(progress.stars(forStop: .groove, in: .jungle) == 3)
    }

    @Test func test_init_whenAWorldHasNoStops_leavesItOut() {
        // Arrange / Act
        let progress = QuestProgress(stops: [.jungle: [:]])

        // Assert
        #expect(progress == QuestProgress())
    }
}
