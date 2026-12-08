import Foundation

/// The dance style every avatar shares for now: Bau, the boy and the girl dance each core move
/// the same way. An avatar can get a motion set of its own later, for its own style or special
/// moves (docs/ARCHITECTURE.md §4.5).
extension MotionSet {
    static let standard = StandardMoves.set
}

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
    ])

    private static let clap: MoveAnimation = {
        let open = Limb(upper: 70, lower: 60)
        let together = Limb(upper: 20, lower: 230)
        return MoveAnimation(
            offBeat: Pose(leftArm: open, rightArm: open),
            onBeat: Pose(leftArm: together, rightArm: together)
        )
    }()

    private static let jump: MoveAnimation = {
        let crouchArm = Limb(upper: 25, lower: 30)
        let crouchLeg = Limb(upper: 40, lower: -80)
        let highArm = Limb(upper: 155, lower: 10)
        let straightLeg = Limb(upper: 10, lower: 0)
        return MoveAnimation(
            offBeat: Pose(leftArm: crouchArm, rightArm: crouchArm, leftLeg: crouchLeg, rightLeg: crouchLeg),
            onBeat: Pose(leftArm: highArm, rightArm: highArm, leftLeg: straightLeg, rightLeg: straightLeg, lift: 0.13)
        )
    }()

    private static let spin: MoveAnimation = {
        let lowArm = Limb(upper: 60, lower: 20)
        let wideArm = Limb(upper: 120, lower: 30)
        return MoveAnimation(
            offBeat: Pose(leftArm: lowArm, rightArm: lowArm),
            onBeat: Pose(leftArm: wideArm, rightArm: wideArm, lift: 0.02, spin: 360)
        )
    }()

    private static let stomp: MoveAnimation = {
        let fistUp = Limb(upper: 45, lower: 100)
        let fistDown = Limb(upper: 35, lower: 70)
        let raisedLeg = Limb(upper: 55, lower: -100)
        let plantedLeg = Limb(upper: 22, lower: -30)
        return MoveAnimation(
            offBeat: Pose(leftArm: fistUp, rightArm: fistUp, leftLeg: raisedLeg, tilt: -4),
            onBeat: Pose(leftArm: fistDown, rightArm: fistDown, leftLeg: plantedLeg, rightLeg: plantedLeg, tilt: 3)
        )
    }()

    private static let wave = MoveAnimation(
        offBeat: Pose(leftArm: Limb(upper: 140, lower: -25)),
        onBeat: Pose(leftArm: Limb(upper: 140, lower: 45), tilt: 3)
    )

    private static let sway: MoveAnimation = {
        let highArm = Limb(upper: 165, lower: 10)
        let lowArm = Limb(upper: 135, lower: 10)
        return MoveAnimation(
            offBeat: Pose(leftArm: highArm, rightArm: lowArm, tilt: -10, sway: -0.05),
            onBeat: Pose(leftArm: lowArm, rightArm: highArm, tilt: 10, sway: 0.05)
        )
    }()

    private static let stepTouch: MoveAnimation = {
        let lowArm = Limb(upper: 30, lower: 40)
        let swingArm = Limb(upper: 55, lower: 70)
        return MoveAnimation(
            offBeat: Pose(leftArm: lowArm, rightArm: lowArm, sway: -0.05),
            onBeat: Pose(
                leftArm: swingArm,
                rightArm: swingArm,
                leftLeg: Limb(upper: 32, lower: 0),
                rightLeg: Limb(upper: 4, lower: 0),
                tilt: 3,
                sway: 0.05
            )
        )
    }()

    private static let shake: MoveAnimation = {
        let bentLeg = Limb(upper: 20, lower: -25)
        let handsA = Limb(upper: 100, lower: 80)
        let handsB = Limb(upper: 80, lower: 100)
        return MoveAnimation(
            offBeat: Pose(leftArm: handsA, rightArm: handsB, leftLeg: bentLeg, rightLeg: bentLeg, tilt: -7, sway: -0.025),
            onBeat: Pose(leftArm: handsB, rightArm: handsA, leftLeg: bentLeg, rightLeg: bentLeg, tilt: 7, sway: 0.025)
        )
    }()
}
