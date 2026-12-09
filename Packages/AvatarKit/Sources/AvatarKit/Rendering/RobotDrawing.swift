import SwiftUI

/// The robot: a silver head with a dark screen for a face, glowing eyes and a smile, an antenna
/// with a bulb, and a disc on each side of its head; a boxy body with a heart on its chest;
/// silver arms and legs with bolts at the joints, round hands and boxy feet. Its body is the
/// skin's main colour; the heart and the bulb are its second colour.
///
/// Drawn back to front like the others: legs and feet, the body, the head, the arms.
/// Its head is a short upright cylinder: it keeps its outline from every side as the robot
/// turns, and the screen slides across it, cut off at its edge (I-020).
struct RobotDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: RobotLook
    let skin: Skin

    /// How far above the head's centre the antenna's bulb reaches; a portrait keeps it in the
    /// frame (`FigureLayoutTests`).
    static var antennaReach: Double {
        Head.bulbHeight + Head.bulbRadius
    }

    /// How far to the side of the head's centre the discs reach, facing the viewer; a portrait
    /// keeps them in the frame (`FigureLayoutTests`).
    static var discReach: Double {
        Head.discDistance + Head.discRadius
    }

    func draw(in context: GraphicsContext, turn: Turn) {
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        drawLegs(in: context)
        drawBody(in: Sketch.frame(context, at: skeleton.hip, tilt: tilt), isFacingFront: turn.isFacingFront)
        drawHead(in: Sketch.frame(context, at: skeleton.head, tilt: tilt), turn: turn)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    /// A rectangle with rounded corners.
    private static func box(_ rect: CGRect, corner: Double) -> Path {
        Path(roundedRect: rect, cornerRadius: corner)
    }

    // MARK: - Limbs

    private enum Limbs {
        static let legWidth = 0.075
        static let armWidth = 0.062
        static let shoulderRadius = 0.042
        static let jointRadius = 0.03
        static let handRadius = 0.04
        static let footWidth = 0.13
        static let footHeight = 0.075
        static let footCorner = 0.025
    }

    /// Legs with a bolt at the knee and a boxy foot. The sole sits where Bau's round foot touches
    /// the ground, like the others' shoes and paws, so jumps and crouches land the same.
    private func drawLegs(in context: GraphicsContext) {
        let sole = HumanoidSkeleton.Proportion.footRadius
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.limb(leg, width: Limbs.legWidth, color: look.metal, in: context)
            Sketch.circle(at: leg.joint, radius: Limbs.jointRadius, color: look.bolts, in: context)
            let foot = CGRect(
                x: leg.tip.x - Limbs.footWidth / 2,
                y: leg.tip.y + sole - Limbs.footHeight,
                width: Limbs.footWidth,
                height: Limbs.footHeight
            )
            context.fill(Self.box(foot, corner: Limbs.footCorner), with: .color(look.bolts))
        }
    }

    /// The shoulder bolt first, then the arm and the elbow bolt, then the hand, so a hand in
    /// front of the shoulder stays visible.
    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            Sketch.circle(at: arm.root, radius: Limbs.shoulderRadius, color: look.bolts, in: context)
            Sketch.limb(arm, width: Limbs.armWidth, color: look.metal, in: context)
            Sketch.circle(at: arm.joint, radius: Limbs.jointRadius, color: look.bolts, in: context)
            Sketch.circle(at: arm.tip, radius: Limbs.handRadius, color: look.bolts, in: context)
        }
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        /// Reaches into the head, so no gap opens between them when the robot leans and turns.
        static let neck: [CGPoint] = [CGPoint(x: 0, y: -0.26), CGPoint(x: 0, y: -0.33)]
        static let neckWidth = 0.07
        static let shell = CGRect(x: -0.12, y: -0.29, width: 0.24, height: 0.25)
        static let shellCorner = 0.035
        static let panel = CGRect(x: -0.065, y: -0.235, width: 0.13, height: 0.11)
        static let panelCorner = 0.022

        /// A heart in the middle of the panel.
        static var heart: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: -0.147))
            path.addCurve(
                to: CGPoint(x: 0, y: -0.198),
                control1: CGPoint(x: -0.058, y: -0.178),
                control2: CGPoint(x: -0.03, y: -0.226)
            )
            path.addCurve(
                to: CGPoint(x: 0, y: -0.147),
                control1: CGPoint(x: 0.03, y: -0.226),
                control2: CGPoint(x: 0.058, y: -0.178)
            )
            path.closeSubpath()
            return path
        }
    }

    /// The hips and neck in the bolts' colour, the body over them; the panel and the heart on the
    /// chest only show from the front.
    private func drawBody(in body: GraphicsContext, isFacingFront: Bool) {
        Sketch.stroke(Torso.neck, width: Torso.neckWidth, color: look.bolts, in: body)
        Garment.fill(Garment.hips, cornerRadius: Garment.hipsCorner, color: look.bolts, in: body)
        body.fill(Self.box(Torso.shell, corner: Torso.shellCorner), with: .color(skin.primary))
        if isFacingFront {
            body.fill(Self.box(Torso.panel, corner: Torso.panelCorner), with: .color(look.metal))
            body.fill(Torso.heart, with: .color(skin.secondary))
        }
    }

    // MARK: - Head (origin at the head's centre, upright)

    private enum Head {
        static let halfWidth = 0.125
        static let halfHeight = 0.105
        static let corner = 0.05
        static let screen = CGRect(x: -0.095, y: -0.065, width: 0.19, height: 0.125)
        static let screenCorner = 0.045
        static let eyeOffset = CGPoint(x: 0.042, y: -0.012)
        static let eyeRadius = 0.026
        /// A white sparkle in the top of each eye, towards the viewer's left.
        static let sparkleOffset = CGPoint(x: -0.009, y: -0.009)
        static let sparkleRadius = 0.008
        static let smileWidth = 0.012
        static let antenna: [CGPoint] = [CGPoint(x: 0, y: -0.09), CGPoint(x: 0, y: -0.135)]
        static let antennaWidth = 0.014
        /// How far above the head's centre the bulb's centre is.
        static let bulbHeight = 0.14
        static let bulbRadius = 0.02
        /// How far the discs' centres are from the head's centre, level with it; the one on the
        /// robot's left is on the viewer's right.
        static let discDistance = 0.128
        static let discRadius = 0.03
        static let discBoltRadius = 0.012
        /// The discs sit on the sides of the head, level with the face: in front of it from the
        /// front and from behind, the far one behind it side on.
        static let discDepth = 0.0

        static var shape: Path {
            RobotDrawing.box(CGRect(x: -halfWidth, y: -halfHeight, width: halfWidth * 2, height: halfHeight * 2), corner: corner)
        }

        static var smile: Path {
            var path = Path()
            path.move(to: CGPoint(x: -0.032, y: 0.022))
            path.addQuadCurve(to: CGPoint(x: 0.032, y: 0.022), control: CGPoint(x: 0, y: 0.052))
            return path
        }
    }

    /// The antenna rises from behind the top of the head. The far disc goes behind the head.
    private func drawHead(in frame: GraphicsContext, turn: Turn) {
        let head = turn.roundHead(frame)
        let allSides = [-1.0, 1.0]
        Sketch.stroke(Head.antenna, width: Head.antennaWidth, color: look.bolts, in: head)
        Sketch.circle(at: CGPoint(x: 0, y: -Head.bulbHeight), radius: Head.bulbRadius, color: skin.secondary, in: head)
        drawDiscs(on: allSides.filter { !turn.isInFront(side: $0, depth: Head.discDepth) }, turn: turn, in: head)
        head.fill(Head.shape, with: .color(look.metal))
        drawDiscs(on: allSides.filter { turn.isInFront(side: $0, depth: Head.discDepth) }, turn: turn, in: head)
        var clipped = head
        clipped.clip(to: Head.shape)
        if let face = turn.face(on: clipped, radius: Head.halfWidth) {
            drawFace(in: face)
        }
    }

    /// The discs move in towards the middle as the head turns but keep their size, like the
    /// boy's ears: side on, the near one is seen whole, in the middle of the head.
    private func drawDiscs(on sides: [Double], turn: Turn, in head: GraphicsContext) {
        for side in sides {
            let center = CGPoint(x: Head.discDistance * side * turn.headSideScale, y: 0)
            Sketch.circle(at: center, radius: Head.discRadius, color: look.bolts, in: head)
            Sketch.circle(at: center, radius: Head.discBoltRadius, color: look.metal, in: head)
        }
    }

    /// The screen, the glowing eyes with a sparkle each, and the smile.
    private func drawFace(in face: GraphicsContext) {
        face.fill(Self.box(Head.screen, corner: Head.screenCorner), with: .color(look.screen))
        for side in [-1.0, 1.0] {
            let eye = CGPoint(x: Head.eyeOffset.x * side, y: Head.eyeOffset.y)
            let sparkle = CGPoint(x: eye.x + Head.sparkleOffset.x, y: eye.y + Head.sparkleOffset.y)
            Sketch.circle(at: eye, radius: Head.eyeRadius, color: look.glow, in: face)
            Sketch.circle(at: sparkle, radius: Head.sparkleRadius, color: .white, in: face)
        }
        face.stroke(
            Head.smile,
            with: .color(look.glow),
            style: StrokeStyle(lineWidth: Head.smileWidth, lineCap: .round)
        )
    }
}
