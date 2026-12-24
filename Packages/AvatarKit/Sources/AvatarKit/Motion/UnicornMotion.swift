import Foundation

/// The unicorn dances every standard move like everyone else, plus its own gallop (F16).
extension MotionSet {
    static let unicorn = MotionSet.standard.adding(
        [.gallop: UnicornMoves.gallop],
        secondCounts: [.gallop: UnicornMoves.gallopOtherLeg]
    )
}

private enum UnicornMoves {
    /// How high it skips, as a fraction of the figure height: clearly off the ground, but lower than
    /// the jump, which goes straight up.
    static let skip = 0.09

    /// How far it leans away from the lifted knee on the beat, in degrees.
    static let lean = 6.0

    /// How far it shifts towards the lifted knee, as a fraction of the figure height.
    static let shift = 0.03

    /// Hand-tuned, seen from the front (F16): a pony prancing (the owner's pick, 2026-12-24, over a
    /// long leap). On the beat it skips off the ground with one knee high, and both front hooves
    /// hang down from raised elbows, the one over the lifted knee higher than the other. On the
    /// off-beat it lands softly on both feet with its hooves low. The card lasts two counts, like the
    /// jump that stands in for it: one knee, then the other (`gallopOtherLeg`).
    /// The stomp lifts a knee too, but stands on the other foot with its fists up; no other card lets
    /// its hands hang from raised elbows. An accent, so the skip bursts out on the beat.
    static let gallop: MoveAnimation = {
        let landingArm = Limb(upper: 50, lower: -40)
        let softKnee = Limb(upper: 22, lower: -38)
        return MoveAnimation(
            offBeat: Pose(leftArm: landingArm, rightArm: landingArm, leftLeg: softKnee, rightLeg: softKnee),
            onBeat: Pose(
                leftArm: Limb(upper: 112, lower: -112),
                rightArm: Limb(upper: 72, lower: -72),
                leftLeg: Limb(upper: 68, lower: -128),
                rightLeg: Limb(upper: 14, lower: 6),
                tilt: -lean,
                sway: shift,
                lift: skip
            ),
            style: .accent
        )
    }()

    /// The card's second count: the same skip with the other knee.
    static let gallopOtherLeg = gallop.mirrored()
}
