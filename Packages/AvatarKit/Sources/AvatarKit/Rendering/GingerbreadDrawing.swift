import SwiftUI

/// The gingerbread man (F25): a flat biscuit cut from a tin, with a wide round head, a chubby body
/// and short arms and legs that widen into round ends, with no hands or shoes. He looks baked: a
/// toasted crust all round, a golden middle and specks of spice. White icing makes the wavy lines
/// at his wrists and ankles and across his forehead, and his smile; big shiny eyes and rosy cheeks.
/// His bow tie and buttons are in the skin's main colour, the bow's knot in its second.
///
/// The biscuit is one piece: every part is drawn in the edge colour first, then in each ring of the
/// crust, a little smaller every time, and in the biscuit's colour last. So the crust runs round the
/// whole of him and never between a leg and the body. An arm in front is drawn once more, faded out
/// at the shoulder, so its crust shows where it crosses the body and it still grows out of him.
/// The bow tie comes last, over the shoulders, so all of its colour shows.
/// As he turns, the bow tie, the buttons and the specks slide round his front with the face; seen
/// from behind (mid-spin) he is plain biscuit with his icing lines.
struct GingerbreadDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: GingerbreadLook
    let skin: Skin

    /// Half an arm's width down to the elbow.
    static let armHalfWidth = 0.050
    /// The radius of an arm's round end: with `stub(of:)`, how far an arm reaches
    /// (`GingerbreadDrawingTests`).
    static let handHalfWidth = 0.060
    /// Half a leg's width down to the knee.
    static let legHalfWidth = 0.055
    /// The radius of a leg's round end.
    static let footHalfWidth = 0.068

    /// How much of the forearm a biscuit's short arm keeps.
    private static let forearmKept = 0.6

    /// The arm a biscuit has: the skeleton's, with a shorter forearm, so it still bends at the elbow
    /// for a clap but ends in a stub.
    static func stub(of arm: HumanoidSkeleton.LimbPoints) -> HumanoidSkeleton.LimbPoints {
        HumanoidSkeleton.LimbPoints(
            root: arm.root,
            joint: arm.joint,
            tip: Sketch.point(forearmKept, from: arm.joint, to: arm.tip),
            jointDepth: arm.jointDepth,
            tipDepth: arm.jointDepth + forearmKept * (arm.tipDepth - arm.jointDepth)
        )
    }

    /// The leg a biscuit has: the skeleton's, with the foot raised by as much as it is thicker than
    /// everyone's, so his soles touch the ground where theirs do.
    static func leg(of leg: HumanoidSkeleton.LimbPoints) -> HumanoidSkeleton.LimbPoints {
        let raise = footHalfWidth - HumanoidSkeleton.Proportion.footRadius
        return HumanoidSkeleton.LimbPoints(
            root: leg.root,
            joint: leg.joint,
            tip: CGPoint(x: leg.tip.x, y: leg.tip.y - raise),
            jointDepth: leg.jointDepth,
            tipDepth: leg.tipDepth
        )
    }

    func draw(in context: GraphicsContext, turn: Turn) {
        let body = Sketch.frame(context, at: skeleton.hip, tilt: tilt)
        let head = turn.roundHead(Sketch.frame(context, at: skeleton.head, tilt: tilt))
        let armsBehind = turn.arms(of: skeleton, inFront: false).map(Self.stub(of:))
        let armsInFront = turn.arms(of: skeleton, inFront: true).map(Self.stub(of:))
        let legs = [skeleton.leftLeg, skeleton.rightLeg].map(Self.leg(of:))

        drawBiscuit(arms: armsBehind + armsInFront, legs: legs, body: body, head: head, in: context)
        drawCuffs(on: armsBehind, halfWidth: Self.armHalfWidth, in: outsideBodyAndHead(context, turn: turn))
        drawCuffs(on: legs, halfWidth: Self.legHalfWidth, in: context)
        drawBodySpecks(in: body, turn: turn)
        if let front = Self.front(of: body, turn: turn, depth: Trim.buttonDepth) {
            drawButtons(in: front)
        }
        drawFace(in: head, turn: turn)
        for arm in armsInFront {
            drawFrontArm(arm, in: context)
        }
        if let front = Self.front(of: body, turn: turn, depth: Trim.bowDepth) {
            drawBowTie(in: front)
        }
    }

    /// The front of the body as he turns, for what sits on it, `depth` in front of his middle: slid
    /// towards the side he faces and narrowed, like the face (`Turn.face(on:radius:)`); `nil` once
    /// he faces away. The deeper it sits, the further it slides.
    private static func front(of body: GraphicsContext, turn: Turn, depth: Double) -> GraphicsContext? {
        guard turn.isFacingFront, turn.limbSpread > narrowestFront else { return nil }
        var front = body
        front.translateBy(x: turn.depthShift * depth * Turn.minimumBodyWidth, y: 0)
        front.scaleBy(x: turn.limbSpread, y: 1)
        return front
    }

    /// Side on, the front is too narrow to draw on.
    private static let narrowestFront = 0.05

    /// Everywhere but on the body and the head, for the icing of an arm behind them.
    private func outsideBodyAndHead(_ context: GraphicsContext, turn: Turn) -> GraphicsContext {
        func placed(_ outline: Path, at origin: CGPoint, widened: Double) -> Path {
            outline.applying(
                CGAffineTransform(translationX: origin.x, y: origin.y)
                    .rotated(by: tilt * .pi / 180)
                    .scaledBy(x: widened, y: 1)
            )
        }
        var outside = context
        outside.clip(to: placed(Self.bodyOutline, at: skeleton.hip, widened: 1), options: .inverse)
        // The head stays round as he turns (`Turn.roundHead(_:)`).
        outside.clip(to: placed(Self.headOutline, at: skeleton.head, widened: 1 / turn.bodyScale), options: .inverse)
        return outside
    }

    // MARK: - The biscuit

    /// Chubby, narrower at the neck and rounded low down, in the body's frame (origin at the hip,
    /// upright; shoulders at y = -0.24). It covers the shoulders, the hips and the tops of the legs,
    /// so his legs look short, as a biscuit's are.
    static let bodyOutline: Path = {
        let width = Body.halfWidth
        var path = Path()
        path.move(to: CGPoint(x: 0, y: -0.32))
        path.addCurve(to: CGPoint(x: width, y: -0.04), control1: CGPoint(x: 0.125, y: -0.32), control2: CGPoint(x: width, y: -0.19))
        path.addCurve(to: CGPoint(x: 0, y: 0.11), control1: CGPoint(x: width, y: 0.06), control2: CGPoint(x: 0.10, y: 0.11))
        path.addCurve(to: CGPoint(x: -width, y: -0.04), control1: CGPoint(x: -0.10, y: 0.11), control2: CGPoint(x: -width, y: 0.06))
        path.addCurve(to: CGPoint(x: 0, y: -0.32), control1: CGPoint(x: -width, y: -0.19), control2: CGPoint(x: -0.125, y: -0.32))
        path.closeSubpath()
        return path
    }()

    /// Wider than high, in the head's frame (origin at its centre).
    static let headOutline = Path(ellipseIn: CGRect(
        x: -Head.halfWidth, y: -Head.halfHeight, width: 2 * Head.halfWidth, height: 2 * Head.halfHeight
    ))

    private enum Body {
        static let halfWidth = 0.165
        /// A thick neck, so the head and the body are cut from one piece.
        static let neck = CGPoint(x: 0, y: -0.285)
        static let neckHalfWidth = 0.098
        static let neckHalfHeight = 0.06
    }

    private enum Head {
        static let halfWidth = 0.134
        static let halfHeight = 0.122
    }

    /// How much narrower each ring of the crust is than the one round it.
    private static let ringWidth = 0.008

    /// The colours of the biscuit from the edge in, each with how far it reaches past the shape
    /// (the edge) or stays inside it (the rings and the middle).
    private var bake: [(grow: Double, color: Color)] {
        [(Sketch.edgeWidth, look.edge)]
            + (look.crust + [look.biscuit]).enumerated().map { ring, color in (-Double(ring) * Self.ringWidth, color) }
    }

    private func drawBiscuit(
        arms: [HumanoidSkeleton.LimbPoints], legs: [HumanoidSkeleton.LimbPoints],
        body: GraphicsContext, head: GraphicsContext, in context: GraphicsContext
    ) {
        for (grow, color) in bake {
            for arm in arms {
                drawLimb(arm, halfWidth: Self.armHalfWidth + grow, endRadius: Self.handHalfWidth + grow, color: color, in: context)
            }
            for leg in legs {
                drawLimb(leg, halfWidth: Self.legHalfWidth + grow, endRadius: Self.footHalfWidth + grow, color: color, in: context)
            }
            drawBody(grownBy: grow, color: color, in: body)
            Sketch.ellipse(
                at: Body.neck, radiusX: Body.neckHalfWidth + grow, radiusY: Body.neckHalfHeight + grow, color: color, in: body
            )
            Sketch.ellipse(at: .zero, radiusX: Head.halfWidth + grow, radiusY: Head.halfHeight + grow, color: color, in: head)
        }
    }

    /// The body, wider or narrower all round: a wider one has a line round it, a narrower one is
    /// scaled towards its middle.
    private func drawBody(grownBy grow: Double, color: Color, in body: GraphicsContext) {
        if grow > 0 {
            body.stroke(Self.bodyOutline, with: .color(color), style: StrokeStyle(lineWidth: 2 * grow, lineJoin: .round))
            body.fill(Self.bodyOutline, with: .color(color))
            return
        }
        let bounds = Self.bodyOutline.boundingRect
        var shrunk = body
        shrunk.translateBy(x: bounds.midX, y: bounds.midY)
        shrunk.scaleBy(x: 1 + 2 * grow / bounds.width, y: 1 + 2 * grow / bounds.height)
        shrunk.translateBy(x: -bounds.midX, y: -bounds.midY)
        shrunk.fill(Self.bodyOutline, with: .color(color))
    }

    /// An arm or a leg that widens from its middle joint to its round end, as if cut with a cutter.
    private func drawLimb(
        _ limb: HumanoidSkeleton.LimbPoints, halfWidth: Double, endRadius: Double, color: Color, in context: GraphicsContext
    ) {
        Sketch.limb(limb, width: 2 * halfWidth, color: color, in: context)
        Sketch.circle(at: limb.tip, radius: endRadius, color: color, in: context)
        guard let along = Self.direction(from: limb.joint, to: limb.tip) else { return }
        // The sides are the lines that touch both the joint's circle and the end's, so they run
        // into the round end without a corner.
        let length = hypot(limb.tip.x - limb.joint.x, limb.tip.y - limb.joint.y)
        let sine = (endRadius - halfWidth) / length
        guard abs(sine) < 1 else { return }
        let cosine = (1 - sine * sine).squareRoot()
        func point(_ center: CGPoint, _ radius: Double, side: Double) -> CGPoint {
            CGPoint(
                x: center.x + radius * (-along.y * side * cosine - along.x * sine),
                y: center.y + radius * (along.x * side * cosine - along.y * sine)
            )
        }
        var path = Path()
        path.addLines([
            point(limb.joint, halfWidth, side: 1), point(limb.tip, endRadius, side: 1),
            point(limb.tip, endRadius, side: -1), point(limb.joint, halfWidth, side: -1)
        ])
        path.closeSubpath()
        context.fill(path, with: .color(color))
    }

    private enum FrontArm {
        /// The upper arm is invisible this close to the middle of the shoulder, and all there this
        /// far out, just before the elbow's round end begins.
        static let fadeStart = 0.040
        static let fadeEnd = 0.073
        /// Farther than an arm reaches.
        static let reach = 0.4
    }

    /// An arm in front of the body once more, over the body's specks and buttons. Only the upper arm
    /// fades out at the shoulder: a clap folds the forearm back past it.
    private func drawFrontArm(_ arm: HumanoidSkeleton.LimbPoints, in context: GraphicsContext) {
        let forearm = HumanoidSkeleton.LimbPoints(
            root: arm.joint, joint: arm.joint, tip: arm.tip, jointDepth: arm.jointDepth, tipDepth: arm.tipDepth
        )
        var faded = context
        faded.clipToLayer { mask in
            let area = CGRect(origin: arm.root, size: .zero).insetBy(dx: -FrontArm.reach, dy: -FrontArm.reach)
            mask.fill(Path(area), with: .radialGradient(
                Gradient(colors: [.black.opacity(0), .black]),
                center: arm.root, startRadius: FrontArm.fadeStart, endRadius: FrontArm.fadeEnd
            ))
            drawLimb(
                forearm, halfWidth: Self.armHalfWidth + Sketch.edgeWidth, endRadius: Self.handHalfWidth + Sketch.edgeWidth,
                color: .black, in: mask
            )
        }
        // One layer, so the arm fades as a whole: faded ring by ring, the dark edge would show through.
        faded.drawLayer { layer in
            for (grow, color) in bake {
                drawLimb(arm, halfWidth: Self.armHalfWidth + grow, endRadius: Self.handHalfWidth + grow, color: color, in: layer)
            }
            drawCuffs(on: [arm], halfWidth: Self.armHalfWidth, in: layer)
        }
    }

    /// Which way a segment points, one unit long; `nil` for a segment pointing straight at the viewer
    /// (mid-turn), which points nowhere on the screen.
    private static func direction(from start: CGPoint, to end: CGPoint) -> CGPoint? {
        let shortest = 1e-6
        let segment = CGPoint(x: end.x - start.x, y: end.y - start.y)
        let length = hypot(segment.x, segment.y)
        return length > shortest ? CGPoint(x: segment.x / length, y: segment.y / length) : nil
    }

    // MARK: - Spice

    /// A speck on the biscuit: dark spice or a light crumb.
    struct Speck {
        enum Kind {
            case spice, crumb
        }

        let center: CGPoint
        let radius: Double
        let kind: Kind

        init(_ kind: Kind, x: Double, y: Double, radius: Double) {
            center = CGPoint(x: x, y: y)
            self.radius = radius
            self.kind = kind
        }
    }

    /// In the body's frame, clear of the buttons.
    static let bodySpecks = [
        Speck(.spice, x: -0.090, y: -0.120, radius: 0.0050), Speck(.spice, x: 0.085, y: -0.090, radius: 0.0060),
        Speck(.crumb, x: -0.070, y: -0.030, radius: 0.0040), Speck(.crumb, x: 0.100, y: -0.010, radius: 0.0045),
        Speck(.spice, x: -0.105, y: 0.010, radius: 0.0055), Speck(.spice, x: 0.055, y: 0.045, radius: 0.0050),
        Speck(.spice, x: -0.045, y: 0.065, radius: 0.0045), Speck(.crumb, x: 0.060, y: -0.155, radius: 0.0040),
        Speck(.spice, x: -0.055, y: -0.175, radius: 0.0045), Speck(.crumb, x: 0.012, y: 0.075, radius: 0.0040)
    ]

    /// In the head's frame, clear of the eyes and the smile.
    static let headSpecks = [
        Speck(.spice, x: -0.088, y: -0.030, radius: 0.0050), Speck(.spice, x: 0.090, y: -0.022, radius: 0.0045),
        Speck(.spice, x: 0.000, y: 0.005, radius: 0.0040), Speck(.crumb, x: -0.050, y: 0.075, radius: 0.0040),
        Speck(.spice, x: 0.055, y: 0.078, radius: 0.0050), Speck(.crumb, x: 0.005, y: -0.045, radius: 0.0035)
    ]

    /// The body's specks, cut off at its edge as they slide round it.
    private func drawBodySpecks(in body: GraphicsContext, turn: Turn) {
        var insideBody = body
        insideBody.clip(to: Self.bodyOutline)
        guard let front = Self.front(of: insideBody, turn: turn, depth: Body.halfWidth) else { return }
        drawSpecks(Self.bodySpecks, in: front)
    }

    private func drawSpecks(_ specks: [Speck], in context: GraphicsContext) {
        for speck in specks {
            let color = switch speck.kind {
            case .spice: look.spice
            case .crumb: look.crumb
            }
            Sketch.circle(at: speck.center, radius: speck.radius, color: color, in: context)
        }
    }

    // MARK: - Icing

    private enum Icing {
        static let width = 0.014
        /// Piped icing stands up from the biscuit: a soft shadow just under every line.
        static let shadowDrop = 0.005
        static let shadowOpacity = 0.55
        /// Where a cuff's wavy line crosses its limb, along the lower segment.
        static let cuffAlong = 0.62
        /// The line stops this far from the limb's edge.
        static let cuffInset = 0.008
        /// How far the wave swings to either side of its middle, and how many half waves it has.
        static let waveHeight = 0.011
        static let halfWaves = 4
    }

    private func pipe(_ line: Path, in context: GraphicsContext) {
        let style = StrokeStyle(lineWidth: Icing.width, lineCap: .round, lineJoin: .round)
        var below = context
        below.translateBy(x: 0, y: Icing.shadowDrop)
        below.stroke(line, with: .color(look.edge.opacity(Icing.shadowOpacity)), style: style)
        context.stroke(line, with: .color(look.icing), style: style)
    }

    private func drawCuffs(on limbs: [HumanoidSkeleton.LimbPoints], halfWidth: Double, in context: GraphicsContext) {
        for limb in limbs {
            guard let cuff = Self.cuff(on: limb, halfWidth: halfWidth) else { continue }
            pipe(cuff, in: context)
        }
    }

    /// A wavy line across a limb's lower segment; `nil` for a segment with no direction to cross.
    private static func cuff(on limb: HumanoidSkeleton.LimbPoints, halfWidth: Double) -> Path? {
        guard let along = direction(from: limb.joint, to: limb.tip) else { return nil }
        let across = CGPoint(x: -along.y, y: along.x)
        let middle = Sketch.point(Icing.cuffAlong, from: limb.joint, to: limb.tip)
        let reach = halfWidth - Icing.cuffInset
        func point(_ side: Double, _ swing: Double) -> CGPoint {
            CGPoint(
                x: middle.x + across.x * side * reach + along.x * swing,
                y: middle.y + across.y * side * reach + along.y * swing
            )
        }
        var path = Path()
        path.move(to: point(-1, 0))
        let step = 2.0 / Double(Icing.halfWaves)
        for wave in 0..<Icing.halfWaves {
            let start = -1 + Double(wave) * step
            // A quadratic curve reaches half its control point's height.
            let swing = 2 * Icing.waveHeight * (wave.isMultiple(of: 2) ? 1 : -1)
            path.addQuadCurve(to: point(start + step, 0), control: point(start + step / 2, swing))
        }
        return path
    }

    // MARK: - Bow tie and buttons (in the body's frame)

    private enum Trim {
        static let buttonHeights = [-0.165, -0.09, -0.015]
        /// How far in front of his middle the buttons and the bow tie sit, so they stay on him as
        /// he turns: less than the body's widest, which is lower down.
        static let buttonDepth = 0.125
        static let bowDepth = 0.10
        static let buttonRadius = 0.022
        static let buttonEdge = 0.0035
        /// The blob of icing that sticks a button on.
        static let buttonIcing = 0.034
        static let shineOffset = CGPoint(x: -0.008, y: -0.010)
        static let shineRadius = 0.007
        static let shine = Color.white.opacity(0.75)

        /// The bow tie sits over the neck, its loops wide enough to show the colour from afar.
        static let bowCenter = CGPoint(x: 0, y: -0.262)
        static let bowHalfWidth = 0.088
        static let bowHalfHeight = 0.04
        static let bowCorner = 0.014
        static let knot = CGRect(x: -0.02, y: -0.284, width: 0.04, height: 0.044)
        static let knotCorner = 0.014

        static var bow: Path {
            var path = Path()
            for side in [-1.0, 1.0] {
                path.move(to: bowCenter)
                path.addLine(to: CGPoint(x: side * bowHalfWidth, y: bowCenter.y - bowHalfHeight))
                path.addLine(to: CGPoint(x: side * bowHalfWidth, y: bowCenter.y + bowHalfHeight))
                path.closeSubpath()
            }
            return path
        }
    }

    /// Round sugar buttons down his front, each stuck on with a blob of icing, with a thin edge and
    /// a shine.
    private func drawButtons(in body: GraphicsContext) {
        for height in Trim.buttonHeights {
            let center = CGPoint(x: 0, y: height)
            let shadow = CGPoint(x: center.x, y: center.y + Icing.shadowDrop)
            Sketch.circle(at: shadow, radius: Trim.buttonIcing, color: look.edge.opacity(Icing.shadowOpacity), in: body)
            Sketch.circle(at: center, radius: Trim.buttonIcing, color: look.icing, in: body)
            Sketch.circle(at: center, radius: Trim.buttonRadius + Trim.buttonEdge, color: skin.shade, in: body)
            Sketch.circle(at: center, radius: Trim.buttonRadius, color: skin.primary, in: body)
            let shine = CGPoint(x: center.x + Trim.shineOffset.x, y: center.y + Trim.shineOffset.y)
            Sketch.circle(at: shine, radius: Trim.shineRadius, color: Trim.shine, in: body)
        }
    }

    /// Two loops, their corners rounded by a stroke, with a thin edge in the skin's shade (I-034).
    private func drawBowTie(in body: GraphicsContext) {
        for (grow, color) in [(Sketch.edgeWidth, skin.shade), (0, skin.primary)] {
            body.stroke(Trim.bow, with: .color(color), style: StrokeStyle(lineWidth: Trim.bowCorner + 2 * grow, lineJoin: .round))
            body.fill(Trim.bow, with: .color(color))
        }
        Garment.fill(Trim.knot, cornerRadius: Trim.knotCorner, color: skin.secondary, in: body)
    }

    // MARK: - Face (origin at the head's centre, upright)

    private enum Face {
        static let eyeOffset = CGPoint(x: 0.044, y: -0.010)
        static let eyeHalfWidth = 0.021
        static let eyeHalfHeight = 0.026
        static let highlightOffset = CGPoint(x: 0.007, y: -0.01)
        static let highlightRadius = 0.008
        static let sparkleOffset = CGPoint(x: -0.007, y: 0.009)
        static let sparkleRadius = 0.004
        static let cheekOffset = CGPoint(x: 0.076, y: 0.030)
        static let cheekHalfWidth = 0.020
        static let cheekHalfHeight = 0.014

        /// An icing smile, wide and turned up.
        static var smile: Path {
            var path = Path()
            path.move(to: CGPoint(x: -0.046, y: 0.036))
            path.addQuadCurve(to: CGPoint(x: 0.046, y: 0.036), control: CGPoint(x: 0, y: 0.092))
            return path
        }

        /// A wavy line of icing across his forehead, like a fringe, following the head's curve:
        /// the line's distance from the head's centre as a part of the head's size, how far the wave
        /// swings to either side of it, its ends either side of the top in degrees, and its number
        /// of half waves.
        static let fringeReach = 0.73
        static let fringeWave = 0.078
        static let fringeEnd = 50.0
        static let fringeHalfWaves = 7

        static var fringe: Path {
            let top = 270.0
            let step = 2 * fringeEnd / Double(fringeHalfWaves)
            func point(_ degrees: Double, _ reach: Double) -> CGPoint {
                let angle = degrees * .pi / 180
                return CGPoint(x: reach * Head.halfWidth * cos(angle), y: reach * Head.halfHeight * sin(angle))
            }
            var path = Path()
            path.move(to: point(top - fringeEnd, fringeReach))
            for wave in 0..<fringeHalfWaves {
                let start = top - fringeEnd + Double(wave) * step
                // A quadratic curve reaches half its control point's height.
                let swing = 2 * fringeWave * (wave.isMultiple(of: 2) ? 1 : -1)
                path.addQuadCurve(to: point(start + step, fringeReach), control: point(start + step / 2, fringeReach + swing))
            }
            return path
        }
    }

    /// The face slides round the head as he turns (I-020), cut off at the head's edge.
    private func drawFace(in head: GraphicsContext, turn: Turn) {
        var insideHead = head
        insideHead.clip(to: Self.headOutline)
        guard let face = turn.face(on: insideHead, radius: Head.halfWidth) else { return }
        drawSpecks(Self.headSpecks, in: face)
        for side in [-1.0, 1.0] {
            let cheek = CGPoint(x: Face.cheekOffset.x * side, y: Face.cheekOffset.y)
            Sketch.ellipse(at: cheek, radiusX: Face.cheekHalfWidth, radiusY: Face.cheekHalfHeight, color: look.cheeks, in: face)
            drawEye(at: CGPoint(x: Face.eyeOffset.x * side, y: Face.eyeOffset.y), in: face)
        }
        pipe(Face.smile, in: face)
        pipe(Face.fringe, in: face)
    }

    /// A dark eye with a big highlight up and to the right and a small sparkle down and to the left,
    /// like the dino's and the penguin's.
    private func drawEye(at eye: CGPoint, in face: GraphicsContext) {
        Sketch.ellipse(at: eye, radiusX: Face.eyeHalfWidth, radiusY: Face.eyeHalfHeight, color: skin.ink, in: face)
        let highlight = CGPoint(x: eye.x + Face.highlightOffset.x, y: eye.y + Face.highlightOffset.y)
        Sketch.circle(at: highlight, radius: Face.highlightRadius, color: .white, in: face)
        let sparkle = CGPoint(x: eye.x + Face.sparkleOffset.x, y: eye.y + Face.sparkleOffset.y)
        Sketch.circle(at: sparkle, radius: Face.sparkleRadius, color: .white, in: face)
    }
}
