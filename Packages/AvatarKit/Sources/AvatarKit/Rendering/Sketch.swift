import SwiftUI

/// Drawing helpers shared by every figure. Coordinates are figure units; y points down.
enum Sketch {
    private enum Face {
        static let eyeOffset = CGPoint(x: 0.042, y: -0.012)
        static let eyeRadius = 0.028
        static let pupilRadius = 0.014
        static let smileHalfWidth = 0.045
        static let smileTop = 0.035
        static let smileDepth = 0.085
        static let smileWidth = 0.014
    }

    /// The width of the thin darker edge round a part that would otherwise run into another in
    /// the same colour: the dino's body and limbs (I-029), and clothes (I-034). A part is drawn this much wider in the edge colour first, then filled.
    static let edgeWidth = 0.007

    /// A line through `points` with an edge round it: the line `edgeWidth` wider on each side in
    /// `edge` first, then the line itself.
    static func outlinedStroke(_ points: [CGPoint], width: Double, color: Color, edge: Color, in context: GraphicsContext) {
        stroke(points, width: width + 2 * edgeWidth, color: edge, in: context)
        stroke(points, width: width, color: color, in: context)
    }

    /// A context whose origin is `origin`, turned with the body's lean (`tilt`, in degrees),
    /// the same way the skeleton turns the upper body. Draw a head or torso in it as if upright.
    static func frame(_ context: GraphicsContext, at origin: CGPoint, tilt: Double) -> GraphicsContext {
        var frame = context
        frame.translateBy(x: origin.x, y: origin.y)
        frame.rotate(by: .degrees(tilt))
        return frame
    }

    /// A line through `points` with round ends and joins.
    static func stroke(_ points: [CGPoint], width: Double, color: Color, in context: GraphicsContext) {
        guard let first = points.first else { return }
        var path = Path()
        path.move(to: first)
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    /// Both segments of an arm or a leg.
    static func limb(_ limb: HumanoidSkeleton.LimbPoints, width: Double, color: Color, in context: GraphicsContext) {
        stroke([limb.root, limb.joint, limb.tip], width: width, color: color, in: context)
    }

    static func circle(at center: CGPoint, radius: Double, color: Color, in context: GraphicsContext) {
        ellipse(at: center, radiusX: radius, radiusY: radius, color: color, in: context)
    }

    /// SwiftUI draws a very small ellipse as a rectangle, however far the canvas is scaled up, so the
    /// path is always a circle of radius 1 and the canvas is scaled down to its size (I-041).
    static func ellipse(at center: CGPoint, radiusX: Double, radiusY: Double, color: Color, in context: GraphicsContext) {
        guard radiusX > 0, radiusY > 0 else { return }
        var scaled = context
        scaled.translateBy(x: center.x, y: center.y)
        scaled.scaleBy(x: radiusX, y: radiusY)
        scaled.fill(Path(ellipseIn: CGRect(x: -1, y: -1, width: 2, height: 2)), with: .color(color))
    }

    /// The point `fraction` of the way from `start` to `end`.
    static func point(_ fraction: Double, from start: CGPoint, to end: CGPoint) -> CGPoint {
        CGPoint(x: start.x + (end.x - start.x) * fraction, y: start.y + (end.y - start.y) * fraction)
    }

    /// Points on a circle from one angle to another, in degrees. Angles grow clockwise on the
    /// screen, starting from the right, so 270 is the top.
    static func arc(center: CGPoint, radius: Double, from start: Double, to end: Double) -> [CGPoint] {
        let stepDegrees = 6.0
        let steps = max(Int((abs(end - start) / stepDegrees).rounded(.up)), 1)
        return (0...steps).map { step in
            let angle = (start + (end - start) * Double(step) / Double(steps)) * .pi / 180
            return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
        }
    }

    /// Eyes and a smile, in a context centred on the head (see `frame(_:at:tilt:)`).
    static func face(ink: Color, in head: GraphicsContext) {
        eyes(ink: ink, in: head)
        smile(ink: ink, in: head)
    }

    /// Two round eyes looking at the viewer, in a context centred on the head.
    static func eyes(ink: Color, in head: GraphicsContext) {
        for side in [-1.0, 1.0] {
            let eye = CGPoint(x: Face.eyeOffset.x * side, y: Face.eyeOffset.y)
            circle(at: eye, radius: Face.eyeRadius, color: .white, in: head)
            circle(at: eye, radius: Face.pupilRadius, color: ink, in: head)
        }
    }

    private static func smile(ink: Color, in head: GraphicsContext) {
        var path = Path()
        path.move(to: CGPoint(x: -Face.smileHalfWidth, y: Face.smileTop))
        path.addQuadCurve(
            to: CGPoint(x: Face.smileHalfWidth, y: Face.smileTop),
            control: CGPoint(x: 0, y: Face.smileDepth)
        )
        head.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: Face.smileWidth, lineCap: .round))
    }
}
