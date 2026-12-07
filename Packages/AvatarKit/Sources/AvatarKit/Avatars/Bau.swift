import SwiftUI

/// The starter avatar every child owns from the first launch.
extension AvatarDefinition {
    static let bau = AvatarDefinition(
        id: .bau,
        motion: BauMotion.set,
        defaultSkin: BauSkins.sunny,
        otherSkins: [BauSkins.berry, BauSkins.ocean]
    )
}

private enum BauSkins {
    private static let ink = Color(red: 0.20, green: 0.16, blue: 0.30)

    static let sunny = Skin(
        id: .sunny,
        label: localized("skin.sunny"),
        body: Color(red: 1.00, green: 0.72, blue: 0.16),
        limb: Color(red: 0.93, green: 0.55, blue: 0.08),
        ink: ink
    )
    static let berry = Skin(
        id: .berry,
        label: localized("skin.berry"),
        body: Color(red: 0.93, green: 0.36, blue: 0.60),
        limb: Color(red: 0.78, green: 0.24, blue: 0.48),
        ink: ink
    )
    static let ocean = Skin(
        id: .ocean,
        label: localized("skin.ocean"),
        body: Color(red: 0.20, green: 0.62, blue: 0.90),
        limb: Color(red: 0.12, green: 0.46, blue: 0.74),
        ink: ink
    )
}

/// How Bau dances each core move. Bau has no special moves yet.
private enum BauMotion {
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
