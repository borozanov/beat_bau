import SwiftUI
import Testing
@testable import AvatarKit

/// The unicorn's shape (F16): a horn that towers over its ears, a rainbow in the right order, a tail
/// that floats up with a hop and stays in the picture, and an edge that shows its white coat.
struct UnicornDrawingTests {
    private static let tolerance = 1e-9
    /// The colours of a rainbow, by hue from 0 to 1, starting with the reds just below 1.
    private static let rainbowStart = 0.9

    private static var look: UnicornLook? {
        if case let .unicorn(look) = AvatarDefinition.unicorn.figure {
            return look
        }
        return nil
    }

    // MARK: - The horn

    /// The owner asked for a bigger horn (2026-12-24): it is the highest point of any dancer's head.
    @Test func test_hornReach_whenShipped_isHigherThanAnyOtherHead() {
        // Arrange
        let otherHeads = [RobotDrawing.antennaReach, PenguinDrawing.hatReach, DinoDrawing.crestReach]

        // Act
        let horn = UnicornDrawing.hornReach

        // Assert
        #expect(otherHeads.allSatisfy { horn > $0 })
    }

    /// Only the unicorn's portrait moves down to fit: the others already do.
    @Test func test_portraitReach_whenShipped_isSetForTheUnicornOnly() {
        // Arrange
        let dancers = AvatarCatalog.definitions

        // Act
        let reaching = dancers.filter { $0.figure.portraitReach > 0 }.map(\.id)

        // Assert
        #expect(reaching == [.unicorn])
    }

    // MARK: - Colours

    @Test func test_rainbow_whenShipped_runsFromRedToPurpleInOrder() throws {
        // Arrange
        let look = try #require(Self.look)

        // Act
        let hues = look.rainbow.map { color in
            let hue = Self.hue(of: color)
            return hue > Self.rainbowStart ? hue - 1 : hue
        }

        // Assert
        #expect(hues.count == 6 && zip(hues, hues.dropFirst()).allSatisfy { $0 < $1 })
    }

    /// A white coat needs its edge on a light background, and where an arm crosses the body.
    @Test func test_outline_whenShipped_isMuchDarkerThanTheCoat() throws {
        // Arrange
        let look = try #require(Self.look)

        // Act
        let outline = Self.luminance(of: look.outline)

        // Assert
        #expect(outline < Self.luminance(of: look.coat) / 1.5)
    }

    // MARK: - Hooves

    /// Its soles sit where everyone's feet touch the ground, so jumps and crouches land the same.
    @Test func test_hoof_whenOnTheGround_reachesDownToTheSole() {
        // Arrange
        let sole = HumanoidSkeleton.Proportion.footRadius

        // Act
        let hoof = UnicornDrawing.hoof(halfWidth: 0.06, top: -0.02, sole: sole)

        // Assert
        #expect(abs(hoof.boundingRect.maxY - sole) < 1e-6)
    }

    // MARK: - The tail and the mane

    @Test func test_tailReach_whenStanding_staysInsideTheFigureWidth() {
        // Arrange / Act
        let reach = UnicornDrawing.tailReach

        // Assert
        #expect(reach <= FigureLayout.figureWidth / 2)
    }

    /// In a hop the tip floats up and the root stays on the body.
    @Test func test_raised_whenHopping_liftsTheTipAndKeepsTheRoot() throws {
        // Arrange
        let rest = UnicornDrawing.Tail.tress(lift: 0)

        // Act
        let hopping = rest.raised(by: 0.1)
        let tips = try (#require(rest.outer.last), #require(hopping.outer.last))

        // Assert
        #expect(abs(tips.0.y - tips.1.y - 0.1) < Self.tolerance && hopping.outer.first == rest.outer.first)
    }

    /// Raised or not, both edges end in the same tip, so the stripes all run into it.
    @Test(arguments: [0.0, 0.05, 0.13])
    func test_tail_whenLifted_keepsBothEdgesMeetingAtTheTip(lift: Double) {
        // Arrange / Act
        let tail = UnicornDrawing.Tail.tress(lift: lift)

        // Assert
        #expect(tail.inner.last == tail.outer.last && tail.inner.count == tail.outer.count)
    }

    /// Each stripe covers what is left of the lock, so the later ones are narrower and no gap shows.
    @Test func test_stripe_whenStartingFurtherOut_coversLess() {
        // Arrange
        let lock = Tress(
            inner: [.zero, CGPoint(x: 0, y: 1), CGPoint(x: 0, y: 2), CGPoint(x: 0.5, y: 3)],
            outer: [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2), CGPoint(x: 0.5, y: 3)]
        )

        // Act
        let widths = [0.0, 0.5].map { lock.stripe(from: $0).boundingRect.width }

        // Assert
        #expect(widths[1] < widths[0])
    }

    /// A lock without points is drawn as nothing rather than crashing.
    @Test func test_stripe_whenLockIsEmpty_isEmpty() {
        // Arrange
        let lock = Tress(inner: [], outer: [])

        // Act
        let stripe = lock.stripe(from: 0)

        // Assert
        #expect(stripe.isEmpty)
    }

    // MARK: - Helpers

    private static func hue(of color: Color) -> Double {
        let resolved = color.resolve(in: EnvironmentValues())
        let (r, g, b) = (Double(resolved.red), Double(resolved.green), Double(resolved.blue))
        let high = max(r, g, b)
        let spread = high - min(r, g, b)
        guard spread > 0 else { return 0 }
        let sector = high == r ? (g - b) / spread : high == g ? 2 + (b - r) / spread : 4 + (r - g) / spread
        return (sector < 0 ? sector + 6 : sector) / 6
    }

    /// Relative luminance, from the colour's linear components.
    private static func luminance(of color: Color) -> Float {
        let resolved = color.resolve(in: EnvironmentValues())
        return 0.2126 * resolved.linearRed + 0.7152 * resolved.linearGreen + 0.0722 * resolved.linearBlue
    }
}
