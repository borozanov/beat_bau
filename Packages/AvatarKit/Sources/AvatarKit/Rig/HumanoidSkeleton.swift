import CoreGraphics
import Foundation

/// Joint positions for a pose, in "figure units" (1 = the figure's nominal height).
/// The origin is the spot on the ground under the body; x grows to the right of the screen
/// and y grows downwards, so everything above the ground has a negative y.
/// Sideways sway and spin are left to the renderer.
struct HumanoidSkeleton: Equatable {
    struct LimbPoints: Equatable {
        let root: CGPoint
        let joint: CGPoint
        let tip: CGPoint
    }

    enum Proportion {
        static let armSegment = 0.13
        static let legSegment = 0.15
        static let armWidth = 0.07
        static let legWidth = 0.085
        static let handRadius = 0.045
        static let footRadius = 0.052
        static let torsoWidth = 0.24
        static let torsoBottom = 0.10
        static let torsoTop = 0.20
        static let shoulderHalfWidth = 0.10
        static let shoulderHeight = 0.24
        static let hipHalfWidth = 0.065
        static let headHeight = 0.40
        static let headRadius = 0.115
        /// Space the figure needs from the ground to the top of a jump.
        static let totalHeight = 1.0
    }

    let leftArm: LimbPoints
    let rightArm: LimbPoints
    let leftLeg: LimbPoints
    let rightLeg: LimbPoints
    /// Where the legs meet the body. The upper body leans (tilts) around this point.
    let hip: CGPoint
    let torsoBottom: CGPoint
    let torsoTop: CGPoint
    let head: CGPoint

    /// The character faces the viewer, so its left side is drawn on the right of the screen.
    private static let leftSide = 1.0
    private static let rightSide = -1.0

    init(pose: Pose) {
        let tilt = pose.tilt * .pi / 180

        // Legs hang from the hips and are not tilted; the lower foot stands on the ground.
        let leftLegLocal = Self.limb(
            pose.leftLeg, side: Self.leftSide, root: CGPoint(x: Proportion.hipHalfWidth, y: 0),
            segment: Proportion.legSegment, tilt: 0
        )
        let rightLegLocal = Self.limb(
            pose.rightLeg, side: Self.rightSide, root: CGPoint(x: -Proportion.hipHalfWidth, y: 0),
            segment: Proportion.legSegment, tilt: 0
        )
        let lowestFoot = max(leftLegLocal.tip.y, rightLegLocal.tip.y)
        let hip = CGPoint(x: 0, y: -lowestFoot - Proportion.footRadius - pose.lift)
        self.hip = hip

        func upperBody(_ local: CGPoint) -> CGPoint {
            Self.rotate(local, by: tilt).offset(by: hip)
        }

        leftLeg = leftLegLocal.offset(by: hip)
        rightLeg = rightLegLocal.offset(by: hip)
        torsoBottom = upperBody(CGPoint(x: 0, y: -Proportion.torsoBottom))
        torsoTop = upperBody(CGPoint(x: 0, y: -Proportion.torsoTop))
        head = upperBody(CGPoint(x: 0, y: -Proportion.headHeight))
        leftArm = Self.limb(
            pose.leftArm, side: Self.leftSide,
            root: upperBody(CGPoint(x: Proportion.shoulderHalfWidth, y: -Proportion.shoulderHeight)),
            segment: Proportion.armSegment, tilt: tilt
        )
        rightArm = Self.limb(
            pose.rightArm, side: Self.rightSide,
            root: upperBody(CGPoint(x: -Proportion.shoulderHalfWidth, y: -Proportion.shoulderHeight)),
            segment: Proportion.armSegment, tilt: tilt
        )
    }

    private static func limb(_ limb: Limb, side: Double, root: CGPoint, segment: Double, tilt: Double) -> LimbPoints {
        let upperAngle = limb.upper * .pi / 180
        let lowerAngle = (limb.upper + limb.lower) * .pi / 180
        let joint = root.offset(by: rotate(direction(upperAngle, side: side), by: tilt).scaled(by: segment))
        let tip = joint.offset(by: rotate(direction(lowerAngle, side: side), by: tilt).scaled(by: segment))
        return LimbPoints(root: root, joint: joint, tip: tip)
    }

    /// Unit vector for a limb angle: 0 points down, 90 points away from the body, 180 points up.
    private static func direction(_ angle: Double, side: Double) -> CGPoint {
        CGPoint(x: side * sin(angle), y: cos(angle))
    }

    /// Rotates clockwise on screen, so a positive angle leans the top to the right.
    private static func rotate(_ point: CGPoint, by angle: Double) -> CGPoint {
        CGPoint(
            x: point.x * cos(angle) - point.y * sin(angle),
            y: point.x * sin(angle) + point.y * cos(angle)
        )
    }
}

private extension HumanoidSkeleton.LimbPoints {
    func offset(by delta: CGPoint) -> HumanoidSkeleton.LimbPoints {
        HumanoidSkeleton.LimbPoints(root: root.offset(by: delta), joint: joint.offset(by: delta), tip: tip.offset(by: delta))
    }
}

private extension CGPoint {
    func offset(by delta: CGPoint) -> CGPoint {
        CGPoint(x: x + delta.x, y: y + delta.y)
    }

    func scaled(by factor: Double) -> CGPoint {
        CGPoint(x: x * factor, y: y * factor)
    }
}
