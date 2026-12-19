import SwiftUI

/// The penguin (F15), standing up to dance: Bau's round body as an egg, dark slate blue with a
/// white belly that covers the tops of its short legs; a round head with a heart-shaped white face,
/// big shiny eyes, rosy cheeks and a small orange beak; flippers for arms; wide orange webbed
/// feet. It wears a knitted bobble hat and a scarf: the hat and the scarf in the skin's main
/// colour, the hat's brim, the bobble and the stripes on the scarf's end in its second colour.
///
/// Drawn back to front like the dino: legs and feet, the body, the head with its hat, the scarf,
/// the arms. The scarf goes round the neck over the bottom of the head, its end hanging down the
/// chest. The flippers have a thin darker edge so they show where they cross the body in the same
/// colour (like the dino's, I-029); the scarf has one in the skin's shade, so its end shows against
/// the band (I-034). Seen from behind (mid-spin) it is coat, hat and scarf: no belly, face or
/// scarf end.
struct PenguinDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: PenguinLook
    let skin: Skin

    /// How far above the head's centre the hat's bobble reaches; a portrait keeps it in the frame
    /// (`FigureLayoutTests`).
    static var hatReach: Double {
        -Hat.bobbleCenter.y + Hat.bobbleRadius
    }

    /// How far to the side of the head's centre the hat's brim reaches, the widest part of the
    /// head; a portrait keeps it in the frame (`FigureLayoutTests`).
    static var brimReach: Double {
        Hat.brim.maxX
    }

    func draw(in context: GraphicsContext, turn: Turn) {
        let isFacingFront = turn.isFacingFront
        let body = Sketch.frame(context, at: skeleton.hip, tilt: tilt)
        let head = turn.roundHead(Sketch.frame(context, at: skeleton.head, tilt: tilt))
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        drawLegs(in: context)
        drawBody(in: body, isFacingFront: isFacingFront)
        drawHead(in: head, turn: turn)
        drawScarf(round: head, body: body, isFacingFront: isFacingFront)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    // MARK: - Limbs

    private enum Limbs {
        /// Half a flipper's width at the shoulder, at the elbow and at the tip: a paddle that tapers
        /// to a rounded tip, not an arm with a hand.
        static let flipperShoulderHalfWidth = 0.044
        static let flipperElbowHalfWidth = 0.034
        static let flipperTipHalfWidth = 0.017
        /// Below this, a segment is too short to say which way it points.
        static let shortestSegment = 1e-6
        static let legWidth = 0.065
        static let footHalfWidth = 0.068
        static let footHalfHeight = 0.032
        /// Two lines on each foot hint at the webs between its toes, a little darker than the foot.
        static let webSpread = 0.024
        static let webLength = 0.03
        static let webWidth = 0.008
        static let webShadow = Color.black.opacity(0.18)
    }

    /// The outline is stroked on the flipper's edge and the fill covers its inner half, so only a
    /// thin darker line shows outside, like the dino's tail. A round shoulder in the coat's colour
    /// covers the outline where the flipper grows out of the body.
    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            let flipper = Self.flipper(along: arm)
            context.stroke(flipper, with: .color(look.outline), style: StrokeStyle(lineWidth: 2 * Sketch.edgeWidth, lineJoin: .round))
            context.fill(flipper, with: .color(look.coat))
            Sketch.circle(at: arm.root, radius: Limbs.flipperShoulderHalfWidth, color: look.coat, in: context)
        }
    }

    /// A flipper along the arm's two segments: wide at the shoulder, narrower at the elbow and
    /// tapering to a rounded tip, so it bends where the arm bends. A segment the turn has made too
    /// short to point anywhere (an arm reaching straight at the viewer) takes the other segment's
    /// direction, or straight down, so the outline never breaks.
    static func flipper(along arm: HumanoidSkeleton.LimbPoints) -> Path {
        let down = CGPoint(x: 0, y: 1)
        let upper = direction(from: arm.root, to: arm.joint) ?? direction(from: arm.joint, to: arm.tip) ?? down
        let lower = direction(from: arm.joint, to: arm.tip) ?? upper
        let elbow = unit(CGPoint(x: upper.x + lower.x, y: upper.y + lower.y)) ?? upper
        func side(_ point: CGPoint, along direction: CGPoint, halfWidth: Double, _ sign: Double) -> CGPoint {
            CGPoint(x: point.x - direction.y * halfWidth * sign, y: point.y + direction.x * halfWidth * sign)
        }
        func beyond(_ point: CGPoint, along direction: CGPoint, by distance: Double) -> CGPoint {
            CGPoint(x: point.x + direction.x * distance, y: point.y + direction.y * distance)
        }
        var path = Path()
        path.move(to: side(arm.root, along: upper, halfWidth: Limbs.flipperShoulderHalfWidth, 1))
        path.addLine(to: side(arm.joint, along: elbow, halfWidth: Limbs.flipperElbowHalfWidth, 1))
        path.addLine(to: side(arm.tip, along: lower, halfWidth: Limbs.flipperTipHalfWidth, 1))
        path.addQuadCurve(
            to: side(arm.tip, along: lower, halfWidth: Limbs.flipperTipHalfWidth, -1),
            control: beyond(arm.tip, along: lower, by: 2 * Limbs.flipperTipHalfWidth)
        )
        path.addLine(to: side(arm.joint, along: elbow, halfWidth: Limbs.flipperElbowHalfWidth, -1))
        path.addLine(to: side(arm.root, along: upper, halfWidth: Limbs.flipperShoulderHalfWidth, -1))
        path.addQuadCurve(
            to: side(arm.root, along: upper, halfWidth: Limbs.flipperShoulderHalfWidth, 1),
            control: beyond(arm.root, along: upper, by: -2 * Limbs.flipperShoulderHalfWidth)
        )
        path.closeSubpath()
        return path
    }

    /// The unit vector from one point to another, or `nil` when they are too close to say.
    private static func direction(from start: CGPoint, to end: CGPoint) -> CGPoint? {
        unit(CGPoint(x: end.x - start.x, y: end.y - start.y))
    }

    private static func unit(_ vector: CGPoint) -> CGPoint? {
        let length = (vector.x * vector.x + vector.y * vector.y).squareRoot()
        guard length > Limbs.shortestSegment else { return nil }
        return CGPoint(x: vector.x / length, y: vector.y / length)
    }

    /// Short legs under the body and wide feet whose soles sit where Bau's round feet touch the
    /// ground, like the others' shoes and paws, so jumps and crouches land the same.
    private func drawLegs(in context: GraphicsContext) {
        let footDrop = HumanoidSkeleton.Proportion.footRadius - Limbs.footHalfHeight
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.limb(leg, width: Limbs.legWidth, color: look.coat, in: context)
            let foot = CGPoint(x: leg.tip.x, y: leg.tip.y + footDrop)
            Sketch.ellipse(at: foot, radiusX: Limbs.footHalfWidth, radiusY: Limbs.footHalfHeight, color: look.beak, in: context)
            for side in [-1.0, 1.0] {
                let start = CGPoint(x: foot.x + side * Limbs.webSpread / 2, y: foot.y - Limbs.footHalfHeight / 3)
                let end = CGPoint(x: foot.x + side * Limbs.webSpread, y: start.y + Limbs.webLength)
                Sketch.stroke([start, end], width: Limbs.webWidth, color: Limbs.webShadow, in: context)
            }
        }
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        /// Bau's round body as an egg: narrow at the shoulders, widest low down, and reaching down
        /// over the tops of the legs, so they look short. The skeleton's legs are the same for every
        /// avatar; the body covers their upper part, like the dino's.
        static var egg: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: -0.30))
            path.addCurve(to: CGPoint(x: 0.17, y: 0), control1: CGPoint(x: 0.10, y: -0.30), control2: CGPoint(x: 0.17, y: -0.15))
            path.addCurve(to: CGPoint(x: 0, y: 0.19), control1: CGPoint(x: 0.17, y: 0.12), control2: CGPoint(x: 0.10, y: 0.19))
            path.addCurve(to: CGPoint(x: -0.17, y: 0), control1: CGPoint(x: -0.10, y: 0.19), control2: CGPoint(x: -0.17, y: 0.12))
            path.addCurve(to: CGPoint(x: 0, y: -0.30), control1: CGPoint(x: -0.17, y: -0.15), control2: CGPoint(x: -0.10, y: -0.30))
            path.closeSubpath()
            return path
        }

        static let bellyCenter = CGPoint(x: 0, y: 0.01)
        static let bellyHalfWidth = 0.122
        static let bellyHalfHeight = 0.16
    }

    private func drawBody(in body: GraphicsContext, isFacingFront: Bool) {
        body.fill(Torso.egg, with: .color(look.coat))
        if isFacingFront {
            Sketch.ellipse(
                at: Torso.bellyCenter, radiusX: Torso.bellyHalfWidth, radiusY: Torso.bellyHalfHeight,
                color: look.belly, in: body
            )
        }
    }

    // MARK: - Scarf

    private enum Scarf {
        /// The band round the neck, in the head's frame: over the bottom of the head and the top of
        /// the body, wider than both, as a knitted scarf is.
        static let band = CGRect(x: -0.112, y: 0.098, width: 0.224, height: 0.042)
        static let bandCorner = 0.021
        /// The end hangs from the knot on the penguin's left, splaying out a little, in the body's
        /// frame. Its rectangle is in its own frame, origin at the knot.
        static let knot = CGPoint(x: 0.028, y: -0.27)
        static let endSplay = -6.0
        static let end = CGRect(x: -0.026, y: 0, width: 0.052, height: 0.115)
        static let endCorner = 0.016
        /// Two stripes across the end.
        static let stripes: [CGRect] = [
            CGRect(x: -0.026, y: 0.055, width: 0.052, height: 0.014),
            CGRect(x: -0.026, y: 0.083, width: 0.052, height: 0.014),
        ]
    }

    /// The band keeps its width as the penguin turns, like the head it wraps; the end only shows
    /// from the front.
    private func drawScarf(round head: GraphicsContext, body: GraphicsContext, isFacingFront: Bool) {
        drawEdged(Scarf.band, corner: Scarf.bandCorner, in: head)
        guard isFacingFront else { return }
        let end = Sketch.frame(body, at: Scarf.knot, tilt: Scarf.endSplay)
        drawEdged(Scarf.end, corner: Scarf.endCorner, in: end)
        for stripe in Scarf.stripes {
            end.fill(Path(stripe), with: .color(skin.secondary))
        }
    }

    /// A part of the scarf in the skin's main colour with a thin edge in its shade round it (I-034).
    private func drawEdged(_ rect: CGRect, corner: Double, in context: GraphicsContext) {
        let outline = rect.insetBy(dx: -Sketch.edgeWidth, dy: -Sketch.edgeWidth)
        Garment.fill(outline, cornerRadius: corner + Sketch.edgeWidth, color: skin.shade, in: context)
        Garment.fill(rect, cornerRadius: corner, color: skin.primary, in: context)
    }

    // MARK: - Head (origin at the head's centre, upright)

    private enum Head {
        static let radius = HumanoidSkeleton.Proportion.headRadius
        /// The heart-shaped white face: a round patch round each eye over a wide oval below them.
        static let maskEyeOffset = CGPoint(x: 0.043, y: -0.01)
        static let maskEyeRadius = 0.056
        static let maskCenter = CGPoint(x: 0, y: 0.03)
        static let maskHalfWidth = 0.083
        static let maskHalfHeight = 0.07
        /// Big, shiny eyes, dark with two highlights, like the dino's.
        static let eyeOffset = CGPoint(x: 0.04, y: -0.012)
        static let eyeHalfWidth = 0.021
        static let eyeHalfHeight = 0.026
        static let highlightOffset = CGPoint(x: 0.007, y: -0.01)
        static let highlightRadius = 0.008
        static let sparkleOffset = CGPoint(x: -0.007, y: 0.009)
        static let sparkleRadius = 0.004
        static let cheekOffset = CGPoint(x: 0.068, y: 0.035)
        static let cheekHalfWidth = 0.019
        static let cheekHalfHeight = 0.012
        /// A small beak pointing down between the cheeks, its corners rounded by a stroke.
        static let beakCorner = 0.012

        static var beak: Path {
            var path = Path()
            path.addLines([CGPoint(x: -0.03, y: 0.022), CGPoint(x: 0.03, y: 0.022), CGPoint(x: 0, y: 0.066)])
            path.closeSubpath()
            return path
        }
    }

    private enum Hat {
        /// A knitted dome over the top of the head, a little wider than the head.
        static var dome: Path {
            var path = Path()
            path.move(to: CGPoint(x: -0.121, y: -0.066))
            path.addQuadCurve(to: CGPoint(x: 0, y: -0.132), control: CGPoint(x: -0.121, y: -0.132))
            path.addQuadCurve(to: CGPoint(x: 0.121, y: -0.066), control: CGPoint(x: 0.121, y: -0.132))
            path.closeSubpath()
            return path
        }

        /// The turned-up brim, over the dome's lower edge, just above the eyes.
        static let brim = CGRect(x: -0.128, y: -0.088, width: 0.256, height: 0.038)
        static let brimCorner = 0.019
        static let bobbleCenter = CGPoint(x: 0, y: -0.138)
        static let bobbleRadius = 0.023
    }

    /// The head stays round as the penguin turns; the face slides across it (I-020), cut off at the
    /// head's edge like the robot's screen, while the beak sticks out side on like the dino's
    /// snout. The hat sits on top and looks the same from every side.
    private func drawHead(in head: GraphicsContext, turn: Turn) {
        Sketch.circle(at: .zero, radius: Head.radius, color: look.coat, in: head)
        var insideHead = head
        insideHead.clip(to: Path(ellipseIn: CGRect(x: -Head.radius, y: -Head.radius, width: 2 * Head.radius, height: 2 * Head.radius)))
        if let face = turn.face(on: insideHead, radius: Head.radius), let beak = turn.face(on: head, radius: Head.radius) {
            drawFace(in: face)
            beak.fill(Head.beak, with: .color(look.beak))
            beak.stroke(Head.beak, with: .color(look.beak), style: StrokeStyle(lineWidth: Head.beakCorner, lineJoin: .round))
        }
        drawHat(in: head)
    }

    /// The white mask, the cheeks and the eyes, in a face cut off at the head's edge.
    private func drawFace(in face: GraphicsContext) {
        for side in [-1.0, 1.0] {
            let patch = CGPoint(x: Head.maskEyeOffset.x * side, y: Head.maskEyeOffset.y)
            Sketch.circle(at: patch, radius: Head.maskEyeRadius, color: look.belly, in: face)
        }
        Sketch.ellipse(at: Head.maskCenter, radiusX: Head.maskHalfWidth, radiusY: Head.maskHalfHeight, color: look.belly, in: face)
        for side in [-1.0, 1.0] {
            let cheek = CGPoint(x: Head.cheekOffset.x * side, y: Head.cheekOffset.y)
            Sketch.ellipse(at: cheek, radiusX: Head.cheekHalfWidth, radiusY: Head.cheekHalfHeight, color: look.cheeks, in: face)
            drawEye(at: CGPoint(x: Head.eyeOffset.x * side, y: Head.eyeOffset.y), in: face)
        }
    }

    /// A dark eye with a big highlight up and to the right and a small sparkle down and to the left.
    private func drawEye(at eye: CGPoint, in face: GraphicsContext) {
        Sketch.ellipse(at: eye, radiusX: Head.eyeHalfWidth, radiusY: Head.eyeHalfHeight, color: skin.ink, in: face)
        let highlight = CGPoint(x: eye.x + Head.highlightOffset.x, y: eye.y + Head.highlightOffset.y)
        Sketch.circle(at: highlight, radius: Head.highlightRadius, color: .white, in: face)
        let sparkle = CGPoint(x: eye.x + Head.sparkleOffset.x, y: eye.y + Head.sparkleOffset.y)
        Sketch.circle(at: sparkle, radius: Head.sparkleRadius, color: .white, in: face)
    }

    private func drawHat(in head: GraphicsContext) {
        head.fill(Hat.dome, with: .color(skin.primary))
        Garment.fill(Hat.brim, cornerRadius: Hat.brimCorner, color: skin.secondary, in: head)
        Sketch.circle(at: Hat.bobbleCenter, radius: Hat.bobbleRadius, color: skin.secondary, in: head)
    }
}
