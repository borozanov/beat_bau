import Foundation

/// The dance style every avatar shares for now: Bau, the boy and the girl dance each core move
/// the same way. An avatar can get a motion set of its own later, for its own style or special
/// moves (docs/ARCHITECTURE.md §4.5).
extension MotionSet {
    static let standard = StandardMoves.set
}

/// Kept calm for children: each move goes all the way out on the beat but only partly back on
/// the off-beat, so a card is one clear action per beat rather than two (I-016).
private enum StandardMoves {
    static let set = MotionSet(animations: [
        .clap: clap,
        .jump: jump,
        .spin: spin,
        .stomp: stomp,
        .wave: wave,
        .sway: sway,
        .stepTouch: stepTouch,
        .shake: shake,
    ], secondCounts: [
        .jump: jumpLanding,
        .spin: spinSecondHalf,
    ])

    /// How far the off-beat goes back towards a move's full "away" pose: 0 stays on the
    /// beat's pose, 1 goes all the way.
    private static let offBeatReturn = 0.45

    /// The off-beat pose: `offBeatReturn` of the way from the beat's pose towards `away`.
    private static func partlyBack(from onBeat: Pose, toward away: Pose) -> Pose {
        onBeat + (away - onBeat).scaled(by: offBeatReturn)
    }

    /// Hand-tuned rather than `partlyBack`: halfway between "together" and wide open, the
    /// forearm folds up along the upper arm and the hand hides at the shoulder (I-018). Open,
    /// the hands are up and out to the sides, clear of the body.
    private static let clap: MoveAnimation = {
        let open = Limb(upper: 30, lower: 110)
        let together = Limb(upper: 20, lower: 230)
        return MoveAnimation(
            offBeat: Pose(leftArm: open, rightArm: open),
            onBeat: Pose(leftArm: together, rightArm: together),
            style: .accent
        )
    }()

    /// Hand-tuned rather than `partlyBack`: the dancer must land (lift 0) between jumps.
    /// A long card (F20): up on its first count, the landing (`jumpLanding`) on its second.
    private static let jump: MoveAnimation = {
        let readyArm = Limb(upper: 90, lower: 25)
        let softKnee = Limb(upper: 25, lower: -45)
        let highArm = Limb(upper: 155, lower: 10)
        let straightLeg = Limb(upper: 10, lower: 0)
        return MoveAnimation(
            offBeat: Pose(leftArm: readyArm, rightArm: readyArm, leftLeg: softKnee, rightLeg: softKnee),
            onBeat: Pose(leftArm: highArm, rightArm: highArm, leftLeg: straightLeg, rightLeg: straightLeg, lift: 0.13),
            style: .accent
        )
    }()

    /// The long jump's second count (F20): a "ta-da" landing on the beat, knees bent and arms
    /// out wide, then standing up on the off-beat, ready for the next card.
    private static let jumpLanding: MoveAnimation = {
        let taDaArm = Limb(upper: 125, lower: 10)
        let landingKnee = Limb(upper: 32, lower: -60)
        let standingArm = Limb(upper: 60, lower: 15)
        let standingLeg = Limb(upper: 10, lower: -8)
        return MoveAnimation(
            offBeat: Pose(leftArm: standingArm, rightArm: standingArm, leftLeg: standingLeg, rightLeg: standingLeg),
            onBeat: Pose(leftArm: taDaArm, rightArm: taDaArm, leftLeg: landingKnee, rightLeg: landingKnee),
            style: .accent
        )
    }()

    /// One full turn over the long card's two counts (F20), always the same way, a quarter turn
    /// at a time: side on by the first beat, facing away by its off-beat, the other side on by
    /// the second beat, the front again by its off-beat. A quarter turn is never more than half
    /// a turn ahead, so `Pose.shortestTurn(after:)` keeps every step going forward. Hand-tuned:
    /// the turn itself must stay whole. The swirl stays on through all four keyframes, so it
    /// fades in and out only at the move's edges.
    private static let spin = spinQuarterTurns(onBeat: 90, offBeat: 180)
    private static let spinSecondHalf = spinQuarterTurns(onBeat: 270, offBeat: 360)

    private static func spinQuarterTurns(onBeat onBeatTurn: Double, offBeat offBeatTurn: Double) -> MoveAnimation {
        let restingWideArm = Limb(upper: 95, lower: 25)
        let wideArm = Limb(upper: 120, lower: 30)
        return MoveAnimation(
            offBeat: Pose(leftArm: restingWideArm, rightArm: restingWideArm, spin: offBeatTurn, swirl: 1),
            onBeat: Pose(leftArm: wideArm, rightArm: wideArm, lift: 0.02, spin: onBeatTurn, swirl: 1),
            style: .flowing
        )
    }

    /// A stamp that finishes in its own count (I-027): on the beat one foot comes up, knee high,
    /// fists up, the body over the standing leg; early in the off-beat it stamps down, fists down,
    /// the body leaning over it, and holds. So it reads next to any move, not only next to another
    /// stomp. The next stomp is danced on the other side (F1): one foot, then the other.
    /// Hand-tuned rather than `partlyBack`: the foot goes all the way up and all the way down, or
    /// the stomp doesn't read.
    private static let stomp: MoveAnimation = {
        let fistUp = Limb(upper: 45, lower: 100)
        let fistDown = Limb(upper: 35, lower: 70)
        let raisedLeg = Limb(upper: 55, lower: -100)
        let plantedLeg = Limb(upper: 22, lower: -30)
        return MoveAnimation(
            offBeat: Pose(leftArm: fistDown, rightArm: fistDown, leftLeg: plantedLeg, rightLeg: plantedLeg, tilt: 3),
            onBeat: Pose(leftArm: fistUp, rightArm: fistUp, leftLeg: raisedLeg, rightLeg: plantedLeg, tilt: -3),
            style: .stamp
        )
    }()

    /// One hand waves; on the next count the other one does (F1). The waving arm stays low
    /// enough that swapping hands keeps within the calm limit (I-016).
    private static let wave: MoveAnimation = {
        let onBeat = Pose(leftArm: Limb(upper: 135, lower: 45), tilt: 3)
        return MoveAnimation(
            offBeat: partlyBack(from: onBeat, toward: Pose(leftArm: Limb(upper: 135, lower: -25))),
            onBeat: onBeat,
            style: .flowing
        )
    }()

    /// How far the sway leans its upper body, in degrees: far enough to read as a lean to the side
    /// from across the room (I-033; it was 10°).
    static let swayLean = 20.0

    /// How far the sway shifts the body sideways, as a fraction of the figure height, so the hips
    /// follow the lean (I-033; it was 0.05).
    static let swayShift = 0.08

    private static let sway: MoveAnimation = {
        let highArm = Limb(upper: 165, lower: 10)
        let lowArm = Limb(upper: 135, lower: 10)
        let onBeat = Pose(leftArm: lowArm, rightArm: highArm, tilt: swayLean, sway: swayShift)
        let away = Pose(leftArm: highArm, rightArm: lowArm, tilt: -swayLean, sway: -swayShift)
        return MoveAnimation(
            offBeat: partlyBack(from: onBeat, toward: away),
            onBeat: onBeat,
            style: .flowing
        )
    }()

    private static let stepTouch: MoveAnimation = {
        let lowArm = Limb(upper: 30, lower: 40)
        let swingArm = Limb(upper: 55, lower: 70)
        let onBeat = Pose(
            leftArm: swingArm,
            rightArm: swingArm,
            leftLeg: Limb(upper: 32, lower: 0),
            rightLeg: Limb(upper: 4, lower: 0),
            tilt: 3,
            sway: 0.05
        )
        return MoveAnimation(
            offBeat: partlyBack(from: onBeat, toward: Pose(leftArm: lowArm, rightArm: lowArm, sway: -0.05)),
            onBeat: onBeat,
            style: .flowing
        )
    }()

    private static let shake: MoveAnimation = {
        let bentLeg = Limb(upper: 20, lower: -25)
        let handsA = Limb(upper: 100, lower: 80)
        let handsB = Limb(upper: 80, lower: 100)
        let onBeat = Pose(leftArm: handsB, rightArm: handsA, leftLeg: bentLeg, rightLeg: bentLeg, tilt: 7, sway: 0.025)
        let away = Pose(leftArm: handsA, rightArm: handsB, leftLeg: bentLeg, rightLeg: bentLeg, tilt: -7, sway: -0.025)
        return MoveAnimation(
            offBeat: partlyBack(from: onBeat, toward: away),
            onBeat: onBeat,
            style: .accent
        )
    }()
}
