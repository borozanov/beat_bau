import SwiftUI

/// The cat, standing up to dance: black and white ("tuxedo") fur, pointy ears, a white muzzle
/// and blaze, whiskers and a long tail with a white tip. It wears a dress in the skin's main
/// colour and a bow on its head in its second colour.
///
/// Drawn back to front like the dog: legs and paws, the dressed body, the head, the arms.
/// The tail curls up from behind the body; seen from behind (mid-spin) it is in front of it.
struct CatDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: CatLook
    let skin: Skin

    func draw(in context: GraphicsContext, turn: Turn) {
        let isFacingFront = turn.isFacingFront
        let body = Sketch.frame(context, at: skeleton.hip, tilt: tilt)
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        if isFacingFront {
            drawTail(in: body)
        }
        drawLegs(in: context)
        drawBody(in: body)
        if !isFacingFront {
            drawTail(in: body)
        }
        drawHead(in: Sketch.frame(context, at: skeleton.head, tilt: tilt), turn: turn)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    // MARK: - Limbs

    private enum Limbs {
        static let legWidth = 0.07
        static let armWidth = 0.058
        static let pawRadius = 0.04
        static let footHalfWidth = 0.06
        static let footHalfHeight = 0.045
    }

    private func drawLegs(in context: GraphicsContext) {
        // The paw's sole sits where Bau's round foot touches the ground, like the dog's paws.
        let footDrop = HumanoidSkeleton.Proportion.footRadius - Limbs.footHalfHeight
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.limb(leg, width: Limbs.legWidth, color: look.fur, in: context)
            Sketch.ellipse(
                at: CGPoint(x: leg.tip.x, y: leg.tip.y + footDrop),
                radiusX: Limbs.footHalfWidth,
                radiusY: Limbs.footHalfHeight,
                color: look.white,
                in: context
            )
        }
    }

    /// Upper arm and sleeve first, then forearm and paw, so a paw in front of the shoulder
    /// stays visible. The sleeve has a thin darker edge, like the dress (I-034); the arm has none.
    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            Sketch.stroke([arm.root, arm.joint], width: Limbs.armWidth, color: look.fur, in: context)
            Garment.sleeve(on: arm, width: Garment.puffedSleeveWidth, color: skin.primary, edge: skin.shade, in: context)
            Sketch.stroke([arm.joint, arm.tip], width: Limbs.armWidth, color: look.fur, in: context)
            Sketch.circle(at: arm.tip, radius: Limbs.pawRadius, color: look.white, in: context)
        }
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        static let neck: [CGPoint] = [CGPoint(x: 0, y: -0.25), CGPoint(x: 0, y: -0.32)]
        static let neckWidth = 0.06
        static let tailWidth = 0.038
        static let tailTip = CGPoint(x: 0.25, y: -0.3)
        static let tailTipRadius = 0.024

        /// From behind the hips, out to the cat's left, then curling up well clear of the arm,
        /// so the black tail doesn't merge with the black arm hanging beside it.
        static var tail: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0.03, y: -0.05))
            path.addQuadCurve(to: CGPoint(x: 0.28, y: -0.14), control: CGPoint(x: 0.28, y: -0.02))
            path.addQuadCurve(to: tailTip, control: CGPoint(x: 0.31, y: -0.24))
            return path
        }
    }

    private func drawBody(in body: GraphicsContext) {
        Sketch.stroke(Torso.neck, width: Torso.neckWidth, color: look.fur, in: body)
        Garment.drawDress(color: skin.primary, edge: skin.shade, in: body)
    }

    private func drawTail(in body: GraphicsContext) {
        body.stroke(Torso.tail, with: .color(look.fur), style: StrokeStyle(lineWidth: Torso.tailWidth, lineCap: .round))
        Sketch.circle(at: Torso.tailTip, radius: Torso.tailTipRadius, color: look.white, in: body)
    }

    // MARK: - Head (origin at the head's centre, upright)

    private enum Head {
        static let radius = HumanoidSkeleton.Proportion.headRadius
        /// How far above the head's centre the ear tips reach; a portrait keeps them in the frame
        /// (`FigureLayoutTests`).
        static let earTipHeight = 0.155

        /// The cat's left ear (on the viewer's right); the other ear is its mirror image.
        static let ear: [CGPoint] = [
            CGPoint(x: 0.112, y: -0.035), CGPoint(x: 0.095, y: -earTipHeight), CGPoint(x: 0.03, y: -0.105),
        ]
        static let innerEar: [CGPoint] = [
            CGPoint(x: 0.094, y: -0.065), CGPoint(x: 0.088, y: -0.13), CGPoint(x: 0.052, y: -0.1),
        ]
        static let muzzle = CGPoint(x: 0, y: 0.05)
        static let muzzleHalfWidth = 0.07
        static let muzzleHalfHeight = 0.052
        /// The white stripe from the muzzle up between the eyes.
        static let blaze: [CGPoint] = [CGPoint(x: -0.03, y: 0.03), CGPoint(x: 0, y: -0.04), CGPoint(x: 0.03, y: 0.03)]
        static let nose: [CGPoint] = [CGPoint(x: -0.018, y: 0.02), CGPoint(x: 0.018, y: 0.02), CGPoint(x: 0, y: 0.038)]
        static let mouthWidth = 0.011
        static let whiskerWidth = 0.006
        static let whiskerColor = Color(white: 0.78)
        /// Where the whiskers start and end on the cat's left; the right side mirrors them.
        static let whiskerRoots: [CGPoint] = [CGPoint(x: 0.06, y: 0.038), CGPoint(x: 0.065, y: 0.05), CGPoint(x: 0.06, y: 0.062)]
        static let whiskerTips: [CGPoint] = [CGPoint(x: 0.17, y: 0.015), CGPoint(x: 0.175, y: 0.05), CGPoint(x: 0.17, y: 0.085)]
        /// The bow sits at the base of the cat's right ear (on the viewer's left).
        static let bowKnot = CGPoint(x: -0.06, y: -0.1)
        static let bowWingSpan = 0.048
        static let bowWingHalfHeight = 0.03
        static let bowKnotRadius = 0.016
        /// The bow is on the cat's right.
        static let bowSide = -1.0
        /// Ears and bow sit on top of the head, level with the face: in front from the front
        /// and from behind.
        static let topDepth = 0.0

        /// A line down from the nose that splits into a small smile on each side.
        static var mouth: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: 0.038))
            path.addLine(to: CGPoint(x: 0, y: 0.05))
            path.move(to: CGPoint(x: -0.028, y: 0.048))
            path.addQuadCurve(to: CGPoint(x: 0, y: 0.05), control: CGPoint(x: -0.014, y: 0.064))
            path.addQuadCurve(to: CGPoint(x: 0.028, y: 0.048), control: CGPoint(x: 0.014, y: 0.064))
            return path
        }
    }

    /// The head stays round as the cat turns; the face slides across it, muzzle and whiskers
    /// sticking out side on (I-020). The far ear, and the bow when it's on the far side, go
    /// behind the head.
    private func drawHead(in frame: GraphicsContext, turn: Turn) {
        let head = turn.roundHead(frame)
        let sides = turn.headSides(head)
        let allSides = [-1.0, 1.0]
        let bowInFront = turn.isInFront(side: Head.bowSide, depth: Head.topDepth)
        drawEars(on: allSides.filter { !turn.isInFront(side: $0, depth: Head.topDepth) }, turn: turn, in: sides)
        if !bowInFront {
            drawBow(in: sides)
        }
        Sketch.circle(at: .zero, radius: Head.radius, color: look.fur, in: head)
        drawEars(on: allSides.filter { turn.isInFront(side: $0, depth: Head.topDepth) }, turn: turn, in: sides)
        if let face = turn.face(on: head, radius: Head.radius) {
            drawFace(in: face, sides: allSides)
        }
        if bowInFront {
            drawBow(in: sides)
        }
    }

    private func drawEars(on sides: [Double], turn: Turn, in head: GraphicsContext) {
        for side in sides {
            head.fill(Self.polygon(Head.ear, side: side), with: .color(look.fur))
            if turn.isFacingFront {
                head.fill(Self.polygon(Head.innerEar, side: side), with: .color(look.nose))
            }
        }
    }

    private func drawFace(in head: GraphicsContext, sides: [Double]) {
        Sketch.ellipse(at: Head.muzzle, radiusX: Head.muzzleHalfWidth, radiusY: Head.muzzleHalfHeight, color: look.white, in: head)
        head.fill(Self.polygon(Head.blaze, side: 1), with: .color(look.white))
        Sketch.eyes(ink: skin.ink, in: head)
        head.fill(Self.polygon(Head.nose, side: 1), with: .color(look.nose))
        head.stroke(
            Head.mouth,
            with: .color(skin.ink),
            style: StrokeStyle(lineWidth: Head.mouthWidth, lineCap: .round, lineJoin: .round)
        )
        for side in sides {
            for (root, tip) in zip(Head.whiskerRoots, Head.whiskerTips) {
                Sketch.stroke(
                    [CGPoint(x: root.x * side, y: root.y), CGPoint(x: tip.x * side, y: tip.y)],
                    width: Head.whiskerWidth,
                    color: Head.whiskerColor,
                    in: head
                )
            }
        }
    }

    /// Two triangles meeting at a round knot, in the skin's second colour. Seen from the front
    /// and from behind.
    private func drawBow(in head: GraphicsContext) {
        let knot = Head.bowKnot
        for side in [-1.0, 1.0] {
            let wing = [
                knot,
                CGPoint(x: knot.x + Head.bowWingSpan * side, y: knot.y - Head.bowWingHalfHeight),
                CGPoint(x: knot.x + Head.bowWingSpan * side, y: knot.y + Head.bowWingHalfHeight),
            ]
            head.fill(Self.polygon(wing, side: 1), with: .color(skin.secondary))
        }
        Sketch.circle(at: knot, radius: Head.bowKnotRadius, color: skin.secondary, in: head)
    }

    /// A closed shape through `points`, mirrored left to right when `side` is -1.
    private static func polygon(_ points: [CGPoint], side: Double) -> Path {
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.x * side, y: $0.y) })
        path.closeSubpath()
        return path
    }
}
