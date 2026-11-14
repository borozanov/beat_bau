import SwiftUI

extension Pose: VectorArithmetic {
    mutating func scale(by rhs: Double) {
        self = scaled(by: rhs)
    }
}

/// The dancer, drawn from plain shapes. Because the pose is the view's animatable data,
/// any SwiftUI animation (here a spring per beat) interpolates every joint angle.
struct CharacterFigure: View, Animatable {
    var pose: Pose
    let color: CharacterColor

    nonisolated var animatableData: Pose {
        get { pose }
        set { pose = newValue }
    }

    var body: some View {
        let pose = pose
        let color = color
        Canvas { context, size in
            CharacterRenderer(pose: pose, color: color).draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

private struct CharacterRenderer {
    let pose: Pose
    let color: CharacterColor

    private typealias Proportion = CharacterSkeleton.Proportion

    private enum Face {
        static let eyeOffset = CGPoint(x: 0.042, y: -0.012)
        static let eyeRadius = 0.028
        static let pupilRadius = 0.014
        static let smileHalfWidth = 0.045
        static let smileTop = 0.035
        static let smileDepth = 0.085
        static let smileWidth = 0.014
    }

    private static let groundMargin = 0.04
    private static let figureWidth = 0.95
    private static let minimumSpinScale = 0.08
    private static let shadowHalfWidth = 0.17
    private static let shadowHalfHeight = 0.03

    func draw(in context: inout GraphicsContext, size: CGSize) {
        let unit = min(size.height / (Proportion.totalHeight + Self.groundMargin), size.width / Self.figureWidth)
        let ground = CGPoint(x: size.width / 2, y: size.height - Self.groundMargin * unit)
        let skeleton = CharacterSkeleton(pose: pose)

        context.translateBy(x: ground.x + pose.sway * unit, y: ground.y)
        context.scaleBy(x: unit, y: unit)
        drawShadow(in: context)

        let facing = cos(pose.spin * .pi / 180)
        let isFacingFront = facing >= 0
        let spinScale = max(abs(facing), Self.minimumSpinScale) * (isFacingFront ? 1 : -1)
        context.scaleBy(x: spinScale, y: 1)

        let limbShading = GraphicsContext.Shading.color(color.limb)
        let bodyShading = GraphicsContext.Shading.color(color.body)

        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            stroke(leg, width: Proportion.legWidth, shading: limbShading, in: context)
            fillCircle(at: leg.tip, radius: Proportion.footRadius, shading: limbShading, in: context)
        }

        var torso = Path()
        torso.move(to: skeleton.torsoBottom)
        torso.addLine(to: skeleton.torsoTop)
        context.stroke(torso, with: bodyShading, style: StrokeStyle(lineWidth: Proportion.torsoWidth, lineCap: .round))

        fillCircle(at: skeleton.head, radius: Proportion.headRadius, shading: bodyShading, in: context)
        if isFacingFront {
            drawFace(at: skeleton.head, in: context)
        }

        for arm in [skeleton.leftArm, skeleton.rightArm] {
            stroke(arm, width: Proportion.armWidth, shading: limbShading, in: context)
            fillCircle(at: arm.tip, radius: Proportion.handRadius, shading: limbShading, in: context)
        }
    }

    private func drawShadow(in context: GraphicsContext) {
        let shrink = 1 - min(pose.lift * 2, 0.5)
        let rect = CGRect(
            x: -Self.shadowHalfWidth * shrink,
            y: -Self.shadowHalfHeight * shrink,
            width: Self.shadowHalfWidth * 2 * shrink,
            height: Self.shadowHalfHeight * 2 * shrink
        )
        context.fill(Path(ellipseIn: rect), with: .color(.black.opacity(0.15)))
    }

    private func drawFace(at head: CGPoint, in context: GraphicsContext) {
        var face = context
        face.translateBy(x: head.x, y: head.y)
        face.rotate(by: .degrees(pose.tilt))

        for side in [-1.0, 1.0] {
            let eye = CGPoint(x: Face.eyeOffset.x * side, y: Face.eyeOffset.y)
            fillCircle(at: eye, radius: Face.eyeRadius, shading: .color(.white), in: face)
            fillCircle(at: eye, radius: Face.pupilRadius, shading: .color(Theme.ink), in: face)
        }

        var smile = Path()
        smile.move(to: CGPoint(x: -Face.smileHalfWidth, y: Face.smileTop))
        smile.addQuadCurve(
            to: CGPoint(x: Face.smileHalfWidth, y: Face.smileTop),
            control: CGPoint(x: 0, y: Face.smileDepth)
        )
        face.stroke(smile, with: .color(Theme.ink), style: StrokeStyle(lineWidth: Face.smileWidth, lineCap: .round))
    }

    private func stroke(
        _ limb: CharacterSkeleton.LimbPoints,
        width: Double,
        shading: GraphicsContext.Shading,
        in context: GraphicsContext
    ) {
        var path = Path()
        path.move(to: limb.root)
        path.addLine(to: limb.joint)
        path.addLine(to: limb.tip)
        context.stroke(path, with: shading, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    private func fillCircle(at center: CGPoint, radius: Double, shading: GraphicsContext.Shading, in context: GraphicsContext) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        context.fill(Path(ellipseIn: rect), with: shading)
    }
}
