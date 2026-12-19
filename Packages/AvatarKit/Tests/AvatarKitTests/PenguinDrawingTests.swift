import SwiftUI
import Testing
@testable import AvatarKit

/// The penguin's shape (F15, I-038): stiff flippers that never bend at an elbow, short legs that
/// start inside the body, a body that covers the shoulders, and the colour of the flippers' edge.
/// Points are tested with `CGPath.contains`: SwiftUI's `Path.contains` misses points well inside
/// a shape this small (figure units, about 0.5 across).
struct PenguinDrawingTests {
    private static let armSegment = HumanoidSkeleton.Proportion.armSegment

    private static var look: PenguinLook? {
        if case let .penguin(look) = AvatarDefinition.penguin.figure {
            return look
        }
        return nil
    }

    /// The penguin's moves that tilt it, lift a knee or reach out, beside standing still.
    private static let poses: [MoveID] = [.waddle, .stomp, .stepTouch, .jump, .sway]

    private static func pose(of move: MoveID) throws -> Pose {
        try #require(MotionSet.penguin.animation(for: move)).onBeat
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

    // MARK: - Flippers

    /// A hanging arm's flipper covers it from the shoulder past the elbow.
    @Test func test_flipper_whenArmHangsDown_coversTheShoulderAndTheElbow() {
        // Arrange
        let arm = Self.straightArm(pointing: CGPoint(x: 0, y: 1))

        // Act
        let flipper = PenguinDrawing.flipper(along: arm)

        // Assert
        #expect(flipper.cgPath.contains(arm.root) && flipper.cgPath.contains(arm.joint))
    }

    /// A flipper is shorter than the arm it stands for: it ends short of the hand.
    @Test func test_flipper_whenArmIsStraight_endsShortOfTheHand() {
        // Arrange
        let arm = Self.straightArm(pointing: CGPoint(x: 0, y: 1))

        // Act
        let flipper = PenguinDrawing.flipper(along: arm)

        // Assert
        #expect(!flipper.cgPath.contains(arm.tip))
    }

    /// A bent arm gives a stiff flipper pointing from the shoulder towards the hand.
    @Test func test_flipper_whenArmIsBent_pointsFromTheShoulderTowardsTheHand() {
        // Arrange
        let arm = Self.bentArm
        let towardsHand = Sketch.point(0.6, from: arm.root, to: arm.tip)

        // Act
        let flipper = PenguinDrawing.flipper(along: arm)

        // Assert
        #expect(flipper.cgPath.contains(towardsHand))
    }

    /// A stiff flipper doesn't bend where the arm bends: an elbow out to the side stays outside it.
    @Test func test_flipper_whenArmIsBent_leavesTheElbowOut() {
        // Arrange
        let arm = Self.bentArm

        // Act
        let flipper = PenguinDrawing.flipper(along: arm)

        // Assert
        #expect(!flipper.cgPath.contains(arm.joint))
    }

    /// However the arm bends, the flipper is as long: a bent arm whose hand hangs below the
    /// shoulder gives the same flipper as a straight one.
    @Test func test_flipper_whenArmBends_isAsLongAsWhenStraight() {
        // Arrange
        let straight = Self.straightArm(pointing: CGPoint(x: 0, y: 1))
        let bent = HumanoidSkeleton.LimbPoints(
            root: .zero,
            joint: CGPoint(x: Self.armSegment * 0.6, y: Self.armSegment * 0.8),
            tip: CGPoint(x: 0, y: Self.armSegment * 1.6)
        )

        // Act
        let straightReach = PenguinDrawing.flipper(along: straight).boundingRect.maxY
        let bentReach = PenguinDrawing.flipper(along: bent).boundingRect.maxY

        // Assert
        #expect(abs(straightReach - bentReach) < 1e-9)
    }

    /// Turned side on, an arm can point straight at the viewer and the hand lands on the shoulder:
    /// the flipper still has a finite outline round its shoulder, never a broken one.
    @Test(arguments: [false, true])
    func test_flipper_whenHandIsAtTheShoulder_staysFiniteRoundTheShoulder(wholeArm: Bool) {
        // Arrange
        let root = CGPoint(x: 0.1, y: -0.5)
        let joint = wholeArm ? root : CGPoint(x: 0.1, y: -0.5 + Self.armSegment)
        let arm = HumanoidSkeleton.LimbPoints(root: root, joint: joint, tip: root)

        // Act
        let bounds = PenguinDrawing.flipper(along: arm).boundingRect

        // Assert
        #expect(!bounds.isNull && bounds.width.isFinite && bounds.height.isFinite && bounds.contains(root))
    }

    // MARK: - Body and legs

    /// The flippers grow out of the body: the shoulders are inside it, so no person's shoulders
    /// stick out above the flippers.
    @Test func test_bodyOutline_whenStanding_coversTheShoulders() {
        // Arrange
        let skeleton = HumanoidSkeleton(pose: .neutral)

        // Act
        let shoulders = [skeleton.leftArm.root, skeleton.rightArm.root].map { Self.inBodyFrame($0, of: skeleton) }

        // Assert
        #expect(shoulders.allSatisfy { PenguinDrawing.bodyOutline.cgPath.contains($0) })
    }

    /// A leg starts inside the body, so its top never shows, whatever the penguin dances.
    @Test(arguments: [nil] + poses)
    func test_legTop_whenDancing_isInsideTheBody(move: MoveID?) throws {
        // Arrange
        let skeleton = try HumanoidSkeleton(pose: move.map(Self.pose(of:)) ?? .neutral)

        // Act
        let tops = [skeleton.leftLeg, skeleton.rightLeg].map { Self.inBodyFrame(PenguinDrawing.legTop(of: $0), of: skeleton) }

        // Assert
        #expect(tops.allSatisfy { PenguinDrawing.bodyOutline.cgPath.contains($0) })
    }

    /// Standing, the ankles are below the body, so short legs show between it and the feet.
    @Test func test_legs_whenStanding_showBelowTheBody() {
        // Arrange
        let skeleton = HumanoidSkeleton(pose: .neutral)
        let bodyBottom = PenguinDrawing.bodyOutline.boundingRect.maxY

        // Act
        let ankles = [skeleton.leftLeg.tip, skeleton.rightLeg.tip].map { Self.inBodyFrame($0, of: skeleton) }

        // Assert
        #expect(ankles.allSatisfy { $0.y > bodyBottom })
    }

    // MARK: - Helpers

    /// An arm of two straight segments from the origin.
    private static func straightArm(pointing direction: CGPoint) -> HumanoidSkeleton.LimbPoints {
        HumanoidSkeleton.LimbPoints(
            root: .zero,
            joint: CGPoint(x: direction.x * armSegment, y: direction.y * armSegment),
            tip: CGPoint(x: direction.x * 2 * armSegment, y: direction.y * 2 * armSegment)
        )
    }

    /// An arm out to the side with its forearm hanging down: the hand diagonally below.
    private static var bentArm: HumanoidSkeleton.LimbPoints {
        HumanoidSkeleton.LimbPoints(
            root: .zero,
            joint: CGPoint(x: armSegment, y: 0),
            tip: CGPoint(x: armSegment, y: armSegment)
        )
    }

    /// A point in the body's frame: origin at the hip, upright however the body leans. The body's
    /// up is from the hip to the head.
    private static func inBodyFrame(_ point: CGPoint, of skeleton: HumanoidSkeleton) -> CGPoint {
        let toHead = CGPoint(x: skeleton.head.x - skeleton.hip.x, y: skeleton.head.y - skeleton.hip.y)
        let length = (toHead.x * toHead.x + toHead.y * toHead.y).squareRoot()
        let up = CGPoint(x: toHead.x / length, y: toHead.y / length)
        let across = CGPoint(x: -up.y, y: up.x)
        let offset = CGPoint(x: point.x - skeleton.hip.x, y: point.y - skeleton.hip.y)
        return CGPoint(
            x: offset.x * across.x + offset.y * across.y,
            y: -(offset.x * up.x + offset.y * up.y)
        )
    }

    /// Relative luminance, from the colour's linear components.
    private static func luminance(of color: Color) -> Float {
        let resolved = color.resolve(in: EnvironmentValues())
        return 0.2126 * resolved.linearRed + 0.7152 * resolved.linearGreen + 0.0722 * resolved.linearBlue
    }
}
