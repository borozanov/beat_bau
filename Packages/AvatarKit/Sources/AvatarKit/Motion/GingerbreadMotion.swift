import Foundation

/// The gingerbread man dances every standard move like everyone else, plus his own Cookie Hop (F25).
extension MotionSet {
    static let gingerbread = MotionSet.standard.adding(
        [.cookieHop: GingerbreadMoves.cookieHop],
        secondCounts: [.cookieHop: GingerbreadMoves.cookieHopOtherWay]
    )
}

private enum GingerbreadMoves {
    /// How far the whole biscuit tips over on the beat, in degrees.
    static let tip = 16.0

    /// How far each leg stands out from straight down when he is upright. The same as `tip`, so
    /// tipped over, the leg he hops on points straight down.
    static let legSpread = 16.0

    /// How far he shifts over the foot he tips onto, as a fraction of the figure height.
    static let shift = 0.04

    /// How high he hops, as a fraction of the figure height: a little hop, under half the jump's.
    static let hop = 0.05

    /// Hand-tuned, seen from the front (F25): stiff as a biscuit. The arms stick straight out and
    /// no elbow or knee bends. On the beat the whole of him tips over one foot in one piece with a
    /// little hop, legs and all: the rig tilts only the upper body, so the legs turn by the same
    /// angle. On the off-beat he is back on both feet, upright. The card lasts two counts, like the
    /// jump that stands in for it: over one foot, then over the other (`cookieHopOtherWay`).
    /// No other card holds its arms level on the beat, and no knee comes up, so it looks like neither the
    /// waddle nor the stomp. An accent, so the hop bursts out on the beat.
    static let cookieHop: MoveAnimation = {
        let stiffArm = Limb(upper: 90, lower: 0)
        let standingLeg = Limb(upper: legSpread, lower: 0)
        return MoveAnimation(
            offBeat: Pose(leftArm: stiffArm, rightArm: stiffArm, leftLeg: standingLeg, rightLeg: standingLeg),
            onBeat: Pose(
                leftArm: stiffArm,
                rightArm: stiffArm,
                leftLeg: Limb(upper: legSpread - tip, lower: 0),
                rightLeg: Limb(upper: legSpread + tip, lower: 0),
                tilt: tip,
                sway: shift,
                lift: hop
            ),
            style: .accent
        )
    }()

    /// The card's second count: the same hop over the other foot.
    static let cookieHopOtherWay = cookieHop.mirrored()
}
