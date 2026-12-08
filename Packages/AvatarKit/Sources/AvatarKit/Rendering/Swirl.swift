import SwiftUI

/// The swirl around a spinning dancer: streaks on flat rings (seen slightly from above) at the
/// waist and the knees, turning with the body. Each streak is split where it passes the sides,
/// so the part behind the dancer is drawn before the body and the part in front after it (I-019).
///
/// Pure geometry in figure units, in the canvas frame the figure stands in (origin on the ground
/// under the body, y down); `SwirlDrawing` paints it.
struct SwirlGeometry: Equatable {
    /// One visible piece of a streak, entirely in front of the dancer or entirely behind it.
    struct Piece: Equatable {
        let points: [CGPoint]
        /// For each point, how far along its streak it is: 0 at the tail, 1 at the head.
        let progress: [Double]
        let isInFront: Bool
    }

    struct Ring {
        /// Height of the ring's centre above the hip (negative is up, as y points down).
        let offsetFromHip: Double
        let radius: Double
        /// Where its first streak starts, in degrees round the ring, so the rings don't line up.
        let phase: Double
    }

    static let rings = [
        Ring(offsetFromHip: -0.12, radius: 0.25, phase: 0),
        Ring(offsetFromHip: 0.17, radius: 0.21, phase: 90),
    ]
    /// How flat a ring looks: its height as a fraction of its width.
    private static let ringFlatness = 0.28
    private static let streaksPerRing = 2
    /// How far round the ring one streak reaches, in degrees.
    private static let streakLength = 110.0
    private static let sampleStep = 5.0

    let pieces: [Piece]

    /// `spin` in degrees, as in `Pose.spin`; `hip` from the dancer's skeleton.
    init(spin: Double, hip: CGPoint) {
        var pieces: [Piece] = []
        for ring in Self.rings {
            let center = CGPoint(x: hip.x, y: hip.y + ring.offsetFromHip)
            for streak in 0..<Self.streaksPerRing {
                // A streak turns with the body: at angle t a point is at x = r·cos t and in front
                // of the dancer while sin t > 0, the same convention `Turn` uses for the arms.
                let start = spin + ring.phase + Double(streak) * 360 / Double(Self.streaksPerRing)
                pieces += Self.pieces(of: ring, center: center, from: start)
            }
        }
        self.pieces = pieces
    }

    private static func pieces(of ring: Ring, center: CGPoint, from start: Double) -> [Piece] {
        let steps = Int((streakLength / sampleStep).rounded())
        var result: [Piece] = []
        var current: [CGPoint] = []
        var progress: [Double] = []
        var currentInFront: Bool?
        for step in 0...steps {
            let fraction = Double(step) / Double(steps)
            let angle = (start + Double(step) * sampleStep) * .pi / 180
            let point = CGPoint(
                x: center.x + ring.radius * cos(angle),
                y: center.y + ring.radius * ringFlatness * sin(angle)
            )
            let isInFront = sin(angle) > 0
            if let side = currentInFront, side != isInFront {
                // Share the crossing point so the two pieces join without a gap.
                result.append(Piece(points: current + [point], progress: progress + [fraction], isInFront: side))
                current = []
                progress = []
            }
            current.append(point)
            progress.append(fraction)
            currentInFront = isInFront
        }
        if let side = currentInFront, current.count > 1 {
            result.append(Piece(points: current, progress: progress, isInFront: side))
        }
        return result
    }
}

/// Paints the swirl's streaks like a swoosh: thin at the tail, full at the head, a soft tint of
/// the dancer's main colour round a white core.
struct SwirlDrawing {
    private static let haloWidth = 0.045
    private static let coreWidth = 0.018
    /// The tail's width as a fraction of the head's.
    private static let tailWidth = 0.15
    private static let haloOpacity = 0.45
    private static let coreOpacity = 0.9

    let geometry: SwirlGeometry
    /// 0 to 1, from `Pose.swirl`.
    let strength: Double
    let tint: Color

    func draw(inFront: Bool, in context: GraphicsContext) {
        guard strength > 0 else { return }
        let pieces = geometry.pieces.filter { $0.isInFront == inFront }
        // Each streak is many short segments; a layer per colour keeps their overlapping round
        // ends from showing as beads when the colour is see-through.
        layer(opacity: Self.haloOpacity * strength, in: context) { layer in
            for piece in pieces { Self.taperedStroke(piece, width: Self.haloWidth, color: tint, in: layer) }
        }
        layer(opacity: Self.coreOpacity * strength, in: context) { layer in
            for piece in pieces { Self.taperedStroke(piece, width: Self.coreWidth, color: .white, in: layer) }
        }
    }

    private func layer(opacity: Double, in context: GraphicsContext, draw: (GraphicsContext) -> Void) {
        var context = context
        context.opacity = opacity
        context.drawLayer { draw($0) }
    }

    private static func taperedStroke(_ piece: SwirlGeometry.Piece, width: Double, color: Color, in context: GraphicsContext) {
        for index in piece.points.indices.dropLast() {
            let along = piece.progress[index + 1]
            let segmentWidth = width * (tailWidth + (1 - tailWidth) * along)
            Sketch.stroke([piece.points[index], piece.points[index + 1]], width: segmentWidth, color: color, in: context)
        }
    }
}
