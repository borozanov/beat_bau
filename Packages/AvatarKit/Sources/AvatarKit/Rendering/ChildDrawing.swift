import SwiftUI

/// A child on the humanoid skeleton: skin, hair and clothes. The skin's colours are the clothes;
/// the look (`ChildLook`) decides the hair, the cut of the clothes and the colours a skin keeps.
///
/// Drawn back to front: legs and shoes, the clothed body, the head with its hair, then the arms,
/// so raised arms pass in front of the head like Bau's do.
struct ChildDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: ChildLook
    let skin: Skin

    func draw(in context: GraphicsContext, turn: Turn) {
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        drawLegs(in: context)
        drawBody(in: Sketch.frame(context, at: skeleton.hip, tilt: tilt))
        drawHead(in: Sketch.frame(context, at: skeleton.head, tilt: tilt), turn: turn)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    // MARK: - Limbs

    private enum Limbs {
        static let legWidth = 0.068
        static let armWidth = 0.056
        static let handRadius = 0.037
        static let shoeHalfWidth = 0.062
        static let shoeHalfHeight = 0.045
        /// How much of the thigh the shorts cover.
        static let shortsLength = 0.6
        static let shortsWidth = 0.095
    }

    private func drawLegs(in context: GraphicsContext) {
        // The sole sits where Bau's round foot touches the ground, so jumps and crouches land right.
        let shoeDrop = HumanoidSkeleton.Proportion.footRadius - Limbs.shoeHalfHeight
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.limb(leg, width: Limbs.legWidth, color: look.skinTone, in: context)
            if look.clothes == .shirtAndShorts {
                let hem = Sketch.point(Limbs.shortsLength, from: leg.root, to: leg.joint)
                Sketch.stroke([leg.root, hem], width: Limbs.shortsWidth, color: skin.secondary, in: context)
            }
            Sketch.ellipse(
                at: CGPoint(x: leg.tip.x, y: leg.tip.y + shoeDrop),
                radiusX: Limbs.shoeHalfWidth,
                radiusY: Limbs.shoeHalfHeight,
                color: look.shoes,
                in: context
            )
        }
    }

    /// Upper arm and sleeve first, then forearm and hand, so a hand in front of the shoulder
    /// stays visible. The sleeve has a thin darker edge, like the dress and the T-shirt (I-034);
    /// the arm has none.
    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        let sleeveWidth = look.clothes == .dress ? Garment.puffedSleeveWidth : Garment.sleeveWidth
        for arm in arms {
            Sketch.stroke([arm.root, arm.joint], width: Limbs.armWidth, color: look.skinTone, in: context)
            Garment.sleeve(on: arm, width: sleeveWidth, color: skin.primary, edge: skin.shade, in: context)
            Sketch.stroke([arm.joint, arm.tip], width: Limbs.armWidth, color: look.skinTone, in: context)
            Sketch.circle(at: arm.tip, radius: Limbs.handRadius, color: look.skinTone, in: context)
        }
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        static let neck: [CGPoint] = [CGPoint(x: 0, y: -0.25), CGPoint(x: 0, y: -0.32)]
        static let neckWidth = 0.055
        static let sash = CGRect(x: -0.092, y: -0.125, width: 0.184, height: 0.035)
        static let sashCorner = 0.015
    }

    private func drawBody(in body: GraphicsContext) {
        Sketch.stroke(Torso.neck, width: Torso.neckWidth, color: look.skinTone, in: body)
        switch look.clothes {
        case .shirtAndShorts:
            Garment.fill(Garment.hips, cornerRadius: Garment.hipsCorner, color: skin.secondary, in: body)
            Garment.drawTShirt(color: skin.primary, edge: skin.shade, in: body)
        case .dress:
            Garment.drawDress(color: skin.primary, edge: skin.shade, in: body)
            Garment.fill(Torso.sash, cornerRadius: Torso.sashCorner, color: skin.secondary, in: body)
        }
    }

    // MARK: - Head (origin at the head's centre, upright; the face is drawn by `Sketch.face`)

    private enum Head {
        static let radius = HumanoidSkeleton.Proportion.headRadius
        /// From behind, the hair covers the whole head and a little more.
        static let backOfHeadRadius = radius + 0.008
        /// The face is cut off at the hair's outline as it slides round the head.
        static let faceClipRadius = 0.125
        /// Ears and pigtails sit behind the face: hidden behind the head from the front.
        static let sideFeatureDepth = -0.3
        /// The pigtails' ties sit level with the face: on top of the head from the front.
        static let tieDepth = 0.0
        static let earOffset = CGPoint(x: 0.112, y: 0.01)
        static let earRadius = 0.027
        static let cheekOffset = CGPoint(x: 0.068, y: 0.028)
        static let cheekRadius = 0.02
        static let cheekColor = Color(red: 1.0, green: 0.45, blue: 0.50).opacity(0.35)
        static let pigtailOffset = CGPoint(x: 0.155, y: 0.035)
        static let pigtailHalfWidth = 0.05
        static let pigtailHalfHeight = 0.075
        static let tieOffset = CGPoint(x: 0.125, y: -0.012)
        static let tieRadius = 0.026

        /// Short hair: over the top of the head, with a fringe of three points above the eyes.
        static var shortHair: Path {
            var path = Path()
            path.addLines(Sketch.arc(center: .zero, radius: 0.123, from: 175, to: 365))
            path.addLine(to: CGPoint(x: 0.10, y: -0.04))
            path.addQuadCurve(to: CGPoint(x: 0.035, y: -0.052), control: CGPoint(x: 0.075, y: -0.095))
            path.addQuadCurve(to: CGPoint(x: -0.03, y: -0.052), control: CGPoint(x: 0, y: -0.10))
            path.addQuadCurve(to: CGPoint(x: -0.10, y: -0.04), control: CGPoint(x: -0.07, y: -0.095))
            path.closeSubpath()
            return path
        }

        /// Hair with a centre parting, falling to the sides of the face over the ears.
        static var partedHair: Path {
            var path = Path()
            path.addLines(Sketch.arc(center: .zero, radius: 0.125, from: 160, to: 380))
            path.addQuadCurve(to: CGPoint(x: 0, y: -0.068), control: CGPoint(x: 0.085, y: -0.08))
            path.addQuadCurve(to: CGPoint(x: -0.1175, y: 0.0428), control: CGPoint(x: -0.085, y: -0.08))
            path.closeSubpath()
            return path
        }
    }

    /// The head stays round as the dancer turns; the face slides across it (I-020). Ears and
    /// pigtails turn with it: behind the head facing the viewer, the near one in front side on.
    private func drawHead(in frame: GraphicsContext, turn: Turn) {
        let head = turn.roundHead(frame)
        let allSides = [-1.0, 1.0]
        let behind = allSides.filter { !turn.isInFront(side: $0, depth: Head.sideFeatureDepth) }
        let inFront = allSides.filter { turn.isInFront(side: $0, depth: Head.sideFeatureDepth) }

        drawSideFeatures(on: behind, turn: turn, in: head)
        let hairRadius = turn.isFacingFront ? Head.radius : Head.backOfHeadRadius
        Sketch.circle(at: .zero, radius: hairRadius, color: look.hairColor, in: head)
        var clipped = head
        clipped.clip(to: Path(ellipseIn: CGRect(
            x: -Head.faceClipRadius, y: -Head.faceClipRadius, width: Head.faceClipRadius * 2, height: Head.faceClipRadius * 2
        )))
        if let face = turn.face(on: clipped, radius: Head.radius) {
            drawFace(in: face)
        }
        drawSideFeatures(on: inFront, turn: turn, in: head)
        if look.hair == .pigtails {
            for side in allSides where turn.isInFront(side: side, depth: Head.tieDepth) {
                let tie = CGPoint(x: Head.tieOffset.x * side * turn.headSideScale, y: Head.tieOffset.y)
                Sketch.circle(at: tie, radius: Head.tieRadius, color: skin.secondary, in: head)
            }
        }
    }

    /// Skin, hair cap, eyes and smile, cheeks: everything that turns away with the face.
    private func drawFace(in face: GraphicsContext) {
        Sketch.circle(at: .zero, radius: Head.radius, color: look.skinTone, in: face)
        let hair = look.hair == .short ? Head.shortHair : Head.partedHair
        face.fill(hair, with: .color(look.hairColor))
        Sketch.face(ink: skin.ink, in: face)
        for side in [-1.0, 1.0] {
            let cheek = CGPoint(x: Head.cheekOffset.x * side, y: Head.cheekOffset.y)
            Sketch.circle(at: cheek, radius: Head.cheekRadius, color: Head.cheekColor, in: face)
        }
    }

    /// The ears (short hair) or the pigtails on the given sides. They move in towards the
    /// middle as the head turns but keep their size: side on, the near one is seen whole.
    private func drawSideFeatures(on sides: [Double], turn: Turn, in context: GraphicsContext) {
        for side in sides {
            let placement = side * turn.headSideScale
            switch look.hair {
            case .short:
                let ear = CGPoint(x: Head.earOffset.x * placement, y: Head.earOffset.y)
                Sketch.circle(at: ear, radius: Head.earRadius, color: look.skinTone, in: context)
            case .pigtails:
                let pigtail = CGPoint(x: Head.pigtailOffset.x * placement, y: Head.pigtailOffset.y)
                Sketch.ellipse(
                    at: pigtail,
                    radiusX: Head.pigtailHalfWidth,
                    radiusY: Head.pigtailHalfHeight,
                    color: look.hairColor,
                    in: context
                )
            }
        }
    }
}
