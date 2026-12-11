import Testing
@testable import BeatBauCore

/// What one launch of the app remembers about the quest (F18): the rivals whose how-to-play
/// intro the child has seen. Never saved: the next launch starts fresh.
@MainActor
struct QuestSessionTests {
    private static let penguin = RivalID(rawValue: "penguin")

    @Test func test_hasSeenIntro_whenTheAppHasJustStarted_isFalse() {
        // Arrange
        let session = QuestSession()

        // Act
        let hasSeen = session.hasSeenIntro(of: .dino)

        // Assert
        #expect(!hasSeen)
    }

    @Test func test_markIntroSeen_forARival_isRememberedForThisLaunch() {
        // Arrange
        let session = QuestSession()

        // Act
        session.markIntroSeen(of: .dino)

        // Assert
        #expect(session.hasSeenIntro(of: .dino))
    }

    @Test func test_markIntroSeen_forOneRival_leavesTheOthersUnseen() {
        // Arrange
        let session = QuestSession()

        // Act
        session.markIntroSeen(of: .dino)

        // Assert
        #expect(!session.hasSeenIntro(of: Self.penguin))
    }
}
