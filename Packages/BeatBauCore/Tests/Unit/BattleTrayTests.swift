import AvatarKit
import Testing
@testable import BeatBauCore

struct BattleTrayTests {
    @Test func test_moves_whenGuided_offersTheMovesInPlayAndOneMore() {
        // Arrange: stomp and clap in play; jump is the first other core move.
        let phrase: [MoveID] = [.stomp, .clap, .stomp, .clap]

        // Act
        let moves = BattleTray.moves(for: phrase, guidance: .guided, catalog: .standard)

        // Assert: in the catalog's order, as on the studio's shelf.
        #expect(moves.map(\.id) == [.clap, .jump, .stomp])
    }

    @Test func test_moves_whenFromMemory_offersEveryCoreMove() {
        // Arrange
        let phrase: [MoveID] = [.stomp, .clap]

        // Act
        let moves = BattleTray.moves(for: phrase, guidance: .fromMemory, catalog: .standard)

        // Assert
        #expect(moves.map(\.id) == MoveCatalog.standard.moves.filter { $0.isCore && $0.length == .one }.map(\.id))
    }

    @Test func test_moves_whenPhraseUsesEveryCoreMove_offersExactlyThose() {
        // Arrange
        let phrase = MoveCatalog.standard.moves.filter { $0.isCore && $0.length == .one }.map(\.id)

        // Act
        let moves = BattleTray.moves(for: phrase, guidance: .guided, catalog: .standard)

        // Assert
        #expect(moves.map(\.id) == phrase)
    }

    @Test func test_moves_whenGuided_neverOffersASpecialMove() {
        // Arrange: a phrase can't hold one in Copy, and the extra is a core move.
        let phrase: [MoveID] = [.jump]

        // Act
        let moves = BattleTray.moves(for: phrase, guidance: .guided, catalog: .standard)

        // Assert
        #expect(moves.allSatisfy { $0.isCore })
    }

    @Test func test_moves_whenFromMemory_leavesTheLongWaveOut() {
        // Arrange: no phrase can hold a long move yet (F20), so the wave could never be right.
        let phrase: [MoveID] = [.stomp, .clap]

        // Act
        let moves = BattleTray.moves(for: phrase, guidance: .fromMemory, catalog: .standard)

        // Assert
        #expect(!moves.map(\.id).contains(.wave))
    }
}
