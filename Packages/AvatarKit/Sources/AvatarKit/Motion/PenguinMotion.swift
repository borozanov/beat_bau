import Foundation

/// The penguin dances every standard move like everyone else, plus its own waddle (F15).
extension MotionSet {
    static let penguin = MotionSet.standard.adding([.waddle: PenguinMoves.waddle])
}

private enum PenguinMoves {
    /// How far the body leans over the standing foot on the beat, in degrees: a clear rock, but
    /// less than the sway's (20°), whose arms go up instead.
    static let lean = 12.0

    /// How far the body shifts over the standing foot on the beat, as a fraction of the figure
    /// height: half the sway's.
    static let shift = 0.04

    /// Hand-tuned, seen from the front (F15): the penguin walk every child knows. The flippers
    /// stay stiff, straight and a little out from its sides, on the beat and off it. On the beat
    /// the body leans over one foot and the other comes up a little with a bent knee, about half
    /// as high as a stomp's; on the off-beat both feet are down and the body upright again. The
    /// next count is danced on the other side (F1), so card after card it rocks from foot to foot.
    /// Flowing, like the sway it falls back to; it faces the viewer, so the rock reads from the
    /// front (ROADMAP §3.3).
    static let waddle: MoveAnimation = {
        let stiffFlipper = Limb(upper: 35, lower: 0)
        let standingLeg = Limb(upper: 2, lower: 0)
        let liftedLeg = Limb(upper: 35, lower: -65)
        return MoveAnimation(
            offBeat: Pose(leftArm: stiffFlipper, rightArm: stiffFlipper),
            onBeat: Pose(
                leftArm: stiffFlipper,
                rightArm: stiffFlipper,
                leftLeg: standingLeg,
                rightLeg: liftedLeg,
                tilt: lean,
                sway: shift
            ),
            style: .flowing
        )
    }()
}
