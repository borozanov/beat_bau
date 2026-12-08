import SwiftUI

/// The dancer, drawn from plain shapes. Because the pose is the view's animatable data,
/// any SwiftUI animation (here a spring per beat) interpolates every joint angle.
struct CharacterFigure: View, Animatable {
    var pose: Pose
    let figure: Figure
    let skin: Skin
    var framing: Framing = .fullBody

    nonisolated var animatableData: Pose {
        get { pose }
        set { pose = newValue }
    }

    var body: some View {
        let renderer = FigureRenderer(pose: pose, figure: figure, skin: skin, framing: framing)
        Canvas { context, size in
            renderer.draw(in: &context, size: size)
        }
        .accessibilityHidden(true)
    }
}

/// Places the figure in the canvas, applies sway and spin, and hands the drawing to the
/// figure's own drawing.
private struct FigureRenderer: Sendable {
    let pose: Pose
    let figure: Figure
    let skin: Skin
    let framing: Framing

    private static let minimumSpinScale = 0.08
    private static let shadowHalfWidth = 0.17
    private static let shadowHalfHeight = 0.03

    func draw(in context: inout GraphicsContext, size: CGSize) {
        let skeleton = HumanoidSkeleton(pose: pose)
        let layout = FigureLayout.layout(framing, in: size, head: skeleton.head)

        context.translateBy(x: layout.origin.x + pose.sway * layout.unit, y: layout.origin.y)
        context.scaleBy(x: layout.unit, y: layout.unit)
        if framing == .fullBody {
            drawShadow(in: context)
        }

        let facing = cos(pose.spin * .pi / 180)
        let isFacingFront = facing >= 0
        let spinScale = max(abs(facing), Self.minimumSpinScale) * (isFacingFront ? 1 : -1)
        context.scaleBy(x: spinScale, y: 1)

        switch figure {
        case .bau:
            BauDrawing(skeleton: skeleton, tilt: pose.tilt, skin: skin)
                .draw(in: context, isFacingFront: isFacingFront)
        case let .child(look):
            ChildDrawing(skeleton: skeleton, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, isFacingFront: isFacingFront)
        case let .dog(look):
            DogDrawing(skeleton: skeleton, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, isFacingFront: isFacingFront)
        case let .cat(look):
            CatDrawing(skeleton: skeleton, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, isFacingFront: isFacingFront)
        }
    }

    private func drawShadow(in context: GraphicsContext) {
        let shrink = 1 - min(pose.lift * 2, 0.5)
        Sketch.ellipse(
            at: .zero,
            radiusX: Self.shadowHalfWidth * shrink,
            radiusY: Self.shadowHalfHeight * shrink,
            color: .black.opacity(0.15),
            in: context
        )
    }
}

/// Bau: a round body in the skin's main colour, arms and legs in its second colour.
private struct BauDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let skin: Skin

    private typealias Proportion = HumanoidSkeleton.Proportion

    func draw(in context: GraphicsContext, isFacingFront: Bool) {
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.limb(leg, width: Proportion.legWidth, color: skin.secondary, in: context)
            Sketch.circle(at: leg.tip, radius: Proportion.footRadius, color: skin.secondary, in: context)
        }

        Sketch.stroke([skeleton.torsoBottom, skeleton.torsoTop], width: Proportion.torsoWidth, color: skin.primary, in: context)

        Sketch.circle(at: skeleton.head, radius: Proportion.headRadius, color: skin.primary, in: context)
        if isFacingFront {
            Sketch.face(ink: skin.ink, in: Sketch.frame(context, at: skeleton.head, tilt: tilt))
        }

        for arm in [skeleton.leftArm, skeleton.rightArm] {
            Sketch.limb(arm, width: Proportion.armWidth, color: skin.secondary, in: context)
            Sketch.circle(at: arm.tip, radius: Proportion.handRadius, color: skin.secondary, in: context)
        }
    }
}
