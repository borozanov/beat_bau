import Foundation

/// Angles of one two-segment limb (arm or leg), in degrees.
///
/// `upper` is measured from "hanging straight down": 0 points down, 90 points
/// sideways away from the body, 180 points straight up.
/// `lower` is the bend of the second segment relative to the first, in the same direction.
/// `forward` turns the whole limb's swing towards the front of the body: 0 swings it out to the
/// side (as above), 90 swings it forward, so `upper: 90` points straight ahead (F13). Facing the
/// viewer, a forward reach is hidden; a turn shows it (`HumanoidSkeleton.turned(by:)`).
struct Limb: Equatable, Sendable {
    var upper: Double
    var lower: Double
    var forward: Double

    init(upper: Double, lower: Double, forward: Double = 0) {
        self.upper = upper
        self.lower = lower
        self.forward = forward
    }

    static let restingArm = Limb(upper: 18, lower: 12)
    static let restingLeg = Limb(upper: 8, lower: 0)
}

/// One keyframe of the humanoid rig. Left and right are the character's own sides;
/// the character faces the viewer, so its left is on the right of the screen.
struct Pose: Equatable, Sendable {
    var leftArm: Limb
    var rightArm: Limb
    var leftLeg: Limb
    var rightLeg: Limb
    /// Lean of the upper body in degrees; positive leans towards the character's left.
    var tilt: Double
    /// Sideways shift as a fraction of the figure height; positive moves towards the character's left.
    var sway: Double
    /// Height above the ground as a fraction of the figure height.
    var lift: Double
    /// Rotation about the vertical axis in degrees.
    var spin: Double
    /// How strongly the swirl of streaks circles the dancer, 0 (none) to 1: a spin's "whee!".
    var swirl: Double

    init(
        leftArm: Limb = .restingArm,
        rightArm: Limb = .restingArm,
        leftLeg: Limb = .restingLeg,
        rightLeg: Limb = .restingLeg,
        tilt: Double = 0,
        sway: Double = 0,
        lift: Double = 0,
        spin: Double = 0,
        swirl: Double = 0
    ) {
        self.leftArm = leftArm
        self.rightArm = rightArm
        self.leftLeg = leftLeg
        self.rightLeg = rightLeg
        self.tilt = tilt
        self.sway = sway
        self.lift = lift
        self.spin = spin
        self.swirl = swirl
    }

    static let neutral = Pose()

    /// This pose, with its spin moved to the equivalent angle (mod 360°) nearest `previousSpin`,
    /// so moving into it turns the short way and never unwinds a whole turn: a dancer turned to
    /// the side turns straight back. Exactly half a turn goes forward, so the spin move (half a
    /// turn every half-beat) keeps turning the same way. Equal angles give no turn at all.
    func shortestTurn(after previousSpin: Double) -> Pose {
        let fullTurn = 360.0
        let halfTurn = fullTurn / 2
        let tolerance = 1e-9
        var ahead = (spin - previousSpin).truncatingRemainder(dividingBy: fullTurn)
        if ahead < 0 {
            ahead += fullTurn
        }
        var copy = self
        copy.spin = previousSpin + (ahead > halfTurn + tolerance ? ahead - fullTurn : ahead)
        return copy
    }

    /// The same pose performed to the other side: limbs swap and the lean and sway flip. The
    /// way the dancer faces stays, so a dancer turned to the side swaps its arms without swinging
    /// round (F13); the spin move turns forward either way (`shortestTurn(after:)`).
    func mirrored() -> Pose {
        Pose(
            leftArm: rightArm,
            rightArm: leftArm,
            leftLeg: rightLeg,
            rightLeg: leftLeg,
            tilt: -tilt,
            sway: -sway,
            lift: lift,
            spin: spin,
            swirl: swirl
        )
    }
}

// MARK: - Arithmetic used to interpolate between poses

extension Limb: AdditiveArithmetic {
    static let zero = Limb(upper: 0, lower: 0, forward: 0)

    static func + (lhs: Limb, rhs: Limb) -> Limb {
        Limb(upper: lhs.upper + rhs.upper, lower: lhs.lower + rhs.lower, forward: lhs.forward + rhs.forward)
    }

    static func - (lhs: Limb, rhs: Limb) -> Limb {
        Limb(upper: lhs.upper - rhs.upper, lower: lhs.lower - rhs.lower, forward: lhs.forward - rhs.forward)
    }

    func scaled(by factor: Double) -> Limb {
        Limb(upper: upper * factor, lower: lower * factor, forward: forward * factor)
    }

    var magnitudeSquared: Double {
        upper * upper + lower * lower + forward * forward
    }
}

extension Pose: AdditiveArithmetic {
    static let zero = Pose(leftArm: .zero, rightArm: .zero, leftLeg: .zero, rightLeg: .zero)

    static func + (lhs: Pose, rhs: Pose) -> Pose {
        Pose(
            leftArm: lhs.leftArm + rhs.leftArm,
            rightArm: lhs.rightArm + rhs.rightArm,
            leftLeg: lhs.leftLeg + rhs.leftLeg,
            rightLeg: lhs.rightLeg + rhs.rightLeg,
            tilt: lhs.tilt + rhs.tilt,
            sway: lhs.sway + rhs.sway,
            lift: lhs.lift + rhs.lift,
            spin: lhs.spin + rhs.spin,
            swirl: lhs.swirl + rhs.swirl
        )
    }

    static func - (lhs: Pose, rhs: Pose) -> Pose {
        lhs + rhs.scaled(by: -1)
    }

    func scaled(by factor: Double) -> Pose {
        Pose(
            leftArm: leftArm.scaled(by: factor),
            rightArm: rightArm.scaled(by: factor),
            leftLeg: leftLeg.scaled(by: factor),
            rightLeg: rightLeg.scaled(by: factor),
            tilt: tilt * factor,
            sway: sway * factor,
            lift: lift * factor,
            spin: spin * factor,
            swirl: swirl * factor
        )
    }

    var magnitudeSquared: Double {
        leftArm.magnitudeSquared + rightArm.magnitudeSquared
            + leftLeg.magnitudeSquared + rightLeg.magnitudeSquared
            + tilt * tilt + sway * sway + lift * lift + spin * spin + swirl * swirl
    }
}
