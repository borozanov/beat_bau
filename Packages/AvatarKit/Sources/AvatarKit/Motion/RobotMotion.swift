import Foundation

/// The robot dances every standard move like everyone else, plus its own robot dance.
extension MotionSet {
    static let robot = MotionSet(
        animations: MotionSet.standard.animations.merging([.robotDance: RobotMoves.robotDance]) { standard, _ in standard }
    )
}

private enum RobotMoves {
    /// Hand-tuned: on the beat one forearm points up and the other down, bent at right angles at
    /// the elbows, with a small lean; off the beat both arms stick straight out, halfway to the
    /// other side. Stiff legs. Mechanical, so it snaps from pose to pose and holds.
    static let robotDance: MoveAnimation = {
        let stiffLeg = Limb(upper: 14, lower: 0)
        let straightOut = Limb(upper: 90, lower: 0)
        return MoveAnimation(
            offBeat: Pose(leftArm: straightOut, rightArm: straightOut, leftLeg: stiffLeg, rightLeg: stiffLeg),
            onBeat: Pose(
                leftArm: Limb(upper: 90, lower: 90),
                rightArm: Limb(upper: 90, lower: -90),
                leftLeg: stiffLeg,
                rightLeg: stiffLeg,
                tilt: 6
            ),
            style: .mechanical
        )
    }()
}
