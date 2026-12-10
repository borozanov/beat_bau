import Foundation
import Testing
@testable import AvatarKit

/// Arms that reach forward, out of the body's plane, and how a turn shows them (F13).
struct HumanoidSkeletonTests {
    private static let tolerance = 1e-9
    private static let armLength = 2 * HumanoidSkeleton.Proportion.armSegment

    private static let armStraightForward = Limb(upper: 90, lower: 0, forward: 90)

    @Test func test_init_whenArmSwingsOutToTheSide_hasNoDepth() {
        // Arrange / Act
        let arm = HumanoidSkeleton(pose: Pose(leftArm: Limb(upper: 90, lower: 0))).leftArm

        // Assert
        #expect(abs(arm.tipDepth) < Self.tolerance)
    }

    @Test func test_init_whenArmSwungStraightForward_reachesAnArmsLengthInFrontOfTheShoulder() {
        // Arrange / Act
        let arm = HumanoidSkeleton(pose: Pose(leftArm: Self.armStraightForward)).leftArm

        // Assert
        #expect(abs(arm.tipDepth - Self.armLength) < Self.tolerance)
    }

    @Test func test_init_whenArmSwungStraightForward_staysInFrontOfTheShoulder() {
        // Arrange / Act
        let arm = HumanoidSkeleton(pose: Pose(leftArm: Self.armStraightForward)).leftArm

        // Assert: facing the viewer, an arm pointing at them doesn't reach sideways.
        #expect(abs(arm.tip.x - arm.root.x) < Self.tolerance)
    }

    @Test func test_init_whenRightArmSwungForward_reachesForwardLikeTheLeft() {
        // Arrange / Act
        let skeleton = HumanoidSkeleton(pose: Pose(leftArm: Self.armStraightForward, rightArm: Self.armStraightForward))

        // Assert: forward is the same direction for both sides; only sideways mirrors.
        #expect(abs(skeleton.rightArm.tipDepth - skeleton.leftArm.tipDepth) < Self.tolerance)
    }

    /// A leg swung forward (the dino's stomping stride, F14) keeps its depth once it is placed
    /// under the hip, so a turn shows the step forward like an arm's reach.
    @Test func test_init_whenLegSwungForward_keepsItsDepthUnderTheHip() {
        // Arrange
        let legForward = Limb(upper: 30, lower: 0, forward: 90)
        let expectedDepth = 2 * HumanoidSkeleton.Proportion.legSegment * sin(30 * Double.pi / 180)

        // Act
        let leg = HumanoidSkeleton(pose: Pose(leftLeg: legForward)).leftLeg

        // Assert
        #expect(abs(leg.tipDepth - expectedDepth) < Self.tolerance)
    }

    @Test func test_turned_whenSideOnAndArmReachesForward_pointsAcrossTheScreen() {
        // Arrange
        let turn = Turn(spin: 90)
        let skeleton = HumanoidSkeleton(pose: Pose(leftArm: Self.armStraightForward))

        // Act
        let arm = skeleton.turned(by: turn).leftArm
        let reachOnScreen = (arm.tip.x - arm.root.x) * turn.bodyScale

        // Assert: the front of the body has turned to the screen's left.
        #expect(abs(reachOnScreen + Self.armLength) < Self.tolerance)
    }

    @Test func test_turned_whenNothingReachesForward_closesJointsInByTheTurnAndKeepsHeights() {
        // Arrange
        let turn = Turn(spin: 60)
        let skeleton = HumanoidSkeleton(pose: .neutral)

        // Act
        let tip = skeleton.turned(by: turn).leftArm.tip

        // Assert: on screen a joint sits at x·cos(spin).
        #expect(abs(tip.x * turn.bodyScale - skeleton.leftArm.tip.x * 0.5) < Self.tolerance && tip.y == skeleton.leftArm.tip.y)
    }
}
