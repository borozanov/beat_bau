import SwiftUI
import Testing
@testable import AvatarKit

/// The penguin's shape (F15, I-038): stiff flippers that never bend at an elbow and turn smoothly,
/// never flipping round (I-039), short legs that start inside the body, a body that covers the
/// shoulders, and the colour of the flippers' edge.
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

    /// A straight arm's flipper points along the arm.
    @Test func test_flipperDirection_whenArmIsStraight_pointsAlongTheArm() {
        // Arrange
        let arm = Self.straightArm(pointing: CGPoint(x: 0.6, y: 0.8))

        // Act
        let direction = PenguinDrawing.flipperDirection(along: arm)

        // Assert
        #expect(abs(direction.x - 0.6) < 1e-9 && abs(direction.y - 0.8) < 1e-9)
    }

    /// A bent arm's flipper turns from the upper arm towards the hand, but stops short of pointing
    /// at it (I-039): its angle lies between theirs.
    @Test func test_flipperDirection_whenArmIsBent_liesBetweenTheUpperArmAndTheHand() {
        // Arrange
        let arm = Self.bentArm
        let upperArm = Self.angle(of: CGPoint(x: arm.joint.x - arm.root.x, y: arm.joint.y - arm.root.y))
        let hand = Self.angle(of: CGPoint(x: arm.tip.x - arm.root.x, y: arm.tip.y - arm.root.y))

        // Act
        let flipper = Self.angle(of: PenguinDrawing.flipperDirection(along: arm))

        // Assert
        #expect(flipper > upperArm && flipper < hand)
    }

    /// The clap folds the hand past the shoulder (I-018). Pointing at the hand, the flipper flipped
    /// round there in one frame (I-039); now it turns smoothly all the way from open to together.
    @Test func test_flipperDirection_whenTheClapFoldsTheHandPastTheShoulder_turnsSmoothly() throws {
        // Arrange
        let clap = try #require(MotionSet.penguin.animation(for: .clap))
        let poses = Self.steps(from: clap.offBeat, to: clap.onBeat, count: Self.stepsPerHalfBeat)

        // Act
        let largestTurn = Self.largestFlipperTurn(over: poses)

        // Assert
        #expect(largestTurn < Self.smoothTurnPerStep)
    }

    /// From any of the penguin's keyframes into any other, on either side, no flipper turns
    /// further between two frames than a smooth swing does: it never flips round.
    @Test func test_flipperDirection_whenDancingFromAnyKeyframeIntoAnother_neverFlips() throws {
        // Arrange
        let keyframes = try Self.allKeyframes()

        // Act
        let largestTurn = keyframes.flatMap { from in
            keyframes.map { to in Self.largestFlipperTurn(over: Self.steps(from: from, to: to, count: Self.stepsPerHalfBeat)) }
        }.max() ?? 0

        // Assert
        #expect(largestTurn < Self.largestTurnPerStep)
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

    /// However the arm bends, the flipper is the same paddle, only turned: a bent arm's flipper,
    /// turned to hang straight down, reaches exactly as far as a hanging straight arm's.
    @Test func test_flipper_whenArmBends_isTheSamePaddleTurned() {
        // Arrange
        let straight = Self.straightArm(pointing: CGPoint(x: 0, y: 1))
        let bent = Self.bentArm
        let direction = PenguinDrawing.flipperDirection(along: bent)
        let turnedToHang = CGAffineTransform(rotationAngle: .pi / 2 - atan2(direction.y, direction.x))

        // Act
        let straightReach = PenguinDrawing.flipper(along: straight).boundingRect.maxY
        let bentReach = PenguinDrawing.flipper(along: bent).applying(turnedToHang).boundingRect.maxY

        // Assert
        #expect(abs(straightReach - bentReach) < 1e-6)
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

    /// Frames in half a beat for the turn checks: about 60 frames a second at 100 BPM.
    private static let stepsPerHalfBeat = 18

    /// The clap's widest turn between two frames once smooth. Its forearm turns about 7° a frame;
    /// the flipper, leaning on the upper arm, at most about twice that as the hand passes the
    /// shoulder (14°). Pointing at the hand, it flipped 175°.
    private static let smoothTurnPerStep = 20.0

    /// The widest turn any move may make between two frames: a fast but smooth swing (a jump's
    /// flippers going up); a flip is close to 180°.
    private static let largestTurnPerStep = 45.0

    /// Every keyframe the penguin dances, on both sides, and standing still.
    private static func allKeyframes() throws -> [Pose] {
        let moves = Array(MotionSet.penguin.animations.values)
        let mirrored = moves.map { $0.mirrored() }
        return [.neutral] + (moves + mirrored).flatMap { [$0.offBeat, $0.onBeat] }
    }

    /// The poses between two keyframes, `count` even steps, the last one the destination.
    private static func steps(from start: Pose, to end: Pose, count: Int) -> [Pose] {
        [start] + (1...count).map { step in
            var change = end - start
            change.scale(by: Double(step) / Double(count))
            return start + change
        }
    }

    /// The largest angle, in degrees, either flipper turns between two poses in a row.
    private static func largestFlipperTurn(over poses: [Pose]) -> Double {
        let directions = poses.map { pose -> [CGPoint] in
            let skeleton = HumanoidSkeleton(pose: pose)
            return [skeleton.leftArm, skeleton.rightArm].map { PenguinDrawing.flipperDirection(along: $0) }
        }
        return zip(directions, directions.dropFirst()).flatMap { before, after in
            zip(before, after).map { turn(from: $0, to: $1) }
        }.max() ?? 0
    }

    /// The angle between two unit vectors, in degrees, 0 to 180.
    private static func turn(from a: CGPoint, to b: CGPoint) -> Double {
        let cosine = max(-1, min(1, a.x * b.x + a.y * b.y))
        return acos(cosine) * 180 / .pi
    }

    /// A direction's angle in degrees, from the screen's x axis, y growing downwards.
    private static func angle(of vector: CGPoint) -> Double {
        atan2(vector.y, vector.x) * 180 / .pi
    }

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
