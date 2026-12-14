import Foundation

/// The robot dances every standard move like everyone else, plus its own robot dance.
extension MotionSet {
    static let robot = MotionSet(
        animations: MotionSet.standard.animations.merging([.robotDance: RobotMoves.robotDance]) { standard, _ in standard }
    )
}

private enum RobotMoves {
    /// How far the robot turns to the side for its dance: most of the way, so its forward arms
    /// show, but not all the way, so its screen face stays in view.
    static let facing = 60.0

    /// On the beat the upper arms open out a little from straight ahead (90 is straight ahead,
    /// 0 out to the side), so a raised hand rises beside the screen face, not over it.
    static let beatReach = 50.0

    /// Hand-tuned, seen from the side (F13): the robot turns `facing`, and off the beat both arms
    /// stick straight out in front. On the beat the upper arms open out a little (`beatReach`), one
    /// forearm points up and the other down, bent at right angles at the elbows, with a small lean.
    /// The card lasts two counts (F20) with the same forearms; the next robot dance swaps them and
    /// it keeps facing the same way (F1). Stiff legs.
    /// Mechanical, so it snaps from pose to pose and holds.
    static let robotDance: MoveAnimation = {
        let stiffLeg = Limb(upper: 14, lower: 0)
        let straightAhead = Limb(upper: 90, lower: 0, forward: 90)
        return MoveAnimation(
            offBeat: Pose(leftArm: straightAhead, rightArm: straightAhead, leftLeg: stiffLeg, rightLeg: stiffLeg, spin: facing),
            onBeat: Pose(
                leftArm: Limb(upper: 90, lower: 90, forward: beatReach),
                rightArm: Limb(upper: 90, lower: -90, forward: beatReach),
                leftLeg: stiffLeg,
                rightLeg: stiffLeg,
                tilt: 6,
                spin: facing
            ),
            style: .mechanical
        )
    }()
}
