import SwiftUI
import Testing
@testable import AvatarKit

/// The penguin's flippers (F15): their outline along the arm, and the colour of their edge.
struct PenguinDrawingTests {
    private static let armSegment = HumanoidSkeleton.Proportion.armSegment

    /// A point on the arm just short of its tip: a point exactly level with two of the outline's
    /// corners is a tie for `Path.contains`, which works in single precision.
    private static func nearTip(of arm: HumanoidSkeleton.LimbPoints) -> CGPoint {
        Sketch.point(0.95, from: arm.joint, to: arm.tip)
    }

    private static var look: PenguinLook? {
        if case let .penguin(look) = AvatarDefinition.penguin.figure {
            return look
        }
        return nil
    }

    /// The thin edge round the flippers only shows where they cross the body if it is darker than
    /// the coat (like the dino's, I-029).
    @Test func test_outline_whenShipped_isDarkerThanTheCoat() throws {
        // Arrange
        let look = try #require(Self.look)

        // Act
        let outline = Self.luminance(of: look.outline)

        // Assert
        #expect(outline < Self.luminance(of: look.coat))
    }

    /// A flipper covers the whole arm, from the shoulder to the tip.
    @Test func test_flipper_whenArmHangsDown_coversTheWholeArm() {
        // Arrange
        let arm = HumanoidSkeleton.LimbPoints(
            root: .zero,
            joint: CGPoint(x: 0, y: Self.armSegment),
            tip: CGPoint(x: 0, y: 2 * Self.armSegment)
        )

        // Act
        let flipper = PenguinDrawing.flipper(along: arm)

        // Assert
        #expect([arm.root, arm.joint, Self.nearTip(of: arm)].allSatisfy { flipper.contains($0) })
    }

    /// A bent arm gives a bent flipper: it still covers the elbow and the tip.
    @Test func test_flipper_whenArmIsBent_coversTheElbowAndTheTip() {
        // Arrange
        let arm = HumanoidSkeleton.LimbPoints(
            root: .zero,
            joint: CGPoint(x: Self.armSegment, y: 0),
            tip: CGPoint(x: Self.armSegment, y: -Self.armSegment)
        )

        // Act
        let flipper = PenguinDrawing.flipper(along: arm)

        // Assert
        #expect(flipper.contains(arm.joint) && flipper.contains(Self.nearTip(of: arm)))
    }

    /// Turned side on, an arm can point straight at the viewer and a segment shrinks to nothing:
    /// the flipper still has a finite outline round its shoulder, never a broken one.
    @Test(arguments: [false, true])
    func test_flipper_whenASegmentHasNoLength_staysFiniteRoundTheShoulder(wholeArm: Bool) {
        // Arrange
        let root = CGPoint(x: 0.1, y: -0.5)
        let joint = wholeArm ? root : CGPoint(x: 0.1, y: -0.5 + Self.armSegment)
        let arm = HumanoidSkeleton.LimbPoints(root: root, joint: joint, tip: joint)

        // Act
        let bounds = PenguinDrawing.flipper(along: arm).boundingRect

        // Assert
        #expect(!bounds.isNull && bounds.width.isFinite && bounds.height.isFinite && bounds.contains(root))
    }

    /// Relative luminance, from the colour's linear components.
    private static func luminance(of color: Color) -> Float {
        let resolved = color.resolve(in: EnvironmentValues())
        return 0.2126 * resolved.linearRed + 0.7152 * resolved.linearGreen + 0.0722 * resolved.linearBlue
    }
}
