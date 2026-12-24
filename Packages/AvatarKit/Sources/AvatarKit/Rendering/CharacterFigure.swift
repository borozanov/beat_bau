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
        // A canvas cuts off what is drawn outside it, so it is bigger than the space the dancer gets:
        // ears, antennas and horns reach above that space in a jump, hands beside it in a sway (I-043).
        GeometryReader { proxy in
            let bleed = framing == .fullBody ? FigureLayout.bleed(in: proxy.size) : 0
            Canvas { context, _ in
                context.translateBy(x: bleed, y: bleed)
                renderer.draw(in: &context, size: proxy.size)
            }
            .frame(width: proxy.size.width + 2 * bleed, height: proxy.size.height + bleed)
            .offset(x: -bleed, y: -bleed)
        }
        .accessibilityHidden(true)
    }
}

/// Places the figure in the canvas, applies sway and spin, and hands the drawing to the
/// figure's own drawing. A spinning dancer is wrapped in its swirl: the streaks behind it first,
/// the ones in front after it.
private struct FigureRenderer: Sendable {
    let pose: Pose
    let figure: Figure
    let skin: Skin
    let framing: Framing

    private static let shadowHalfWidth = 0.17
    private static let shadowHalfHeight = 0.03

    func draw(in context: inout GraphicsContext, size: CGSize) {
        let skeleton = HumanoidSkeleton(pose: pose)
        let layout = FigureLayout.layout(framing, in: size, head: skeleton.head, reach: figure.portraitReach)

        context.translateBy(x: layout.origin.x + pose.sway * layout.unit, y: layout.origin.y)
        context.scaleBy(x: layout.unit, y: layout.unit)
        if framing == .fullBody {
            drawShadow(in: context)
        }

        let swirl = SwirlDrawing(
            geometry: SwirlGeometry(spin: pose.spin, hip: skeleton.hip),
            strength: framing == .fullBody ? pose.swirl : 0,
            tint: skin.primary
        )
        swirl.draw(inFront: false, in: context)
        drawFigure(in: context, skeleton: skeleton)
        swirl.draw(inFront: true, in: context)
    }

    private func drawFigure(in canvas: GraphicsContext, skeleton: HumanoidSkeleton) {
        // Turn the skeleton, not just the picture: the body keeps its depth, the limbs close in.
        let turn = Turn(spin: pose.spin)
        var context = canvas
        context.scaleBy(x: turn.bodyScale, y: 1)
        let turned = skeleton.turned(by: turn)

        switch figure {
        case .bau:
            BauDrawing(skeleton: turned, tilt: pose.tilt, skin: skin)
                .draw(in: context, turn: turn)
        case let .child(look):
            ChildDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
        case let .dog(look):
            DogDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
        case let .cat(look):
            CatDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
        case let .robot(look):
            RobotDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
        case let .dino(look):
            DinoDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
        case let .penguin(look):
            PenguinDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
        case let .gingerbread(look):
            GingerbreadDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
        case let .unicorn(look):
            UnicornDrawing(skeleton: turned, tilt: pose.tilt, look: look, skin: skin)
                .draw(in: context, turn: turn)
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

    func draw(in context: GraphicsContext, turn: Turn) {
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.limb(leg, width: Proportion.legWidth, color: skin.secondary, in: context)
            Sketch.circle(at: leg.tip, radius: Proportion.footRadius, color: skin.secondary, in: context)
        }

        Sketch.stroke([skeleton.torsoBottom, skeleton.torsoTop], width: Proportion.torsoWidth, color: skin.primary, in: context)

        let head = turn.roundHead(Sketch.frame(context, at: skeleton.head, tilt: tilt))
        Sketch.circle(at: .zero, radius: Proportion.headRadius, color: skin.primary, in: head)
        if let face = turn.face(on: head, radius: Proportion.headRadius) {
            Sketch.face(ink: skin.ink, in: face)
        }

        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            Sketch.limb(arm, width: Proportion.armWidth, color: skin.secondary, in: context)
            Sketch.circle(at: arm.tip, radius: Proportion.handRadius, color: skin.secondary, in: context)
        }
    }
}
