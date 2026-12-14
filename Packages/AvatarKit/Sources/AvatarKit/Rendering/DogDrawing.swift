import SwiftUI

/// The dog, standing up to dance: golden fur, floppy ears, a patch round one eye, a muzzle with
/// its tongue out, and a tail. It wears a T-shirt in the skin's main colour and a neckerchief in
/// its second colour.
///
/// Drawn back to front like the children: legs and paws, the clothed body, the head, the arms.
/// The tail peeks out from behind the body; seen from behind (mid-spin) it is in front of it.
struct DogDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: DogLook
    let skin: Skin

    func draw(in context: GraphicsContext, turn: Turn) {
        let isFacingFront = turn.isFacingFront
        let body = Sketch.frame(context, at: skeleton.hip, tilt: tilt)
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        if isFacingFront {
            drawTail(in: body)
        }
        drawLegs(in: context)
        drawBody(in: body, isFacingFront: isFacingFront)
        if !isFacingFront {
            drawTail(in: body)
        }
        drawHead(in: Sketch.frame(context, at: skeleton.head, tilt: tilt), turn: turn)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    // MARK: - Limbs

    private enum Limbs {
        static let legWidth = 0.075
        static let armWidth = 0.062
        static let pawRadius = 0.04
        static let footHalfWidth = 0.062
        static let footHalfHeight = 0.045
    }

    private func drawLegs(in context: GraphicsContext) {
        // The paw's sole sits where Bau's round foot touches the ground, like the children's shoes.
        let footDrop = HumanoidSkeleton.Proportion.footRadius - Limbs.footHalfHeight
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.limb(leg, width: Limbs.legWidth, color: look.fur, in: context)
            Sketch.ellipse(
                at: CGPoint(x: leg.tip.x, y: leg.tip.y + footDrop),
                radiusX: Limbs.footHalfWidth,
                radiusY: Limbs.footHalfHeight,
                color: look.muzzle,
                in: context
            )
        }
    }

    /// Upper arm and sleeve first, then forearm and paw, so a paw in front of the shoulder
    /// stays visible. The sleeve has a thin darker edge, like the T-shirt (I-034); the arm has none.
    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            Sketch.stroke([arm.root, arm.joint], width: Limbs.armWidth, color: look.fur, in: context)
            Garment.sleeve(on: arm, width: Garment.sleeveWidth, color: skin.primary, edge: skin.shade, in: context)
            Sketch.stroke([arm.joint, arm.tip], width: Limbs.armWidth, color: look.fur, in: context)
            Sketch.circle(at: arm.tip, radius: Limbs.pawRadius, color: look.muzzle, in: context)
        }
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        static let tailWidth = 0.045
        static let tailTip = CGPoint(x: 0.20, y: -0.19)
        static let tailTipRadius = 0.028

        /// From behind the hips, out to the dog's left and curling up.
        static var tail: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0.03, y: -0.05))
            path.addQuadCurve(to: tailTip, control: CGPoint(x: 0.21, y: -0.05))
            return path
        }

        /// A triangle knotted at the neck, over the T-shirt.
        static var neckerchief: Path {
            var path = Path()
            path.move(to: CGPoint(x: -0.085, y: -0.28))
            path.addLine(to: CGPoint(x: 0.085, y: -0.28))
            path.addQuadCurve(to: CGPoint(x: 0, y: -0.175), control: CGPoint(x: 0.03, y: -0.22))
            path.addQuadCurve(to: CGPoint(x: -0.085, y: -0.28), control: CGPoint(x: -0.03, y: -0.22))
            path.closeSubpath()
            return path
        }
    }

    private func drawBody(in body: GraphicsContext, isFacingFront: Bool) {
        Garment.fill(Garment.hips, cornerRadius: Garment.hipsCorner, color: look.fur, in: body)
        Garment.drawTShirt(color: skin.primary, edge: skin.shade, in: body)
        if isFacingFront {
            body.fill(Torso.neckerchief, with: .color(skin.secondary))
        }
    }

    private func drawTail(in body: GraphicsContext) {
        body.stroke(Torso.tail, with: .color(look.fur), style: StrokeStyle(lineWidth: Torso.tailWidth, lineCap: .round))
        Sketch.circle(at: Torso.tailTip, radius: Torso.tailTipRadius, color: look.muzzle, in: body)
    }

    // MARK: - Head (origin at the head's centre, upright)

    private enum Head {
        static let radius = HumanoidSkeleton.Proportion.headRadius
        static let patch = CGPoint(x: 0.048, y: -0.02)
        static let patchHalfWidth = 0.042
        static let patchHalfHeight = 0.038
        static let muzzle = CGPoint(x: 0, y: 0.052)
        static let muzzleHalfWidth = 0.072
        static let muzzleHalfHeight = 0.05
        static let tongue = CGPoint(x: 0.006, y: 0.083)
        static let tongueHalfWidth = 0.017
        static let tongueHalfHeight = 0.021
        static let tongueColor = Color(red: 0.95, green: 0.45, blue: 0.50)
        static let nose = CGPoint(x: 0, y: 0.026)
        static let noseHalfWidth = 0.03
        static let noseHalfHeight = 0.021
        static let mouthWidth = 0.012
        /// Where an ear hangs from, on the dog's left; the right ear is its mirror image.
        static let earRoot = CGPoint(x: 0.105, y: -0.06)
        /// How far the ears swing out from hanging straight down, in degrees.
        static let earSwing = 20.0
        static let earCenter = CGPoint(x: 0, y: 0.07)
        static let earHalfWidth = 0.042
        static let earHalfHeight = 0.085
        /// The ears hang level with the face: on top of the head from the front and from behind.
        static let earDepth = 0.0

        /// A line down from the nose that splits into a smile on each side.
        static var mouth: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: 0.045))
            path.addLine(to: CGPoint(x: 0, y: 0.062))
            path.move(to: CGPoint(x: -0.034, y: 0.058))
            path.addQuadCurve(to: CGPoint(x: 0, y: 0.062), control: CGPoint(x: -0.016, y: 0.078))
            path.addQuadCurve(to: CGPoint(x: 0.034, y: 0.058), control: CGPoint(x: 0.016, y: 0.078))
            return path
        }
    }

    /// The head stays round as the dog turns; the face slides across it, the snout sticking out
    /// side on (I-020). The far ear goes behind the head.
    private func drawHead(in frame: GraphicsContext, turn: Turn) {
        let head = turn.roundHead(frame)
        let allSides = [-1.0, 1.0]
        drawEars(on: allSides.filter { !turn.isInFront(side: $0, depth: Head.earDepth) }, turn: turn, in: head)
        Sketch.circle(at: .zero, radius: Head.radius, color: look.fur, in: head)
        if let face = turn.face(on: head, radius: Head.radius) {
            Sketch.ellipse(at: Head.patch, radiusX: Head.patchHalfWidth, radiusY: Head.patchHalfHeight, color: look.markings, in: face)
            Sketch.ellipse(at: Head.muzzle, radiusX: Head.muzzleHalfWidth, radiusY: Head.muzzleHalfHeight, color: look.muzzle, in: face)
            Sketch.ellipse(at: Head.tongue, radiusX: Head.tongueHalfWidth, radiusY: Head.tongueHalfHeight, color: Head.tongueColor, in: face)
            Sketch.eyes(ink: skin.ink, in: face)
            Sketch.ellipse(at: Head.nose, radiusX: Head.noseHalfWidth, radiusY: Head.noseHalfHeight, color: skin.ink, in: face)
            face.stroke(
                Head.mouth,
                with: .color(skin.ink),
                style: StrokeStyle(lineWidth: Head.mouthWidth, lineCap: .round, lineJoin: .round)
            )
        }
        drawEars(on: allSides.filter { turn.isInFront(side: $0, depth: Head.earDepth) }, turn: turn, in: head)
    }

    /// The ears hang over the sides of the head, from the front and from behind. They move in
    /// towards the middle as the head turns but keep their size: side on, the near one is seen
    /// whole, over the side of the head.
    private func drawEars(on sides: [Double], turn: Turn, in head: GraphicsContext) {
        for side in sides {
            let placement = side * turn.headSideScale
            let root = CGPoint(x: Head.earRoot.x * placement, y: Head.earRoot.y)
            let ear = Sketch.frame(head, at: root, tilt: -Head.earSwing * placement)
            Sketch.ellipse(at: Head.earCenter, radiusX: Head.earHalfWidth, radiusY: Head.earHalfHeight, color: look.markings, in: ear)
        }
    }
}
