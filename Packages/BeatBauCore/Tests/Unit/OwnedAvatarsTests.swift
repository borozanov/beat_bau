import AvatarKit
import Testing
@testable import BeatBauCore

@MainActor
struct OwnedAvatarsTests {
    private let repository = QuestProgressRepositoryDouble()

    private func makeOwnership() -> (OwnedAvatars, QuestBook) {
        let book = QuestBook(repository: repository)
        return (OwnedAvatars(book: book), book)
    }

    @Test(arguments: [AvatarID.bau, .boy, .girl, .dog, .cat, .robot])
    func test_owns_whenStarter_isTrue(avatar: AvatarID) {
        // Arrange
        let (ownership, _) = makeOwnership()

        // Act
        let owns = ownership.owns(avatar)

        // Assert
        #expect(owns)
    }

    @Test func test_owns_whenDinoIsNotBeaten_isFalse() {
        // Arrange
        let (ownership, _) = makeOwnership()

        // Act
        let owns = ownership.owns(.dino)

        // Assert
        #expect(!owns)
    }

    /// The penguin is Ice's champion (F21), locked until beaten like the dino.
    @Test func test_owns_whenPenguinIsNotBeaten_isFalse() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (ownership, _) = makeOwnership()

        // Act
        let owns = ownership.owns(.penguin)

        // Assert
        #expect(!owns)
    }

    @Test func test_owns_whenPenguinIsBeatenNow_isTrue() {
        // Arrange
        let (ownership, book) = makeOwnership()

        // Act
        book.recordWin(.penguin, stars: 2)

        // Assert
        #expect(ownership.owns(.penguin))
    }

    /// The gingerbread man is Candy's champion (F25), locked until beaten like the others.
    @Test func test_owns_whenGingerbreadManIsNotBeaten_isFalse() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3, .penguin: 3])
        let (ownership, _) = makeOwnership()

        // Act
        let owns = ownership.owns(.gingerbread)

        // Assert
        #expect(!owns)
    }

    @Test func test_owns_whenGingerbreadManIsBeatenNow_isTrue() {
        // Arrange
        let (ownership, book) = makeOwnership()

        // Act
        book.recordWin(.gingerbread, stars: 1)

        // Assert
        #expect(ownership.owns(.gingerbread))
    }

    /// The unicorn is Clouds' champion (F16), locked until beaten like the others.
    @Test func test_owns_whenUnicornIsNotBeaten_isFalse() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3, .penguin: 3, .gingerbread: 3])
        let (ownership, _) = makeOwnership()

        // Act
        let owns = ownership.owns(.unicorn)

        // Assert
        #expect(!owns)
    }

    @Test func test_owns_whenUnicornIsBeatenNow_isTrue() {
        // Arrange
        let (ownership, book) = makeOwnership()

        // Act
        book.recordWin(.unicorn, stars: 1)

        // Assert
        #expect(ownership.owns(.unicorn))
    }

    @Test func test_owns_whenDinoWasBeatenBefore_isTrue() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 1])
        let (ownership, _) = makeOwnership()

        // Act
        let owns = ownership.owns(.dino)

        // Assert
        #expect(owns)
    }

    @Test func test_owns_whenDinoIsBeatenNow_isTrue() {
        // Arrange
        let (ownership, book) = makeOwnership()

        // Act
        book.recordWin(.dino, stars: 3)

        // Assert
        #expect(ownership.owns(.dino))
    }

    @Test func test_owns_whenAvatarIsUnknown_isFalse() {
        // Arrange
        let (ownership, _) = makeOwnership()

        // Act
        let owns = ownership.owns(AvatarID(rawValue: "unknown"))

        // Assert
        #expect(!owns)
    }

    @Test func test_starters_withRivalRewards_coverEveryAvatar() {
        // Arrange: every avatar is either everyone's or won from a rival, never out of reach.
        let rewards = Set(OwnedAvatars.rivals.map(\.reward))

        // Act
        let reachable = OwnedAvatars.starters.union(rewards)

        // Assert
        #expect(reachable == Set(AvatarCatalog.all.map(\.id)))
    }

    @Test func test_starters_whenListed_includeNoRivalReward() {
        // Arrange
        let rewards = Set(OwnedAvatars.rivals.map(\.reward))

        // Act
        let overlap = OwnedAvatars.starters.intersection(rewards)

        // Assert
        #expect(overlap.isEmpty)
    }
}
