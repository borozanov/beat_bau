import SwiftUI

/// The penguin (F15), standing up to dance, shaped like a penguin rather than a person in a
/// costume (I-038): one bowling-pin body in a dark slate blue coat with a white belly, as wide as
/// the head under the scarf and widest low down, with no shoulders; short orange legs with no knee
/// and wide orange webbed feet; stiff flippers. A round head with a heart-shaped white face, big
/// shiny eyes, rosy cheeks and a small orange beak. It wears a knitted bobble hat and a scarf: the
/// hat and the scarf in the skin's main colour, the hat's brim, the bobble and the stripes on the
/// scarf's end in its second colour.
///
/// Drawn back to front: the flippers behind, the legs, the body, the feet, the head with its hat,
/// the scarf, the flippers in front. The scarf goes round the neck over the bottom of the head, its
/// end hanging down the chest. The flippers have a thin darker edge so they show where they cross
/// the body in the same colour (like the dino's, I-029); the scarf has one in the skin's shade, so
/// its end shows against the band (I-034). Seen from behind (mid-spin) it is coat, hat and scarf:
/// no belly, face or scarf end.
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
        drawFeet(in: context)
        drawHead(in: head, turn: turn)
        drawScarf(round: head, body: body, isFacingFront: isFacingFront)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    // MARK: - Limbs

    private enum Limbs {
        /// A flipper is one stiff paddle, shorter than the arm it stands for (two segments of 0.13):
        /// half its width at the shoulder, how far its sides bulge out and where along it, and half
        /// its width at the rounded tip.
        static let flipperLength = 0.20
        static let flipperRootHalfWidth = 0.042
        static let flipperBulge = 0.062
        static let flipperBulgeAlong = 0.45
        static let flipperTipHalfWidth = 0.02
        /// How much more a flipper follows the upper arm than the forearm when it turns towards the
        /// hand (I-039): one and a half times, so it never points straight at the hand.
        static let flipperUpperArmWeight = 1.5
        /// A round shoulder in the coat's colour hides the outline where the flipper grows out of
        /// the body.
        static let shoulderRadius = 0.04
        /// Below this, a segment is too short to say which way it points.
        static let shortestSegment = 1e-6
        /// A leg starts this far below the hip joint, inside the body, and runs straight to the
        /// ankle.
        static let legTopDrop = 0.17
        static let legWidth = 0.06
        static let footHalfWidth = 0.072
        static let footHalfHeight = 0.032
        /// The feet point a little outwards: turned this many degrees and moved this far out.
        static let footTurn = 10.0
        static let footOutset = 0.012
        /// Two lines on each foot hint at the webs between its toes, a little darker than the foot;
        /// in the foot's frame, the right line's ends (the left one is its mirror image).
        static let webStart = CGPoint(x: 0.012, y: -0.011)
        static let webEnd = CGPoint(x: 0.024, y: 0.019)
        static let webWidth = 0.008
        static let webShadow = Color.black.opacity(0.18)
    }

    /// The outline is stroked on the flipper's edge and the fill covers its inner half, so only a
    /// thin darker line shows outside, like the dino's tail.
    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            let flipper = Self.flipper(along: arm)
            context.stroke(flipper, with: .color(look.outline), style: StrokeStyle(lineWidth: 2 * Sketch.edgeWidth, lineJoin: .round))
            context.fill(flipper, with: .color(look.coat))
            Sketch.circle(at: arm.root, radius: Limbs.shoulderRadius, color: look.coat, in: context)
        }
    }

    /// A stiff flipper (I-038): one paddle, always as long however the arm bends, so it never
    /// bends at an elbow like a person's arm. Wide near the shoulder, tapering to a rounded tip;
    /// which way it points is `flipperDirection(along:)`.
    static func flipper(along arm: HumanoidSkeleton.LimbPoints) -> Path {
        let along = flipperDirection(along: arm)
        let across = CGPoint(x: -along.y, y: along.x)
        func point(_ distance: Double, _ offset: Double) -> CGPoint {
            CGPoint(
                x: arm.root.x + along.x * distance + across.x * offset,
                y: arm.root.y + along.y * distance + across.y * offset
            )
        }
        let length = Limbs.flipperLength
        let bulge = length * Limbs.flipperBulgeAlong
        var path = Path()
        path.move(to: point(0, Limbs.flipperRootHalfWidth))
        path.addQuadCurve(to: point(length, Limbs.flipperTipHalfWidth), control: point(bulge, Limbs.flipperBulge))
        path.addQuadCurve(to: point(length, -Limbs.flipperTipHalfWidth), control: point(length + 2 * Limbs.flipperTipHalfWidth, 0))
        path.addQuadCurve(to: point(0, -Limbs.flipperRootHalfWidth), control: point(bulge, -Limbs.flipperBulge))
        path.addQuadCurve(to: point(0, Limbs.flipperRootHalfWidth), control: point(-2 * Limbs.flipperRootHalfWidth, 0))
        path.closeSubpath()
        return path
    }

    /// Which way a flipper points (I-039): along the upper arm, turned towards the forearm, the
    /// upper arm counting more (`flipperUpperArmWeight`). It follows the hand without ever pointing
    /// straight at it, so when the hand passes the shoulder (the clap folds it there, I-018) it
    /// turns smoothly instead of flipping round, as pointing at the hand did. A segment too short
    /// to point anywhere (an arm reaching straight at the viewer as the dancer turns) takes the
    /// other's direction, or straight down, so the outline never breaks.
    static func flipperDirection(along arm: HumanoidSkeleton.LimbPoints) -> CGPoint {
        let down = CGPoint(x: 0, y: 1)
        let upper = direction(from: arm.root, to: arm.joint) ?? direction(from: arm.joint, to: arm.tip) ?? down
        let lower = direction(from: arm.joint, to: arm.tip) ?? upper
        let weight = Limbs.flipperUpperArmWeight
        return unit(CGPoint(x: weight * upper.x + lower.x, y: weight * upper.y + lower.y)) ?? upper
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

    /// Where a leg starts: below its hip joint, inside the body, so the leg's top never shows
    /// (`PenguinDrawingTests`).
    static func legTop(of leg: HumanoidSkeleton.LimbPoints) -> CGPoint {
        CGPoint(x: leg.root.x, y: leg.root.y + Limbs.legTopDrop)
    }

    /// Short orange legs, straight from under the body to the ankle with no knee (I-038): a bird's
    /// legs, not trousers. Drawn before the body, which covers their tops.
    private func drawLegs(in context: GraphicsContext) {
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.stroke([Self.legTop(of: leg), leg.tip], width: Limbs.legWidth, color: look.beak, in: context)
        }
    }

    /// Wide orange webbed feet pointing a little outwards, whose soles sit where Bau's round feet
    /// touch the ground, like the others' shoes and paws, so jumps and crouches land the same.
    /// Drawn over the body, so a foot lifted in front of it shows.
    private func drawFeet(in context: GraphicsContext) {
        let footDrop = HumanoidSkeleton.Proportion.footRadius - Limbs.footHalfHeight
        for (leg, outward) in [(skeleton.leftLeg, 1.0), (skeleton.rightLeg, -1.0)] {
            let center = CGPoint(x: leg.tip.x + outward * Limbs.footOutset, y: leg.tip.y + footDrop)
            let foot = Sketch.frame(context, at: center, tilt: outward * Limbs.footTurn)
            Sketch.ellipse(at: .zero, radiusX: Limbs.footHalfWidth, radiusY: Limbs.footHalfHeight, color: look.beak, in: foot)
            for side in [-1.0, 1.0] {
                let start = CGPoint(x: side * Limbs.webStart.x, y: Limbs.webStart.y)
                let end = CGPoint(x: side * Limbs.webEnd.x, y: Limbs.webEnd.y)
                Sketch.stroke([start, end], width: Limbs.webWidth, color: Limbs.webShadow, in: foot)
            }
        }
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        /// One bowling pin from the scarf down (I-038): as wide as the head where the scarf hides
        /// the join, widest low down and rounded at the bottom, with no shoulders. The skeleton's
        /// legs are the same for every avatar; the body covers the hips and most of the legs, so
        /// only short legs show below it.
        static var pin: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: -0.34))
            path.addCurve(to: CGPoint(x: 0.185, y: 0.02), control1: CGPoint(x: 0.125, y: -0.34), control2: CGPoint(x: 0.185, y: -0.17))
            path.addCurve(to: CGPoint(x: 0, y: 0.23), control1: CGPoint(x: 0.185, y: 0.16), control2: CGPoint(x: 0.12, y: 0.23))
            path.addCurve(to: CGPoint(x: -0.185, y: 0.02), control1: CGPoint(x: -0.12, y: 0.23), control2: CGPoint(x: -0.185, y: 0.16))
            path.addCurve(to: CGPoint(x: 0, y: -0.34), control1: CGPoint(x: -0.185, y: -0.17), control2: CGPoint(x: -0.125, y: -0.34))
            path.closeSubpath()
            return path
        }

        static let bellyCenter = CGPoint(x: 0, y: 0.02)
        static let bellyHalfWidth = 0.14
        static let bellyHalfHeight = 0.185
    }

    /// The body's outline in its own frame (origin at the hip, upright), for the tests.
    static var bodyOutline: Path {
        Torso.pin
    }

    private func drawBody(in body: GraphicsContext, isFacingFront: Bool) {
        body.fill(Torso.pin, with: .color(look.coat))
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
