import Testing
import WorldKit
@testable import BeatBauCore

/// The places the studio can dance in (F21): the studio always, a world's place once the world is
/// open, over a real quest book with a test repository.
@MainActor
struct OpenPlacesTests {
    private let repository = QuestProgressRepositoryDouble()

    private func makePlaces() -> (OpenPlaces, QuestBook) {
        let book = QuestBook(repository: repository)
        return (OpenPlaces(book: book), book)
    }

    @Test(arguments: [WorldID.studio, .jungle])
    func test_isOpen_atTheStart_opensTheStudioAndTheJungle(place: WorldID) {
        // Arrange
        let (places, _) = makePlaces()

        // Act
        let isOpen = places.isOpen(place)

        // Assert
        #expect(isOpen)
    }

    @Test func test_isOpen_iceBeforeRexIsBeaten_isFalse() {
        // Arrange
        repository.stored = QuestProgress(stops: [.jungle: [.copy: 3, .groove: 3]])
        let (places, _) = makePlaces()

        // Act
        let isOpen = places.isOpen(.ice)

        // Assert
        #expect(!isOpen)
    }

    @Test func test_isOpen_iceWhenTheBookRecordsRexsDefeat_followsAtOnce() {
        // Arrange
        let (places, book) = makePlaces()

        // Act
        book.recordWin(.dino, stars: 1)

        // Assert
        #expect(places.isOpen(.ice))
    }

    @Test func test_isOpen_candyBeforeThePenguinIsBeaten_isFalse() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (places, _) = makePlaces()

        // Act
        let isOpen = places.isOpen(.candy)

        // Assert
        #expect(!isOpen)
    }

    @Test func test_isOpen_candyWhenTheBookRecordsThePenguinsDefeat_followsAtOnce() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3])
        let (places, book) = makePlaces()

        // Act
        book.recordWin(.penguin, stars: 1)

        // Assert
        #expect(places.isOpen(.candy))
    }

    @Test func test_isOpen_cloudsBeforeTheGingerbreadManIsBeaten_isFalse() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3, .penguin: 3])
        let (places, _) = makePlaces()

        // Act
        let isOpen = places.isOpen(.clouds)

        // Assert
        #expect(!isOpen)
    }

    @Test func test_isOpen_cloudsWhenTheBookRecordsTheGingerbreadMansDefeat_followsAtOnce() {
        // Arrange
        repository.stored = QuestProgress(beaten: [.dino: 3, .penguin: 3])
        let (places, book) = makePlaces()

        // Act
        book.recordWin(.gingerbread, stars: 1)

        // Assert
        #expect(places.isOpen(.clouds))
    }

    @Test func test_isOpen_aPlaceThisVersionDoesNotKnow_isFalse() {
        // Arrange
        let (places, _) = makePlaces()

        // Act
        let isOpen = places.isOpen(WorldID(rawValue: "volcanoIsland"))

        // Assert
        #expect(!isOpen)
    }
}
