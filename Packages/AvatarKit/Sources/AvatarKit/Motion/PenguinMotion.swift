import Foundation

/// The penguin dances every standard move like everyone else, plus its own waddle (F15).
extension MotionSet {
    static let penguin = MotionSet.standard.adding([.waddle: PenguinMoves.waddle])
}

private enum PenguinMoves {
    /// How far the body leans over the standing foot on the beat, in degrees: a clear rock, but
    /// less than the sway's (20°), whose arms go up instead.
    static let lean = 15.0

    /// How far the body shifts over the standing foot on the beat, as a fraction of the figure
    /// height: less than the sway's (0.08).
    static let shift = 0.05

    /// Hand-tuned, seen from the front (F15; livelier since I-039): the penguin walk every child
    /// knows, danced. On the beat the body leans over one foot and the other comes up a little with
    /// a bent knee, about half as high as a stomp's, and the flipper on the lifted foot's side
    /// flicks out, as if balancing, while the other stays at its side; on the off-beat both feet
    /// are down, the body upright and both flippers tucked at its sides. The next count is danced
    /// on the other side (F1), so card after card it rocks from foot to foot, flicking one flipper,
    /// then the other. The flippers stay straight, and the flick stops short of level even with the
    /// lean (72° plus 15°), so it never looks like arms held out level (F1's planned Airplane).
    /// Flowing, like the sway it falls back to; it faces the viewer, so it reads from the front
    /// (ROADMAP §3.3).
    static let waddle: MoveAnimation = {
        let tuckedFlipper = Limb(upper: 14, lower: 0)
        let standingSideFlipper = Limb(upper: 22, lower: 0)
        let flickedFlipper = Limb(upper: 72, lower: 0)
        let standingLeg = Limb(upper: 2, lower: 0)
        let liftedLeg = Limb(upper: 38, lower: -70)
        return MoveAnimation(
            offBeat: Pose(leftArm: tuckedFlipper, rightArm: tuckedFlipper),
            onBeat: Pose(
                leftArm: standingSideFlipper,
                rightArm: flickedFlipper,
                leftLeg: standingLeg,
                rightLeg: liftedLeg,
                tilt: lean,
                sway: shift
            ),
            style: .flowing
        )
    }()
}
