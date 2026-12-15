import SwiftUI

/// The dino (F14), standing up to dance: a cute baby dino. A round head with a wide snout, two
/// nostrils, big shiny eyes, rosy cheeks and a long grin with two little fangs; rounded fins on the
/// sides of its head; three soft bumps on top; a big, chubby body with a cream belly that covers
/// the tops of its short legs; little toes; dino hands with three little claws; and a long tail
/// that tapers to the floor, with rounded plates along its top.
/// Its scales are the skin's main colour; its fins, bumps and plates the skin's second colour.
///
/// Drawn back to front like the dog: legs and feet, the body, the head, the arms. The tail sweeps
/// out from behind the body; seen from behind (mid-spin) it is in front of it, and a row of bumps
/// runs down the dino's back. A thin darker edge runs round the arms, the legs, the body and the
/// tail (I-029); the head and the feet have none.
struct DinoDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: DinoLook
    let skin: Skin

    /// How far to the side of the head's centre the fins reach, facing the viewer; a portrait
    /// keeps them in the frame (`FigureLayoutTests`). The fin never reaches past its outermost
    /// control point.
    static var finReach: Double {
        Head.finRoot.x + max(Head.finOut.x, Head.finTip.x)
    }

    /// How far above the head's centre the bumps on top reach; a portrait keeps them in the frame
    /// (`FigureLayoutTests`).
    static var crestReach: Double {
        Head.crest.map { -$0.center.y + $0.radius }.max() ?? 0
    }

    /// The legs' width facing the viewer (or facing away).
    static let baseLegWidth = 0.09
    /// A thin edge in the darker colour round the arms, the legs and the body and along the tail,
    /// so each still shows where it crosses another part in the same colour (I-029).
    private static let edgeWidth = Sketch.edgeWidth

    /// The edge's colour: the skin's second colour, a darker shade of the first, so it reads as an
    /// edge in every colour (`DinoDrawingTests`).
    static func edgeColor(of skin: Skin) -> Color {
        skin.secondary
    }

    /// The legs' width as drawn: the base width facing the viewer or away, and wider towards
    /// side on, where a thigh is seen from its widest side. The legs are drawn without the
    /// turn's sideways squash, so this is the width on screen (`drawLegs`).
    static func legWidth(turn: Turn) -> Double {
        let cosine = turn.limbSpread * turn.bodyScale
        let sideOn = (1 - min(cosine * cosine, 1)).squareRoot()
        return baseLegWidth * (1 + Limbs.sideOnLegGrowth * sideOn)
    }

    func draw(in context: GraphicsContext, turn: Turn) {
        let isFacingFront = turn.isFacingFront
        let body = Sketch.frame(context, at: skeleton.hip, tilt: tilt)
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        if isFacingFront {
            drawTail(in: body)
        }
        drawLegs(in: context, turn: turn)
        drawBody(in: body, isFacingFront: isFacingFront)
        if !isFacingFront {
            drawTail(in: body)
        }
        drawHead(in: Sketch.frame(context, at: skeleton.head, tilt: tilt), turn: turn)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    // MARK: - Limbs

    private enum Limbs {
        /// Side on, the legs are this much wider than facing the viewer (`legWidth(turn:)`).
        static let sideOnLegGrowth = 0.35
        static let armWidth = 0.068
        static let pawRadius = 0.044
        static let footHalfWidth = 0.066
        static let footHalfHeight = 0.046
        /// Three little toes along the front of each foot, in the belly's colour.
        static let toeOffsets: [CGPoint] = [
            CGPoint(x: -0.033, y: 0.026), CGPoint(x: 0, y: 0.032), CGPoint(x: 0.033, y: 0.026),
        ]
        static let toeRadius = 0.011
        /// Dino hands: three little claws at the end of each paw, fanned out along the forearm,
        /// in the belly's colour like the toes.
        static let clawSpreads: [Double] = [-38, 0, 38]
        static let clawStart = 0.038
        static let clawLength = 0.03
        static let clawHalfWidth = 0.01
        /// Below this, a forearm is too short to say which way the claws point; they point down.
        static let shortestForearm = 1e-6
    }

    /// The legs and feet are drawn without the turn's sideways squash (`Turn.bodyScale`), like
    /// the head, so they don't get thin as the dino turns; side on they are a little wider
    /// (`legWidth(turn:)`), the feet longer.
    private func drawLegs(in context: GraphicsContext, turn: Turn) {
        var legs = context
        legs.scaleBy(x: 1 / turn.bodyScale, y: 1)
        func unsquashed(_ point: CGPoint) -> CGPoint {
            CGPoint(x: point.x * turn.bodyScale, y: point.y)
        }
        let width = Self.legWidth(turn: turn)
        let growth = width / Self.baseLegWidth
        // The foot's sole sits where Bau's round foot touches the ground, like the dog's paws.
        let footDrop = HumanoidSkeleton.Proportion.footRadius - Limbs.footHalfHeight
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            let points = [leg.root, leg.joint, leg.tip].map(unsquashed)
            // The edge first and the leg over it, like the arms'. The foot covers the edge's end,
            // so the foot has none.
            Sketch.stroke(points, width: width + 2 * Self.edgeWidth, color: Self.edgeColor(of: skin), in: legs)
            Sketch.stroke(points, width: width, color: skin.primary, in: legs)
            let tip = unsquashed(leg.tip)
            let foot = CGPoint(x: tip.x, y: tip.y + footDrop)
            Sketch.ellipse(at: foot, radiusX: Limbs.footHalfWidth * growth, radiusY: Limbs.footHalfHeight, color: skin.primary, in: legs)
            for toe in Limbs.toeOffsets {
                let toeCenter = CGPoint(x: foot.x + toe.x * growth, y: foot.y + toe.y)
                Sketch.circle(at: toeCenter, radius: Limbs.toeRadius, color: look.belly, in: legs)
            }
        }
    }

    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            Sketch.limb(arm, width: Limbs.armWidth + 2 * Self.edgeWidth, color: Self.edgeColor(of: skin), in: context)
            Sketch.circle(at: arm.tip, radius: Limbs.pawRadius + Self.edgeWidth, color: Self.edgeColor(of: skin), in: context)
            Sketch.limb(arm, width: Limbs.armWidth, color: skin.primary, in: context)
            Sketch.circle(at: arm.tip, radius: Limbs.pawRadius, color: skin.primary, in: context)
            drawClaws(on: arm, in: context)
        }
    }

    /// The claws point the way the forearm does, so they hang down at rest and reach forward in
    /// the roar.
    private func drawClaws(on arm: HumanoidSkeleton.LimbPoints, in context: GraphicsContext) {
        let forearm = CGPoint(x: arm.tip.x - arm.joint.x, y: arm.tip.y - arm.joint.y)
        let length = (forearm.x * forearm.x + forearm.y * forearm.y).squareRoot()
        let along = length > Limbs.shortestForearm ? CGPoint(x: forearm.x / length, y: forearm.y / length) : CGPoint(x: 0, y: 1)
        var claws = Path()
        for spread in Limbs.clawSpreads {
            let angle = spread * .pi / 180
            let direction = CGPoint(
                x: along.x * cos(angle) - along.y * sin(angle),
                y: along.x * sin(angle) + along.y * cos(angle)
            )
            let across = CGPoint(x: -direction.y * Limbs.clawHalfWidth, y: direction.x * Limbs.clawHalfWidth)
            let base = CGPoint(x: arm.tip.x + direction.x * Limbs.clawStart, y: arm.tip.y + direction.y * Limbs.clawStart)
            claws.move(to: CGPoint(x: base.x + across.x, y: base.y + across.y))
            claws.addLine(to: CGPoint(x: base.x + direction.x * Limbs.clawLength, y: base.y + direction.y * Limbs.clawLength))
            claws.addLine(to: CGPoint(x: base.x - across.x, y: base.y - across.y))
            claws.closeSubpath()
        }
        context.fill(claws, with: .color(look.belly))
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private struct Bump {
        let center: CGPoint
        let radius: Double
    }

    private enum Torso {
        /// A big, chubby, round body from the shoulders down over the tops of the legs, so the
        /// legs look short. The skeleton's legs are the same for every avatar; the body covers
        /// their upper part.
        static let center = CGPoint(x: 0, y: -0.095)
        static let halfWidth = 0.165
        static let halfHeight = 0.195
        static let bellyCenter = CGPoint(x: 0, y: -0.07)
        static let bellyHalfWidth = 0.105
        static let bellyHalfHeight = 0.135
        /// Seen from behind, a row of bumps runs down the middle of the back.
        static let backBumps: [Bump] = [
            Bump(center: CGPoint(x: 0, y: -0.25), radius: 0.02),
            Bump(center: CGPoint(x: 0, y: -0.17), radius: 0.023),
            Bump(center: CGPoint(x: 0, y: -0.09), radius: 0.023),
            Bump(center: CGPoint(x: 0, y: -0.01), radius: 0.021),
            Bump(center: CGPoint(x: 0, y: 0.065), radius: 0.017),
        ]

        /// From behind the hips and the dino's left leg, out along the floor and curling up a
        /// little at the tip: thick at the base, tapering to the tip. Low enough that the left paw,
        /// hanging at the dino's side, stays clear of it.
        static var tail: Path {
            var path = tailEdges
            path.closeSubpath()
            return path
        }

        /// The tail's two long edges, out to the tip and back, open at the base: its outline
        /// follows the tail where it shows, never the cut where it joins the body.
        static var tailEdges: Path {
            var path = Path()
            // The base starts inside the body, which is drawn over it, so the tail grows out of
            // the body's lower edge without a corner, even when the leg in front swings out.
            path.move(to: CGPoint(x: 0.04, y: -0.04))
            path.addCurve(to: tailTip, control1: CGPoint(x: 0.16, y: 0.02), control2: CGPoint(x: 0.33, y: 0.22))
            path.addCurve(to: CGPoint(x: 0.04, y: 0.16), control1: CGPoint(x: 0.36, y: 0.30), control2: CGPoint(x: 0.16, y: 0.24))
            return path
        }

        static let tailTip = CGPoint(x: 0.44, y: 0.20)
        /// The part of the edges, at each end, that lies inside the body and gets no outline.
        static let tailEdgeTrim = 0.12
        /// Rounded plates along the top of the tail, getting smaller towards the tip. Drawn
        /// behind the tail, so only their outer halves show.
        static let tailPlates: [Bump] = [
            Bump(center: CGPoint(x: 0.187, y: 0.05), radius: 0.024),
            Bump(center: CGPoint(x: 0.293, y: 0.132), radius: 0.02),
            Bump(center: CGPoint(x: 0.38, y: 0.18), radius: 0.016),
        ]
    }

    /// The body's edge shows all round it, also across the tops of the legs, which it covers, and
    /// (facing the viewer) across the tail where it comes out from behind.
    private func drawBody(in body: GraphicsContext, isFacingFront: Bool) {
        Sketch.ellipse(
            at: Torso.center, radiusX: Torso.halfWidth + Self.edgeWidth, radiusY: Torso.halfHeight + Self.edgeWidth,
            color: Self.edgeColor(of: skin), in: body
        )
        Sketch.ellipse(at: Torso.center, radiusX: Torso.halfWidth, radiusY: Torso.halfHeight, color: skin.primary, in: body)
        if isFacingFront {
            Sketch.ellipse(
                at: Torso.bellyCenter, radiusX: Torso.bellyHalfWidth, radiusY: Torso.bellyHalfHeight,
                color: look.belly, in: body
            )
        } else {
            for bump in Torso.backBumps {
                Sketch.circle(at: bump.center, radius: bump.radius, color: skin.secondary, in: body)
            }
        }
    }

    private func drawTail(in body: GraphicsContext) {
        for plate in Torso.tailPlates {
            Sketch.circle(at: plate.center, radius: plate.radius, color: skin.secondary, in: body)
        }
        // The outline is stroked on the edge and the fill covers its inner half, so only a thin
        // darker line shows outside, like the arms'. Trimmed at both ends, so it starts where the
        // tail leaves the body: seen from behind, it doesn't cross the dino's back.
        body.stroke(
            Torso.tailEdges.trimmedPath(from: Torso.tailEdgeTrim, to: 1 - Torso.tailEdgeTrim), with: .color(Self.edgeColor(of: skin)),
            style: StrokeStyle(lineWidth: 2 * Self.edgeWidth, lineCap: .round, lineJoin: .round)
        )
        body.fill(Torso.tail, with: .color(skin.primary))
    }

    // MARK: - Head (origin at the head's centre, upright)

    private enum Head {
        static let radius = HumanoidSkeleton.Proportion.headRadius
        /// Three soft bumps on top of the head, behind it.
        static let crest: [Bump] = [
            Bump(center: CGPoint(x: -0.036, y: -0.106), radius: 0.018),
            Bump(center: CGPoint(x: 0, y: -0.118), radius: 0.023),
            Bump(center: CGPoint(x: 0.036, y: -0.106), radius: 0.018),
        ]
        /// Where a fin grows from, on the dino's left; the right fin is its mirror image.
        static let finRoot = CGPoint(x: 0.103, y: -0.048)
        /// The fin's outline around its root, pointing out and up: from the lower end of its base
        /// out to the tip (curving through `finOut`), then back to the upper end of its base
        /// (curving through `finBack`).
        static let finBase = CGPoint(x: 0, y: 0.018)
        static let finOut = CGPoint(x: 0.076, y: -0.025)
        static let finTip = CGPoint(x: 0.069, y: -0.073)
        static let finBack = CGPoint(x: 0.027, y: -0.055)
        static let finBaseBack = CGPoint(x: 0.003, y: -0.019)
        /// The fins sit a little behind the middle of the head: behind it from the front, in front
        /// of it from behind, and the near one in front side on.
        static let finDepth = -0.3

        /// A wide snout, wider than the head, so the face reads as a dino's.
        static let snoutCenter = CGPoint(x: 0, y: 0.085)
        static let snoutHalfWidth = 0.139
        static let snoutHalfHeight = 0.079
        static let nostrilOffset = CGPoint(x: 0.024, y: 0.048)
        static let nostrilHalfWidth = 0.008
        static let nostrilHalfHeight = 0.006
        static let cheekOffset = CGPoint(x: 0.112, y: 0.091)
        static let cheekHalfWidth = 0.021
        static let cheekHalfHeight = 0.0135
        /// Big, shiny eyes, dark with two highlights.
        static let eyeOffset = CGPoint(x: 0.048, y: -0.03)
        static let eyeHalfWidth = 0.027
        static let eyeHalfHeight = 0.03
        static let highlightOffset = CGPoint(x: 0.009, y: -0.012)
        static let highlightRadius = 0.0105
        static let sparkleOffset = CGPoint(x: -0.009, y: 0.012)
        static let sparkleRadius = 0.005
        /// A long grin across the snout, curling up at both ends.
        static let mouthCorner = CGPoint(x: 0.094, y: 0.085)
        static let mouthLowest = 0.157
        static let mouthCurlControl = CGPoint(x: 0.103, y: 0.079)
        static let mouthCurlEnd = CGPoint(x: 0.106, y: 0.070)
        static let mouthWidth = 0.011
        /// Two little fangs hanging from the grin, on the dino's left; the right one is the mirror image.
        static let fang: [CGPoint] = [CGPoint(x: 0.038, y: 0.1138), CGPoint(x: 0.056, y: 0.1095), CGPoint(x: 0.048, y: 0.1347)]
        static let fangColor = Color.white

        static var mouth: Path {
            var path = Path()
            path.move(to: CGPoint(x: -mouthCorner.x, y: mouthCorner.y))
            path.addQuadCurve(to: mouthCorner, control: CGPoint(x: 0, y: mouthLowest))
            path.addQuadCurve(to: mouthCurlEnd, control: mouthCurlControl)
            path.move(to: CGPoint(x: -mouthCorner.x, y: mouthCorner.y))
            path.addQuadCurve(
                to: CGPoint(x: -mouthCurlEnd.x, y: mouthCurlEnd.y),
                control: CGPoint(x: -mouthCurlControl.x, y: mouthCurlControl.y)
            )
            return path
        }

        static var fin: Path {
            var path = Path()
            path.move(to: finBase)
            path.addQuadCurve(to: finTip, control: finOut)
            path.addQuadCurve(to: finBaseBack, control: finBack)
            path.closeSubpath()
            return path
        }

        /// The fangs on both sides of the grin.
        static var fangs: Path {
            var path = Path()
            for side in [-1.0, 1.0] {
                let points = fang.map { CGPoint(x: $0.x * side, y: $0.y) }
                path.addLines(points)
                path.closeSubpath()
            }
            return path
        }
    }

    /// The head stays round as the dino turns; the face slides across it, the snout sticking out
    /// side on (I-020). The bumps on top stay on top; the far fin goes behind the head.
    private func drawHead(in frame: GraphicsContext, turn: Turn) {
        let head = turn.roundHead(frame)
        for bump in Head.crest {
            Sketch.circle(at: bump.center, radius: bump.radius, color: skin.secondary, in: head)
        }
        let allSides = [-1.0, 1.0]
        drawFins(on: allSides.filter { !turn.isInFront(side: $0, depth: Head.finDepth) }, turn: turn, in: head)
        Sketch.circle(at: .zero, radius: Head.radius, color: skin.primary, in: head)
        if let face = turn.face(on: head, radius: Head.radius) {
            drawFace(in: face)
        }
        drawFins(on: allSides.filter { turn.isInFront(side: $0, depth: Head.finDepth) }, turn: turn, in: head)
    }

    /// The fins move in towards the middle as the head turns but keep their size, like the dog's
    /// ears: side on, the near one is seen whole. They always point away from the head.
    private func drawFins(on sides: [Double], turn: Turn, in head: GraphicsContext) {
        let facing = turn.headSideScale >= 0 ? 1.0 : -1.0
        for side in sides {
            let root = CGPoint(x: Head.finRoot.x * side * turn.headSideScale, y: Head.finRoot.y)
            var fin = Sketch.frame(head, at: root, tilt: 0)
            fin.scaleBy(x: side * facing, y: 1)
            fin.fill(Head.fin, with: .color(skin.secondary))
        }
    }

    private func drawFace(in face: GraphicsContext) {
        Sketch.ellipse(at: Head.snoutCenter, radiusX: Head.snoutHalfWidth, radiusY: Head.snoutHalfHeight, color: skin.primary, in: face)
        for side in [-1.0, 1.0] {
            let cheek = CGPoint(x: Head.cheekOffset.x * side, y: Head.cheekOffset.y)
            Sketch.ellipse(at: cheek, radiusX: Head.cheekHalfWidth, radiusY: Head.cheekHalfHeight, color: look.cheeks, in: face)
            let nostril = CGPoint(x: Head.nostrilOffset.x * side, y: Head.nostrilOffset.y)
            Sketch.ellipse(at: nostril, radiusX: Head.nostrilHalfWidth, radiusY: Head.nostrilHalfHeight, color: skin.secondary, in: face)
            drawEye(at: CGPoint(x: Head.eyeOffset.x * side, y: Head.eyeOffset.y), in: face)
        }
        face.fill(Head.fangs, with: .color(Head.fangColor))
        face.stroke(Head.mouth, with: .color(skin.ink), style: StrokeStyle(lineWidth: Head.mouthWidth, lineCap: .round, lineJoin: .round))
    }

    /// A dark eye with a big highlight up and to the right and a small sparkle down and to the left,
    /// the same on both eyes, so they look shiny.
    private func drawEye(at eye: CGPoint, in face: GraphicsContext) {
        Sketch.ellipse(at: eye, radiusX: Head.eyeHalfWidth, radiusY: Head.eyeHalfHeight, color: skin.ink, in: face)
        let highlight = CGPoint(x: eye.x + Head.highlightOffset.x, y: eye.y + Head.highlightOffset.y)
        Sketch.circle(at: highlight, radius: Head.highlightRadius, color: .white, in: face)
        let sparkle = CGPoint(x: eye.x + Head.sparkleOffset.x, y: eye.y + Head.sparkleOffset.y)
        Sketch.circle(at: sparkle, radius: Head.sparkleRadius, color: .white, in: face)
    }
}
