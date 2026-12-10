import CoreGraphics
import Foundation

/// Joint positions for a pose, in "figure units" (1 = the figure's nominal height).
/// The origin is the spot on the ground under the body; x grows to the right of the screen
/// and y grows downwards, so everything above the ground has a negative y.
/// Sideways sway is left to the renderer; a turn about the vertical axis is `turned(by:)`.
struct HumanoidSkeleton: Equatable {
    /// One limb, facing the viewer. A limb that reaches forward (`Limb.forward`) also has depth:
    /// how far its joint and tip are in front of the body's plane. Its root is on that plane.
    struct LimbPoints: Equatable {
        let root: CGPoint
        let joint: CGPoint
        let tip: CGPoint
        var jointDepth = 0.0
        var tipDepth = 0.0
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

    private init(
        leftArm: LimbPoints, rightArm: LimbPoints, leftLeg: LimbPoints, rightLeg: LimbPoints,
        hip: CGPoint, torsoBottom: CGPoint, torsoTop: CGPoint, head: CGPoint
    ) {
        self.leftArm = leftArm
        self.rightArm = rightArm
        self.leftLeg = leftLeg
        self.rightLeg = rightLeg
        self.hip = hip
        self.torsoBottom = torsoBottom
        self.torsoTop = torsoTop
        self.head = head
    }

    /// The skeleton as a turn about the vertical axis shows it, in the figure's horizontally
    /// scaled drawing (see `Turn`): every joint's distance from the middle line closes in by
    /// `limbSpread`, and a joint in front of the body moves sideways by its depth times
    /// `depthShift`, so an arm reaching forward points across the screen once the dancer turns.
    /// Heights stay.
    func turned(by turn: Turn) -> HumanoidSkeleton {
        func move(_ point: CGPoint, depth: Double = 0) -> CGPoint {
            CGPoint(x: point.x * turn.limbSpread + depth * turn.depthShift, y: point.y)
        }
        func move(_ limb: LimbPoints) -> LimbPoints {
            LimbPoints(
                root: move(limb.root),
                joint: move(limb.joint, depth: limb.jointDepth),
                tip: move(limb.tip, depth: limb.tipDepth),
                jointDepth: limb.jointDepth,
                tipDepth: limb.tipDepth
            )
        }
        return HumanoidSkeleton(
            leftArm: move(leftArm), rightArm: move(rightArm), leftLeg: move(leftLeg), rightLeg: move(rightLeg),
            hip: move(hip), torsoBottom: move(torsoBottom), torsoTop: move(torsoTop), head: move(head)
        )
    }

    private static func limb(_ limb: Limb, side: Double, root: CGPoint, segment: Double, tilt: Double) -> LimbPoints {
        let upperAngle = limb.upper * .pi / 180
        let lowerAngle = (limb.upper + limb.lower) * .pi / 180
        let forward = limb.forward * .pi / 180
        let joint = root.offset(by: rotate(direction(upperAngle, side: side, forward: forward), by: tilt).scaled(by: segment))
        let tip = joint.offset(by: rotate(direction(lowerAngle, side: side, forward: forward), by: tilt).scaled(by: segment))
        let jointDepth = depth(upperAngle, forward: forward) * segment
        let tipDepth = jointDepth + depth(lowerAngle, forward: forward) * segment
        return LimbPoints(root: root, joint: joint, tip: tip, jointDepth: jointDepth, tipDepth: tipDepth)
    }

    /// Unit vector for a limb angle, as the viewer sees it facing the dancer: 0 points down, 90
    /// points away from the body, 180 points up. The part of a forward swing that points at the
    /// viewer is `depth`, not seen here.
    private static func direction(_ angle: Double, side: Double, forward: Double) -> CGPoint {
        CGPoint(x: side * sin(angle) * cos(forward), y: cos(angle))
    }

    /// How far a limb angle points in front of the body's plane, for a unit length; the same for
    /// both sides.
    private static func depth(_ angle: Double, forward: Double) -> Double {
        sin(angle) * sin(forward)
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
    /// The same limb moved on the screen; how far it reaches in front of the body stays.
    func offset(by delta: CGPoint) -> HumanoidSkeleton.LimbPoints {
        HumanoidSkeleton.LimbPoints(
            root: root.offset(by: delta), joint: joint.offset(by: delta), tip: tip.offset(by: delta),
            jointDepth: jointDepth, tipDepth: tipDepth
        )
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
