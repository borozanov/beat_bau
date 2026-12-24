import SwiftUI
import Testing
@testable import AvatarKit

/// The darker shade a skin gives the thin edge round clothes (I-034).
struct SkinShadeTests {
    /// Every dancer whose clothes get the edge: the penguin's is round its scarf (F15), the
    /// gingerbread man's round his bow tie and buttons (F25), the unicorn's round its star and hooves (F16).
    private static let clothedDancers: [AvatarDefinition] = [.cat, .dog, .boy, .girl, .penguin, .gingerbread, .unicorn]

    private static var clothedSkins: [(AvatarID, SkinID)] {
        clothedDancers.flatMap { dancer in dancer.skins.map { (dancer.id, $0.id) } }
    }

    /// The edge only reads as an edge if it is darker than the clothes, in every colour the child
    /// can pick, also for the boy, whose second colour is his shorts.
    @Test(arguments: clothedSkins)
    func test_shade_inEveryClothedDancerColour_isDarkerThanTheClothes(dancer: AvatarID, skin id: SkinID) throws {
        // Arrange
        let definition = try #require(Self.clothedDancers.first { $0.id == dancer })
        let skin = definition.skin(id)

        // Act
        let shade = skin.shade

        // Assert
        #expect(Self.luminance(of: shade) < Self.luminance(of: skin.primary))
    }

    /// Swapping the second colour (the boy's shorts) keeps the edge a shade of the clothes.
    @Test func test_withSecondary_whenSecondaryIsSwapped_keepsTheShade() {
        // Arrange
        let skin = Skin.sunny

        // Act
        let swapped = skin.with(secondary: .blue)

        // Assert
        #expect(swapped.shade == skin.shade)
    }

    /// A skin that names no shade uses its second colour, the shared darker shade of the first.
    @Test func test_init_whenNoShadeIsGiven_usesTheSecondColour() {
        // Arrange / Act
        let skin = Skin(id: .sunny, label: "x", primary: .yellow, secondary: .orange, ink: .black)

        // Assert
        #expect(skin.shade == .orange)
    }

    /// Relative luminance, from the colour's linear components.
    private static func luminance(of color: Color) -> Float {
        let resolved = color.resolve(in: EnvironmentValues())
        return 0.2126 * resolved.linearRed + 0.7152 * resolved.linearGreen + 0.0722 * resolved.linearBlue
    }
}
