import SwiftUI

/// The unicorn (F16), standing up to dance: a white pony with a big golden horn, a long rainbow mane
/// that falls over one shoulder and a rainbow tail. It wears a star on a ribbon round its neck in the
/// skin's main colour, with hooves to match.
///
/// Drawn back to front like the cat: the tail, legs, body, mane, head, arms. Seen from behind
/// (mid-spin) the tail is in front of the body and the mane covers the back of the head. A thin
/// edge runs round every part, because a white coat needs one on a light background.
struct UnicornDrawing {
    let skeleton: HumanoidSkeleton
    /// The body's lean in degrees.
    let tilt: Double
    let look: UnicornLook
    let skin: Skin

    /// How far above the head's centre the horn reaches, edge included. It is the highest point of
    /// any dancer: a portrait moves down for it (`FigureLayout.portrait`), and a jump needs the
    /// canvas's extra room (`FigureLayout.bleed`).
    static let hornReach = Horn.tipHeight + edgeWidth

    /// How far to the side the tail reaches from the hip; it stays inside the figure's width.
    static let tailReach = Tail.tip.x + edgeWidth

    private static let edgeWidth = Sketch.edgeWidth
    private static let sides = [-1.0, 1.0]

    func draw(in context: GraphicsContext, turn: Turn) {
        let isFacingFront = turn.isFacingFront
        let body = Sketch.frame(context, at: skeleton.hip, tilt: tilt)
        let head = turn.roundHead(Sketch.frame(context, at: skeleton.head, tilt: tilt))
        drawArms(turn.arms(of: skeleton, inFront: false), in: context)
        if isFacingFront {
            drawTail(in: body)
        }
        drawLegs(in: context)
        drawBody(in: body, isFacingFront: isFacingFront)
        if !isFacingFront {
            drawTail(in: body)
        }
        drawHead(in: head, turn: turn)
        drawArms(turn.arms(of: skeleton, inFront: true), in: context)
    }

    // MARK: - Limbs

    private enum Limbs {
        static let legWidth = 0.088
        static let armWidth = 0.066
        static let legHoofHalfWidth = 0.062
        static let armHoofHalfWidth = 0.046
        /// Below this, a forearm is too short to say which way its hoof points; it points down.
        static let shortestForearm = 1e-6
    }

    /// A hoof on the ground stays level, whatever the leg does.
    private func drawLegs(in context: GraphicsContext) {
        for leg in [skeleton.leftLeg, skeleton.rightLeg] {
            Sketch.outlinedStroke([leg.root, leg.joint, leg.tip], width: Limbs.legWidth, color: look.coat, edge: look.outline, in: context)
            let hoof = Self.hoof(halfWidth: Limbs.legHoofHalfWidth, top: -0.022, sole: HumanoidSkeleton.Proportion.footRadius)
            drawHoof(hoof, in: Sketch.frame(context, at: leg.tip, tilt: 0))
        }
    }

    /// A front hoof points the way the forearm does.
    private func drawArms(_ arms: [HumanoidSkeleton.LimbPoints], in context: GraphicsContext) {
        for arm in arms {
            Sketch.outlinedStroke([arm.root, arm.joint, arm.tip], width: Limbs.armWidth, color: look.coat, edge: look.outline, in: context)
            let forearm = CGPoint(x: arm.tip.x - arm.joint.x, y: arm.tip.y - arm.joint.y)
            let isLongEnough = abs(forearm.x) + abs(forearm.y) > Limbs.shortestForearm
            let angle = isLongEnough ? atan2(-forearm.x, forearm.y) * 180 / .pi : 0
            let hoof = Self.hoof(halfWidth: Limbs.armHoofHalfWidth, top: -0.023, sole: 0.044)
            drawHoof(hoof, in: Sketch.frame(context, at: arm.tip, tilt: angle))
        }
    }

    private func drawHoof(_ hoof: Path, in frame: GraphicsContext) {
        Self.fill(hoof, color: skin.primary, edge: skin.shade, in: frame)
    }

    /// A hoof hanging from an ankle at the origin: a cup, wider at the sole.
    static func hoof(halfWidth: Double, top: Double, sole: Double) -> Path {
        let topHalfWidth = halfWidth * 0.8
        let rim = sole - halfWidth * 0.25
        var path = Path()
        path.move(to: CGPoint(x: -topHalfWidth, y: top))
        path.addQuadCurve(to: CGPoint(x: topHalfWidth, y: top), control: CGPoint(x: 0, y: top - halfWidth * 0.28))
        path.addLine(to: CGPoint(x: halfWidth, y: rim))
        path.addQuadCurve(to: CGPoint(x: topHalfWidth, y: sole), control: CGPoint(x: halfWidth, y: sole))
        path.addLine(to: CGPoint(x: -topHalfWidth, y: sole))
        path.addQuadCurve(to: CGPoint(x: -halfWidth, y: rim), control: CGPoint(x: -halfWidth, y: sole))
        path.closeSubpath()
        return path
    }

    // MARK: - Body (origin at the hip, upright; shoulders at y = -0.24)

    private enum Torso {
        static let center = CGPoint(x: 0, y: -0.10)
        static let halfWidth = 0.150
        static let halfHeight = 0.185
        static let neck: [CGPoint] = [CGPoint(x: 0, y: -0.23), CGPoint(x: 0, y: -0.33)]
        static let neckWidth = 0.115
        static let bellyCenter = CGPoint(x: 0, y: -0.065)
        static let bellyHalfWidth = 0.092
        static let bellyHalfHeight = 0.118
        static let ribbonEnd = CGPoint(x: 0.078, y: -0.285)
        static let ribbonLowest = -0.205
        static let ribbonWidth = 0.018
        static let starCenter = CGPoint(x: 0, y: -0.225)
        static let starOuterRadius = 0.050
        static let starInnerRadius = 0.027
        static let starPoints = 5

        /// Hanging from both sides of the neck, under the chin.
        static var ribbon: Path {
            var path = Path()
            path.move(to: CGPoint(x: -ribbonEnd.x, y: ribbonEnd.y))
            path.addQuadCurve(to: ribbonEnd, control: CGPoint(x: 0, y: ribbonLowest))
            return path
        }

        static var star: Path {
            var path = Path()
            path.addLines((0..<starPoints * 2).map { index in
                let radius = index.isMultiple(of: 2) ? starOuterRadius : starInnerRadius
                let angle = Double(index) * .pi / Double(starPoints) - .pi / 2
                return CGPoint(x: starCenter.x + cos(angle) * radius, y: starCenter.y + sin(angle) * radius)
            })
            path.closeSubpath()
            return path
        }
    }

    private func drawBody(in body: GraphicsContext, isFacingFront: Bool) {
        Sketch.stroke(Torso.neck, width: Torso.neckWidth + 2 * Self.edgeWidth, color: look.outline, in: body)
        Sketch.ellipse(
            at: Torso.center, radiusX: Torso.halfWidth + Self.edgeWidth, radiusY: Torso.halfHeight + Self.edgeWidth,
            color: look.outline, in: body
        )
        Sketch.ellipse(at: Torso.center, radiusX: Torso.halfWidth, radiusY: Torso.halfHeight, color: look.coat, in: body)
        Sketch.stroke(Torso.neck, width: Torso.neckWidth, color: look.coat, in: body)
        guard isFacingFront else { return }
        Sketch.ellipse(at: Torso.bellyCenter, radiusX: Torso.bellyHalfWidth, radiusY: Torso.bellyHalfHeight, color: look.belly, in: body)
        body.stroke(Torso.ribbon, with: .color(skin.shade), style: StrokeStyle(lineWidth: Torso.ribbonWidth, lineCap: .round))
        Self.fill(Torso.star, color: skin.primary, edge: skin.shade, in: body)
    }

    // MARK: - Tail (in the body's frame)

    enum Tail {
        static let root = CGPoint(x: 0.010, y: -0.010)
        static let tip = CGPoint(x: 0.362, y: 0.150)
        /// How much of a hop the tail's tip goes up by, on top of the body: it floats.
        static let float = 0.9

        /// From behind the hips, down beside its left leg, then curling up at the tip.
        static func tress(lift: Double) -> Tress {
            let rest = Tress(
                inner: [
                    root, CGPoint(x: 0.100, y: 0.040), CGPoint(x: 0.128, y: 0.120),
                    CGPoint(x: 0.178, y: 0.208), CGPoint(x: 0.215, y: 0.262), CGPoint(x: 0.330, y: 0.255), tip,
                ],
                outer: [
                    root, CGPoint(x: 0.120, y: -0.190), CGPoint(x: 0.272, y: -0.060),
                    CGPoint(x: 0.285, y: 0.105), CGPoint(x: 0.292, y: 0.160), CGPoint(x: 0.330, y: 0.185), tip,
                ]
            )
            return rest.raised(by: lift * float)
        }
    }

    /// How far its hooves are off the ground, from the lower one: the tail floats up with a hop.
    private var lift: Double {
        let lowest = max(skeleton.leftLeg.tip.y, skeleton.rightLeg.tip.y)
        return max(0, -lowest - HumanoidSkeleton.Proportion.footRadius)
    }

    private func drawTail(in body: GraphicsContext) {
        draw(Tail.tress(lift: lift), in: body)
    }

    private func draw(_ tress: Tress, in context: GraphicsContext) {
        tress.draw(look.rainbow, edge: look.hairOutline, in: context)
    }

    // MARK: - Head (origin at the head's centre, upright)

    private enum Head {
        static let radius = HumanoidSkeleton.Proportion.headRadius
        /// How far in front of the head's middle the snout and the forelock sit: side on, the snout
        /// sticks out of the head, so its profile reads as a pony's.
        static let snoutDistance = 0.070
        /// How much of its width the snout keeps side on: it is round, not flat.
        static let narrowestSnout = 0.62
        static let snoutCenter = CGPoint(x: 0, y: 0.078)
        static let snoutHalfWidth = 0.088
        static let snoutHalfHeight = 0.056
        /// How far in front of the head's middle the eyes sit: a pony's are more on the sides.
        static let eyeDistance = 0.048
        /// How far round the head the far eye still shows: up to about 63 degrees.
        static let eyeDepth = 2.0
        /// The face shows until the head has turned a little past side on.
        static let faceGone = -0.2
        static let earRoot = CGPoint(x: 0.078, y: -0.082)
        /// The ears lean outwards by this, in degrees.
        static let earLean = 16.0
        static let innerEarScale = 0.58
        static let muzzleCenter = CGPoint(x: 0, y: 0.095)
        static let muzzleHalfWidth = 0.100
        static let muzzleHalfHeight = 0.052
        static let cheekOffset = CGPoint(x: 0.079, y: 0.037)
        static let cheekHalfWidth = 0.022
        static let cheekHalfHeight = 0.014
        static let nostrilOffset = CGPoint(x: 0.030, y: 0.073)
        static let nostrilHalfWidth = 0.0075
        static let nostrilHalfHeight = 0.006
        /// Big, shiny eyes, like the dino's.
        static let eyeOffset = CGPoint(x: 0.050, y: -0.004)
        static let eyeHalfWidth = 0.024
        static let eyeHalfHeight = 0.030
        static let highlightOffset = CGPoint(x: 0.008, y: -0.012)
        static let highlightRadius = 0.0095
        static let sparkleOffset = CGPoint(x: -0.008, y: 0.012)
        static let sparkleRadius = 0.0048
        static let smileHalfWidth = 0.036
        static let smileTop = 0.095
        static let smileDepth = 0.126
        static let smileWidth = 0.010
        static let forelockWidth = 0.034

        /// A pony's soft head: round on top, a little narrower below the eyes, with a wide muzzle.
        static var outline: Path {
            var path = Path()
            path.move(to: CGPoint(x: 0, y: -0.115))
            path.addCurve(to: CGPoint(x: 0.114, y: -0.01), control1: CGPoint(x: 0.066, y: -0.115), control2: CGPoint(x: 0.114, y: -0.072))
            path.addCurve(to: CGPoint(x: 0.094, y: 0.082), control1: CGPoint(x: 0.114, y: 0.028), control2: CGPoint(x: 0.092, y: 0.045))
            path.addCurve(to: CGPoint(x: 0, y: 0.138), control1: CGPoint(x: 0.096, y: 0.122), control2: CGPoint(x: 0.052, y: 0.138))
            path.addCurve(to: CGPoint(x: -0.094, y: 0.082), control1: CGPoint(x: -0.052, y: 0.138), control2: CGPoint(x: -0.096, y: 0.122))
            path.addCurve(to: CGPoint(x: -0.114, y: -0.01), control1: CGPoint(x: -0.092, y: 0.045), control2: CGPoint(x: -0.114, y: 0.028))
            path.addCurve(to: CGPoint(x: 0, y: -0.115), control1: CGPoint(x: -0.114, y: -0.072), control2: CGPoint(x: -0.066, y: -0.115))
            path.closeSubpath()
            return path
        }

        /// A pointed ear standing on its root, its tip up; the inside of the ear is the same shape, smaller.
        static func ear(scale: Double) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: -0.030 * scale, y: 0.020))
            path.addQuadCurve(to: CGPoint(x: 0.012, y: -0.070 * scale), control: CGPoint(x: -0.036 * scale, y: -0.034 * scale))
            path.addQuadCurve(to: CGPoint(x: 0.030 * scale, y: 0.020), control: CGPoint(x: 0.044 * scale, y: -0.022 * scale))
            path.closeSubpath()
            return path
        }

        static var smile: Path {
            var path = Path()
            path.move(to: CGPoint(x: -smileHalfWidth, y: smileTop))
            path.addQuadCurve(to: CGPoint(x: smileHalfWidth, y: smileTop), control: CGPoint(x: 0, y: smileDepth))
            return path
        }

        /// Three locks from between the ears, either side of the horn: where each ends, and the
        /// point its curve bends towards. The numbers pick its colour from the rainbow.
        static let forelocks: [(end: CGPoint, bend: CGPoint, color: Int)] = [
            (CGPoint(x: 0.066, y: -0.056), CGPoint(x: 0.060, y: -0.108), 4),
            (CGPoint(x: -0.084, y: -0.044), CGPoint(x: -0.072, y: -0.108), 0),
            (CGPoint(x: -0.050, y: -0.058), CGPoint(x: -0.046, y: -0.096), 2),
        ]

        static func forelock(_ lock: (end: CGPoint, bend: CGPoint, color: Int)) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: 0.004, y: -0.104))
            path.addQuadCurve(to: lock.end, control: lock.bend)
            return path
        }
    }

    private enum Mane {
        static let tip = CGPoint(x: 0.205, y: 0.142)
        /// How far behind the head's middle the mane falls, relative to how far to the side.
        static let depth = 1.0
        /// From between the ears, down the left side of the head to the shoulder, with a curl.
        static let side = Tress(
            inner: [
                CGPoint(x: 0.000, y: -0.070), CGPoint(x: 0.090, y: -0.090), CGPoint(x: 0.084, y: 0.040),
                CGPoint(x: 0.088, y: 0.120), CGPoint(x: 0.096, y: 0.185), CGPoint(x: 0.170, y: 0.200), tip,
            ],
            outer: [
                CGPoint(x: -0.010, y: -0.122), CGPoint(x: 0.130, y: -0.165), CGPoint(x: 0.168, y: -0.020),
                CGPoint(x: 0.170, y: 0.070), CGPoint(x: 0.171, y: 0.120), CGPoint(x: 0.182, y: 0.142), tip,
            ]
        )
        private static let crown = CGPoint(x: 0, y: -0.122)
        /// How far behind the head's middle the back of the mane hangs, and its narrowest, side on.
        static let backDistance = 0.070
        static let narrowestBack = 0.45
        /// Seen from behind, it covers the back of the head and the neck.
        static let back = Tress(
            inner: [
                crown, CGPoint(x: -0.130, y: -0.130), CGPoint(x: -0.110, y: 0.040),
                CGPoint(x: -0.074, y: 0.130), CGPoint(x: -0.054, y: 0.190), CGPoint(x: -0.010, y: 0.210), CGPoint(x: 0.012, y: 0.236),
            ],
            outer: [
                crown, CGPoint(x: 0.130, y: -0.130), CGPoint(x: 0.110, y: 0.040),
                CGPoint(x: 0.074, y: 0.130), CGPoint(x: 0.062, y: 0.180), CGPoint(x: 0.030, y: 0.200), CGPoint(x: 0.012, y: 0.236),
            ]
        )
    }

    private enum Horn {
        static let tipHeight = 0.220
        static let baseHeight = 0.056
        static let baseHalfWidth = 0.036
        static let tipHalfWidth = 0.005
        static let grooves = 5
        static let grooveWidth = 0.0075
        /// How far in front of the head's middle the horn stands, as a share of the head's radius:
        /// it moves sideways with the forehead as the head turns.
        static let forwardness = 0.62
        /// How far the horn points forward, in degrees: seen side on it leans that way.
        static let lean = 24.0

        static var outline: Path {
            var path = Path()
            path.move(to: CGPoint(x: -baseHalfWidth, y: -baseHeight))
            path.addLine(to: CGPoint(x: -tipHalfWidth, y: -tipHeight + tipHalfWidth))
            path.addQuadCurve(to: CGPoint(x: tipHalfWidth, y: -tipHeight + tipHalfWidth), control: CGPoint(x: 0, y: -tipHeight - tipHalfWidth))
            path.addLine(to: CGPoint(x: baseHalfWidth, y: -baseHeight))
            path.addQuadCurve(to: CGPoint(x: -baseHalfWidth, y: -baseHeight), control: CGPoint(x: 0, y: -baseHeight + baseHalfWidth * 0.6))
            path.closeSubpath()
            return path
        }
    }

    /// The head keeps its shape as the unicorn turns; the snout, the eyes and the forelock slide
    /// across it (I-020) and keep some of their width, so side on it still has a face. The horn
    /// leans the way it faces, and the mane goes from behind the head to in front of it.
    private func drawHead(in head: GraphicsContext, turn: Turn) {
        let showsFace = turn.headSideScale > Head.faceGone
        drawSideMane(in: head, turn: turn)
        if !showsFace {
            drawHorn(in: head, turn: turn)
        }
        drawEars(in: head, turn: turn)
        let snoutPlace = CGAffineTransform(translationX: turn.faceShift(radius: Head.snoutDistance), y: 0)
            .scaledBy(x: max(turn.headSideScale, Head.narrowestSnout), y: 1)
        let snout = Path(ellipseIn: CGRect(
            x: Head.snoutCenter.x - Head.snoutHalfWidth, y: Head.snoutCenter.y - Head.snoutHalfHeight,
            width: 2 * Head.snoutHalfWidth, height: 2 * Head.snoutHalfHeight
        ))
        // Facing the viewer the snout lies inside the head.
        let sticksOut = showsFace && !snoutPlace.isIdentity
        let shape = sticksOut ? Head.outline.union(snout.applying(snoutPlace)) : Head.outline
        Self.fill(shape, color: look.coat, edge: look.outline, in: head)
        guard showsFace else {
            drawBackMane(in: head, turn: turn)
            return
        }
        var markings = head
        markings.clip(to: shape)
        markings.concatenate(snoutPlace)
        drawMarkings(in: markings)
        var front = head
        front.concatenate(snoutPlace)
        drawSnout(in: front)
        drawEyes(in: head, turn: turn)
        drawForelock(in: front)
        drawHorn(in: head, turn: turn)
    }

    /// The mane falls to its left and a little behind it, so the turn moves it round the head: to the
    /// right of the screen facing the viewer, to the left facing away.
    private func drawSideMane(in head: GraphicsContext, turn: Turn) {
        let position = turn.headSideScale - turn.faceShift(radius: 1) * Mane.depth
        var mane = head
        mane.scaleBy(x: max(min(position, 1), -1), y: 1)
        draw(Mane.side, in: mane)
    }

    private func drawBackMane(in head: GraphicsContext, turn: Turn) {
        var back = head
        // The back of the head slides the other way from the face.
        back.translateBy(x: -turn.faceShift(radius: Mane.backDistance), y: 0)
        back.scaleBy(x: max(abs(turn.headSideScale), Mane.narrowestBack), y: 1)
        draw(Mane.back, in: back)
    }

    /// The ears move in towards the middle as the head turns but keep their size, like the dino's fins.
    private func drawEars(in head: GraphicsContext, turn: Turn) {
        for side in Self.sides {
            let outwards = turn.headSideScale >= 0 ? side : -side
            let root = CGPoint(x: Head.earRoot.x * side * turn.headSideScale, y: Head.earRoot.y)
            var ear = Sketch.frame(head, at: root, tilt: 0)
            ear.scaleBy(x: outwards, y: 1)
            ear.rotate(by: .degrees(Head.earLean))
            Self.fill(Head.ear(scale: 1), color: look.coat, edge: look.outline, in: ear)
            if turn.isFacingFront {
                ear.fill(Head.ear(scale: Head.innerEarScale), with: .color(look.innerEar))
            }
        }
    }

    /// The muzzle and the cheeks are colours on the coat, so they are cut off at the head's edge.
    private func drawMarkings(in front: GraphicsContext) {
        Sketch.ellipse(at: Head.muzzleCenter, radiusX: Head.muzzleHalfWidth, radiusY: Head.muzzleHalfHeight, color: look.muzzle, in: front)
        for side in Self.sides {
            let cheek = CGPoint(x: Head.cheekOffset.x * side, y: Head.cheekOffset.y)
            Sketch.ellipse(at: cheek, radiusX: Head.cheekHalfWidth, radiusY: Head.cheekHalfHeight, color: look.cheeks, in: front)
        }
    }

    private func drawSnout(in front: GraphicsContext) {
        for side in Self.sides {
            let nostril = CGPoint(x: Head.nostrilOffset.x * side, y: Head.nostrilOffset.y)
            Sketch.ellipse(at: nostril, radiusX: Head.nostrilHalfWidth, radiusY: Head.nostrilHalfHeight, color: look.nostrils, in: front)
        }
        front.stroke(Head.smile, with: .color(skin.ink), style: StrokeStyle(lineWidth: Head.smileWidth, lineCap: .round))
    }

    private func drawForelock(in front: GraphicsContext) {
        for lock in Head.forelocks {
            let width = Head.forelockWidth + 2 * Self.edgeWidth
            front.stroke(Head.forelock(lock), with: .color(look.hairOutline), style: StrokeStyle(lineWidth: width, lineCap: .round))
        }
        for lock in Head.forelocks {
            let color = look.rainbow[lock.color % look.rainbow.count]
            front.stroke(Head.forelock(lock), with: .color(color), style: StrokeStyle(lineWidth: Head.forelockWidth, lineCap: .round))
        }
    }

    /// Side on, only the near eye shows, a little narrower than from the front.
    private func drawEyes(in head: GraphicsContext, turn: Turn) {
        for side in Self.sides where turn.isInFront(side: side, depth: Head.eyeDepth) {
            let x = Head.eyeOffset.x * side * turn.headSideScale + turn.faceShift(radius: Head.eyeDistance)
            var eye = Sketch.frame(head, at: CGPoint(x: x, y: Head.eyeOffset.y), tilt: 0)
            eye.scaleBy(x: max(turn.headSideScale, Head.narrowestSnout), y: 1)
            drawEye(at: .zero, in: eye)
        }
    }

    private func drawEye(at eye: CGPoint, in face: GraphicsContext) {
        Sketch.ellipse(at: eye, radiusX: Head.eyeHalfWidth, radiusY: Head.eyeHalfHeight, color: skin.ink, in: face)
        let highlight = CGPoint(x: eye.x + Head.highlightOffset.x, y: eye.y + Head.highlightOffset.y)
        Sketch.circle(at: highlight, radius: Head.highlightRadius, color: .white, in: face)
        let sparkle = CGPoint(x: eye.x + Head.sparkleOffset.x, y: eye.y + Head.sparkleOffset.y)
        Sketch.circle(at: sparkle, radius: Head.sparkleRadius, color: .white, in: face)
    }

    /// The horn stands on the forehead: it moves sideways and leans with it, but never gets thinner,
    /// because it is round. From behind, its upper part shows over the head.
    private func drawHorn(in head: GraphicsContext, turn: Turn) {
        let sideways = turn.faceShift(radius: 1)
        var horn = head
        horn.translateBy(x: sideways * Head.radius * Horn.forwardness, y: -Horn.baseHeight)
        horn.rotate(by: .degrees(sideways * Horn.lean))
        horn.translateBy(x: 0, y: Horn.baseHeight)
        Self.fill(Horn.outline, color: look.horn, edge: look.hornGroove, in: horn)
        horn.clip(to: Horn.outline)
        let spacing = (Horn.tipHeight - Horn.baseHeight) / (Double(Horn.grooves) + 0.4)
        let reach = Horn.baseHalfWidth * 1.2
        for index in 0..<Horn.grooves {
            let height = Horn.baseHeight + spacing * (Double(index) + 0.55)
            let slope = Horn.baseHalfWidth * 0.34
            Sketch.stroke(
                [CGPoint(x: -reach, y: -height + slope), CGPoint(x: reach, y: -height - slope)],
                width: Horn.grooveWidth, color: look.hornGroove, in: horn
            )
        }
    }

    // MARK: - Helpers

    /// A shape with the thin edge round it: the edge is stroked first and the fill covers its inner half.
    private static func fill(_ path: Path, color: Color, edge: Color, in context: GraphicsContext) {
        context.stroke(path, with: .color(edge), style: StrokeStyle(lineWidth: 2 * edgeWidth, lineJoin: .round))
        context.fill(path, with: .color(color))
    }
}

/// A lock of long hair in stripes: the space between two edges that start apart and meet at the tip.
/// Every stripe runs the whole length and narrows with it, so all of them end in the tip.
struct Tress: Equatable {
    /// Each edge is a chain of cubic curves: a start, then two control points and an end for each
    /// curve. Both have as many points, and the same last one.
    let inner: [CGPoint]
    let outer: [CGPoint]

    /// The same lock with its tip `height` higher and its root where it was.
    func raised(by height: Double) -> Tress {
        func raise(_ edge: [CGPoint]) -> [CGPoint] {
            edge.enumerated().map { index, point in
                let share = Double(index) / Double(max(edge.count - 1, 1))
                return CGPoint(x: point.x, y: point.y - height * share)
            }
        }
        return Tress(inner: raise(inner), outer: raise(outer))
    }

    /// The part of the lock from `share` of the way across it (0 the inner edge) to the outer edge.
    func stripe(from share: Double) -> Path {
        let start = zip(inner, outer).map { Sketch.point(share, from: $0, to: $1) }
        let back = Array(outer.reversed())
        guard let first = start.first, let last = back.first else { return Path() }
        var path = Path()
        path.move(to: first)
        Self.addCurves(start, to: &path)
        path.addLine(to: last)
        Self.addCurves(back, to: &path)
        path.closeSubpath()
        return path
    }

    /// An edge round the whole lock, then the stripes from the inside out, each over the rest of the
    /// one before, so no gap shows between two.
    func draw(_ colors: [Color], edge: Color, in context: GraphicsContext) {
        context.stroke(stripe(from: 0), with: .color(edge), style: StrokeStyle(lineWidth: 2 * Sketch.edgeWidth, lineJoin: .round))
        for (index, color) in colors.enumerated() {
            context.fill(stripe(from: Double(index) / Double(colors.count)), with: .color(color))
        }
    }

    /// The curves of a chain whose first point the path is already at.
    private static func addCurves(_ chain: [CGPoint], to path: inout Path) {
        for index in stride(from: 1, to: chain.count - 2, by: 3) {
            path.addCurve(to: chain[index + 2], control1: chain[index], control2: chain[index + 1])
        }
    }
}
