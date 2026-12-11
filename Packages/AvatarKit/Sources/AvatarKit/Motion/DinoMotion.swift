import Foundation

/// The dino dances every standard move like everyone else, plus its own roar (F14).
extension MotionSet {
    static let dino = MotionSet(
        animations: MotionSet.standard.animations.merging([.roar: DinoMoves.roar]) { standard, _ in standard }
    )
}

private enum DinoMoves {
    /// How far the dino turns to the side for its roar: like the robot dance, most of the way, so
    /// its forward-reaching arms and its stride show, but not all the way, so its face stays in view.
    static let facing = 60.0

    /// Hand-tuned, seen from the side (F14): a playful "rawr", not a scary one. Its arms are dino
    /// hands, T-rex style, swung forward (`forward: 90`). On the beat they tuck up in front of the
    /// chest and one foot comes up, knee forward. Early in the off-beat that foot stamps down a
    /// step ahead, the other foot is behind, and both clawed hands thrust forward: "rawr!". So the
    /// roar has finished before the next count, next to any move (I-027). The next count is danced
    /// on the other side (F1), so the dino stomps forward, one foot and then the other, always
    /// facing the same way. No lean: a mirrored lean would tip it backwards on every other count.
    /// A stamp, like the stomp it falls back to.
    static let roar: MoveAnimation = {
        // Short T-rex arms: the upper arm hangs forward and down, the forearm points ahead.
        let handsTucked = Limb(upper: 40, lower: 80, forward: 90)
        let clawsForward = Limb(upper: 65, lower: 35, forward: 90)
        let frontLeg = Limb(upper: 35, lower: -45, forward: 90)
        // Straight and back, its foot level with the bent front leg's.
        let backLeg = Limb(upper: -25.6, lower: 0, forward: 90)
        let standingLeg = Limb(upper: 15, lower: -20, forward: 90)
        let kneeUp = Limb(upper: 75, lower: -105, forward: 90)
        return MoveAnimation(
            offBeat: Pose(leftArm: clawsForward, rightArm: clawsForward, leftLeg: backLeg, rightLeg: frontLeg, spin: facing),
            onBeat: Pose(leftArm: handsTucked, rightArm: handsTucked, leftLeg: standingLeg, rightLeg: kneeUp, spin: facing),
            style: .stamp
        )
    }()
}
