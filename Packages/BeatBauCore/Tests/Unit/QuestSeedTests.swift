import Testing
@testable import BeatBauCore

/// `-questSeed <rival>`: a UI test can't win Groove, so it starts with the rival beaten (F18).
struct QuestSeedTests {
    @Test func test_rival_whenSeededInATestsOwnFolder_isTheRival() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed", "dino"]

        // Act
        let rival = QuestSeed.rival(in: arguments)

        // Assert
        #expect(rival == .dino)
    }

    @Test func test_rival_whenPenguinIsSeeded_isThePenguin() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed", "penguin"]

        // Act
        let rival = QuestSeed.rival(in: arguments)

        // Assert
        #expect(rival == .penguin)
    }

    @Test func test_rival_withoutAStorageFolder_isNil() {
        // Arrange: a child's own progress is never touched.
        let arguments = ["/path/to/BeatBau", "-questSeed", "dino"]

        // Act
        let rival = QuestSeed.rival(in: arguments)

        // Assert
        #expect(rival == nil)
    }

    @Test func test_rival_whenStorageFolderIsInvalid_isNil() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "../escape", "-questSeed", "dino"]

        // Act
        let rival = QuestSeed.rival(in: arguments)

        // Assert
        #expect(rival == nil)
    }

    @Test func test_rival_whenRivalIsUnknown_isNil() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed", "yeti"]

        // Act
        let rival = QuestSeed.rival(in: arguments)

        // Assert
        #expect(rival == nil)
    }

    @Test func test_rival_whenRivalIsMissing_isNil() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed"]

        // Act
        let rival = QuestSeed.rival(in: arguments)

        // Assert
        #expect(rival == nil)
    }

    @Test func test_rival_withoutASeed_isNil() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1"]

        // Act
        let rival = QuestSeed.rival(in: arguments)

        // Assert
        #expect(rival == nil)
    }
}
