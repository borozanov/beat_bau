import Testing
@testable import BeatBauCore

/// `-questSeed <rival>`: a UI test can't win Groove, so it starts with the rival beaten (F18), and
/// every champion before it, since worlds open in order (F25).
struct QuestSeedTests {
    @Test func test_rivals_whenTheFirstIsSeededInATestsOwnFolder_isThatRival() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed", "dino"]

        // Act
        let rivals = QuestSeed.rivals(in: arguments)

        // Assert
        #expect(rivals == [.dino])
    }

    /// A child who has beaten the penguin has beaten Rex first.
    @Test func test_rivals_whenPenguinIsSeeded_areRexThenThePenguin() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed", "penguin"]

        // Act
        let rivals = QuestSeed.rivals(in: arguments)

        // Assert
        #expect(rivals == [.dino, .penguin])
    }

    @Test func test_rivals_withoutAStorageFolder_isEmpty() {
        // Arrange: a child's own progress is never touched.
        let arguments = ["/path/to/BeatBau", "-questSeed", "dino"]

        // Act
        let rivals = QuestSeed.rivals(in: arguments)

        // Assert
        #expect(rivals.isEmpty)
    }

    @Test func test_rivals_whenStorageFolderIsInvalid_isEmpty() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "../escape", "-questSeed", "dino"]

        // Act
        let rivals = QuestSeed.rivals(in: arguments)

        // Assert
        #expect(rivals.isEmpty)
    }

    @Test func test_rivals_whenRivalIsUnknown_isEmpty() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed", "yeti"]

        // Act
        let rivals = QuestSeed.rivals(in: arguments)

        // Assert
        #expect(rivals.isEmpty)
    }

    @Test func test_rivals_whenRivalIsMissing_isEmpty() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1", "-questSeed"]

        // Act
        let rivals = QuestSeed.rivals(in: arguments)

        // Assert
        #expect(rivals.isEmpty)
    }

    @Test func test_rivals_withoutASeed_isEmpty() {
        // Arrange
        let arguments = ["/path/to/BeatBau", "-storageFolder", "quest-1"]

        // Act
        let rivals = QuestSeed.rivals(in: arguments)

        // Assert
        #expect(rivals.isEmpty)
    }
}
