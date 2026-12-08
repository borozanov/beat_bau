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

    func draw(in context: GraphicsContext, isFacingFront: Bool) {
        drawLegs(in: context)
        drawBody(in: Sketch.frame(context, at: skeleton.hip, tilt: tilt))
        drawHead(in: Sketch.frame(context, at: skeleton.head, tilt: tilt), isFacingFront: isFacingFront)
        drawArms(in: context)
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
        /// How much of the upper arm a sleeve covers.
        static let sleeveLength = 0.5
        static let shirtSleeveWidth = 0.085
        static let dressSleeveWidth = 0.095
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

    private func drawArms(in context: GraphicsContext) {
        let sleeveWidth = look.clothes == .dress ? Limbs.dressSleeveWidth : Limbs.shirtSleeveWidth
        for arm in [skeleton.leftArm, skeleton.rightArm] {
            Sketch.limb(arm, width: Limbs.armWidth, color: look.skinTone, in: context)
            Sketch.circle(at: arm.tip, radius: Limbs.handRadius, color: look.skinTone, in: context)
            let sleeveEnd = Sketch.point(Limbs.sleeveLength, from: arm.root, to: arm.joint)
            Sketch.stroke([arm.root, sleeveEnd], width: sleeveWidth, color: skin.primary, in: context)
        }
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        static let neck: [CGPoint] = [CGPoint(x: 0, y: -0.25), CGPoint(x: 0, y: -0.32)]
        static let neckWidth = 0.055
        static let shirt = CGRect(x: -0.11, y: -0.28, width: 0.22, height: 0.25)
        static let shirtCorner = 0.05
        static let shorts = CGRect(x: -0.105, y: -0.08, width: 0.21, height: 0.11)
        static let shortsCorner = 0.035
        static let sash = CGRect(x: -0.092, y: -0.125, width: 0.184, height: 0.035)
        static let sashCorner = 0.015

        /// Fitted at the top, flared below the waist, the hem just above the knees.
        static var dress: Path {
            var path = Path()
            path.move(to: CGPoint(x: -0.095, y: -0.28))
            path.addLine(to: CGPoint(x: 0.095, y: -0.28))
            path.addQuadCurve(to: CGPoint(x: 0.088, y: -0.10), control: CGPoint(x: 0.118, y: -0.19))
            path.addQuadCurve(to: CGPoint(x: 0.19, y: 0.085), control: CGPoint(x: 0.10, y: -0.02))
            path.addQuadCurve(to: CGPoint(x: -0.19, y: 0.085), control: CGPoint(x: 0, y: 0.12))
            path.addQuadCurve(to: CGPoint(x: -0.088, y: -0.10), control: CGPoint(x: -0.10, y: -0.02))
            path.addQuadCurve(to: CGPoint(x: -0.095, y: -0.28), control: CGPoint(x: -0.118, y: -0.19))
            path.closeSubpath()
            return path
        }
    }

    private func drawBody(in body: GraphicsContext) {
        Sketch.stroke(Torso.neck, width: Torso.neckWidth, color: look.skinTone, in: body)
        switch look.clothes {
        case .shirtAndShorts:
            body.fill(Path(roundedRect: Torso.shorts, cornerRadius: Torso.shortsCorner), with: .color(skin.secondary))
            body.fill(Path(roundedRect: Torso.shirt, cornerRadius: Torso.shirtCorner), with: .color(skin.primary))
        case .dress:
            body.fill(Torso.dress, with: .color(skin.primary))
            body.fill(Path(roundedRect: Torso.sash, cornerRadius: Torso.sashCorner), with: .color(skin.secondary))
        }
    }

    // MARK: - Head (origin at the head's centre, upright; the face is drawn by `Sketch.face`)

    private enum Head {
        static let radius = HumanoidSkeleton.Proportion.headRadius
        /// From behind, the hair covers the whole head and a little more.
        static let backOfHeadRadius = radius + 0.008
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

    private func drawHead(in head: GraphicsContext, isFacingFront: Bool) {
        let sides = [-1.0, 1.0]
        switch look.hair {
        case .short:
            for side in sides {
                let ear = CGPoint(x: Head.earOffset.x * side, y: Head.earOffset.y)
                Sketch.circle(at: ear, radius: Head.earRadius, color: look.skinTone, in: head)
            }
        case .pigtails:
            for side in sides {
                let pigtail = CGPoint(x: Head.pigtailOffset.x * side, y: Head.pigtailOffset.y)
                Sketch.ellipse(
                    at: pigtail,
                    radiusX: Head.pigtailHalfWidth,
                    radiusY: Head.pigtailHalfHeight,
                    color: look.hairColor,
                    in: head
                )
            }
        }

        if isFacingFront {
            Sketch.circle(at: .zero, radius: Head.radius, color: look.skinTone, in: head)
            let hair = look.hair == .short ? Head.shortHair : Head.partedHair
            head.fill(hair, with: .color(look.hairColor))
            Sketch.face(ink: skin.ink, in: head)
            for side in sides {
                let cheek = CGPoint(x: Head.cheekOffset.x * side, y: Head.cheekOffset.y)
                Sketch.circle(at: cheek, radius: Head.cheekRadius, color: Head.cheekColor, in: head)
            }
        } else {
            Sketch.circle(at: .zero, radius: Head.backOfHeadRadius, color: look.hairColor, in: head)
        }

        if look.hair == .pigtails {
            for side in sides {
                let tie = CGPoint(x: Head.tieOffset.x * side, y: Head.tieOffset.y)
                Sketch.circle(at: tie, radius: Head.tieRadius, color: skin.secondary, in: head)
            }
        }
    }
}
