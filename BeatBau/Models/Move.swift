import AvatarKit
import Foundation

enum MoveID: String, Codable, CaseIterable, Sendable {
    case clap
    case jump
    case spin
    case stomp
    case wave
    case sway
    case stepTouch
    case shake
}

/// A dance move: a picture for the card and two keyframes.
/// The character hits `poseB` on the beat and relaxes back to `poseA` on the off-beat.
struct Move: Equatable, Identifiable, Sendable {
    let id: MoveID
    let emoji: String
    let poseA: Pose
    let poseB: Pose
}

enum MoveLibrary {
    static let all: [Move] = MoveID.allCases.map(move(for:))

    static func move(for id: MoveID) -> Move {
        switch id {
        case .clap:
            let open = Limb(upper: 70, lower: 60)
            let together = Limb(upper: 20, lower: 230)
            return Move(
                id: id,
                emoji: "👏",
                poseA: Pose(leftArm: open, rightArm: open),
                poseB: Pose(leftArm: together, rightArm: together)
            )
        case .jump:
            let crouchArm = Limb(upper: 25, lower: 30)
            let crouchLeg = Limb(upper: 40, lower: -80)
            let highArm = Limb(upper: 155, lower: 10)
            let straightLeg = Limb(upper: 10, lower: 0)
            return Move(
                id: id,
                emoji: "🐸",
                poseA: Pose(leftArm: crouchArm, rightArm: crouchArm, leftLeg: crouchLeg, rightLeg: crouchLeg),
                poseB: Pose(leftArm: highArm, rightArm: highArm, leftLeg: straightLeg, rightLeg: straightLeg, lift: 0.13)
            )
        case .spin:
            let lowArm = Limb(upper: 60, lower: 20)
            let wideArm = Limb(upper: 120, lower: 30)
            return Move(
                id: id,
                emoji: "🌀",
                poseA: Pose(leftArm: lowArm, rightArm: lowArm),
                poseB: Pose(leftArm: wideArm, rightArm: wideArm, lift: 0.02, spin: 360)
            )
        case .stomp:
            let fistUp = Limb(upper: 45, lower: 100)
            let fistDown = Limb(upper: 35, lower: 70)
            let raisedLeg = Limb(upper: 55, lower: -100)
            let plantedLeg = Limb(upper: 22, lower: -30)
            return Move(
                id: id,
                emoji: "🦶",
                poseA: Pose(leftArm: fistUp, rightArm: fistUp, leftLeg: raisedLeg, tilt: -4),
                poseB: Pose(leftArm: fistDown, rightArm: fistDown, leftLeg: plantedLeg, rightLeg: plantedLeg, tilt: 3)
            )
        case .wave:
            return Move(
                id: id,
                emoji: "👋",
                poseA: Pose(leftArm: Limb(upper: 140, lower: -25)),
                poseB: Pose(leftArm: Limb(upper: 140, lower: 45), tilt: 3)
            )
        case .sway:
            let highArm = Limb(upper: 165, lower: 10)
            let lowArm = Limb(upper: 135, lower: 10)
            return Move(
                id: id,
                emoji: "🌴",
                poseA: Pose(leftArm: highArm, rightArm: lowArm, tilt: -10, sway: -0.05),
                poseB: Pose(leftArm: lowArm, rightArm: highArm, tilt: 10, sway: 0.05)
            )
        case .stepTouch:
            let lowArm = Limb(upper: 30, lower: 40)
            let swingArm = Limb(upper: 55, lower: 70)
            return Move(
                id: id,
                emoji: "👟",
                poseA: Pose(leftArm: lowArm, rightArm: lowArm, sway: -0.05),
                poseB: Pose(
                    leftArm: swingArm,
                    rightArm: swingArm,
                    leftLeg: Limb(upper: 32, lower: 0),
                    rightLeg: Limb(upper: 4, lower: 0),
                    tilt: 3,
                    sway: 0.05
                )
            )
        case .shake:
            let bentLeg = Limb(upper: 20, lower: -25)
            let handsA = Limb(upper: 100, lower: 80)
            let handsB = Limb(upper: 80, lower: 100)
            return Move(
                id: id,
                emoji: "🫨",
                poseA: Pose(leftArm: handsA, rightArm: handsB, leftLeg: bentLeg, rightLeg: bentLeg, tilt: -7, sway: -0.025),
                poseB: Pose(leftArm: handsB, rightArm: handsA, leftLeg: bentLeg, rightLeg: bentLeg, tilt: 7, sway: 0.025)
            )
        }
    }
}
