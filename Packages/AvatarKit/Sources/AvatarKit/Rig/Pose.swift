import Foundation

// TRANSITIONAL (AV-1): `Limb` and `Pose` are public only while the app still draws the
// character itself. They become internal in AV-1 step 6, once `AvatarView` renders it.

/// Angles of one two-segment limb (arm or leg), in degrees.
///
/// `upper` is measured from "hanging straight down": 0 points down, 90 points
/// sideways away from the body, 180 points straight up.
/// `lower` is the bend of the second segment relative to the first, in the same direction.
public struct Limb: Equatable, Sendable {
    public var upper: Double
    public var lower: Double

    public init(upper: Double, lower: Double) {
        self.upper = upper
        self.lower = lower
    }

    public static let restingArm = Limb(upper: 18, lower: 12)
    public static let restingLeg = Limb(upper: 8, lower: 0)
}

/// One keyframe of the humanoid rig. Left and right are the character's own sides;
/// the character faces the viewer, so its left is on the right of the screen.
public struct Pose: Equatable, Sendable {
    public var leftArm: Limb
    public var rightArm: Limb
    public var leftLeg: Limb
    public var rightLeg: Limb
    /// Lean of the upper body in degrees; positive leans towards the character's left.
    public var tilt: Double
    /// Sideways shift as a fraction of the figure height; positive moves towards the character's left.
    public var sway: Double
    /// Height above the ground as a fraction of the figure height.
    public var lift: Double
    /// Rotation about the vertical axis in degrees.
    public var spin: Double

    public init(
        leftArm: Limb = .restingArm,
        rightArm: Limb = .restingArm,
        leftLeg: Limb = .restingLeg,
        rightLeg: Limb = .restingLeg,
        tilt: Double = 0,
        sway: Double = 0,
        lift: Double = 0,
        spin: Double = 0
    ) {
        self.leftArm = leftArm
        self.rightArm = rightArm
        self.leftLeg = leftLeg
        self.rightLeg = rightLeg
        self.tilt = tilt
        self.sway = sway
        self.lift = lift
        self.spin = spin
    }

    public static let neutral = Pose()

    /// The same pose performed to the other side: limbs swap and every sideways value flips.
    public func mirrored() -> Pose {
        Pose(
            leftArm: rightArm,
            rightArm: leftArm,
            leftLeg: rightLeg,
            rightLeg: leftLeg,
            tilt: -tilt,
            sway: -sway,
            lift: lift,
            spin: -spin
        )
    }
}

// MARK: - Arithmetic used to interpolate between poses

extension Limb: AdditiveArithmetic {
    public static let zero = Limb(upper: 0, lower: 0)

    public static func + (lhs: Limb, rhs: Limb) -> Limb {
        Limb(upper: lhs.upper + rhs.upper, lower: lhs.lower + rhs.lower)
    }

    public static func - (lhs: Limb, rhs: Limb) -> Limb {
        Limb(upper: lhs.upper - rhs.upper, lower: lhs.lower - rhs.lower)
    }

    public func scaled(by factor: Double) -> Limb {
        Limb(upper: upper * factor, lower: lower * factor)
    }

    public var magnitudeSquared: Double {
        upper * upper + lower * lower
    }
}

extension Pose: AdditiveArithmetic {
    public static let zero = Pose(leftArm: .zero, rightArm: .zero, leftLeg: .zero, rightLeg: .zero)

    public static func + (lhs: Pose, rhs: Pose) -> Pose {
        Pose(
            leftArm: lhs.leftArm + rhs.leftArm,
            rightArm: lhs.rightArm + rhs.rightArm,
            leftLeg: lhs.leftLeg + rhs.leftLeg,
            rightLeg: lhs.rightLeg + rhs.rightLeg,
            tilt: lhs.tilt + rhs.tilt,
            sway: lhs.sway + rhs.sway,
            lift: lhs.lift + rhs.lift,
            spin: lhs.spin + rhs.spin
        )
    }

    public static func - (lhs: Pose, rhs: Pose) -> Pose {
        lhs + rhs.scaled(by: -1)
    }

    public func scaled(by factor: Double) -> Pose {
        Pose(
            leftArm: leftArm.scaled(by: factor),
            rightArm: rightArm.scaled(by: factor),
            leftLeg: leftLeg.scaled(by: factor),
            rightLeg: rightLeg.scaled(by: factor),
            tilt: tilt * factor,
            sway: sway * factor,
            lift: lift * factor,
            spin: spin * factor
        )
    }

    public var magnitudeSquared: Double {
        leftArm.magnitudeSquared + rightArm.magnitudeSquared
            + leftLeg.magnitudeSquared + rightLeg.magnitudeSquared
            + tilt * tilt + sway * sway + lift * lift + spin * spin
    }
}
