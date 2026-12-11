import SwiftUI
import Testing
@testable import AvatarKit

/// How the dino's legs are drawn as it turns (F14), and the colour of its edges (I-029).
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

    /// The thin edge round the arms, the legs, the body and the tail only reads as an edge if it
    /// is darker than the dino itself, in every colour the child can pick (I-029).
    @Test(arguments: AvatarDefinition.dino.skins.map(\.id))
    func test_edgeColor_inEveryDinoColour_isDarkerThanTheDino(skin id: SkinID) {
        // Arrange
        let skin = AvatarDefinition.dino.skin(id)

        // Act
        let edge = DinoDrawing.edgeColor(of: skin)

        // Assert
        #expect(Self.luminance(of: edge) < Self.luminance(of: skin.primary))
    }

    /// Relative luminance, from the colour's linear components.
    private static func luminance(of color: Color) -> Float {
        let resolved = color.resolve(in: EnvironmentValues())
        return 0.2126 * resolved.linearRed + 0.7152 * resolved.linearGreen + 0.0722 * resolved.linearBlue
    }
}
