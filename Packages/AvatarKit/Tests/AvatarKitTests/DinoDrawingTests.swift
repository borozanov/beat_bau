import Testing
@testable import AvatarKit

/// How the dino's legs are drawn as it turns (F14).
struct DinoDrawingTests {
    private static let tolerance = 1e-9

    @Test(arguments: [0.0, 180.0])
    func test_legWidth_whenFacingTheViewerOrAway_isTheBaseWidth(spin: Double) {
        // Arrange / Act
        let width = DinoDrawing.legWidth(turn: Turn(spin: spin))

        // Assert
        #expect(abs(width - DinoDrawing.baseLegWidth) < Self.tolerance)
    }

    /// Side on, a thigh is seen from its widest side, so the legs look thicker, not squashed.
    @Test(arguments: [60.0, 90.0, 120.0])
    func test_legWidth_whenTurnedToTheSide_isThickerThanFacingTheViewer(spin: Double) {
        // Arrange / Act
        let width = DinoDrawing.legWidth(turn: Turn(spin: spin))

        // Assert
        #expect(width > DinoDrawing.baseLegWidth)
    }

    @Test func test_legWidth_whenTurningFurther_neverGetsThinner() {
        // Arrange
        let spins = [0.0, 30.0, 60.0, 90.0]

        // Act
        let widths = spins.map { DinoDrawing.legWidth(turn: Turn(spin: $0)) }

        // Assert
        #expect(zip(widths, widths.dropFirst()).allSatisfy { $0 <= $1 })
    }
}
