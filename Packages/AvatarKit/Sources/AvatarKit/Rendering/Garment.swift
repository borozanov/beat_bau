import SwiftUI

/// Clothes more than one figure wears: the boy's and the dog's T-shirt, the girl's and the cat's
/// dress. Shapes are in the body's frame (origin at the hip, upright, see `Sketch.frame`);
/// shoulders are at y = -0.24.
enum Garment {
    /// A T-shirt from the shoulders to just above the hip.
    static let tShirt = CGRect(x: -0.11, y: -0.28, width: 0.22, height: 0.25)
    static let tShirtCorner = 0.05
    /// Below the T-shirt, over the tops of the legs: the boy's shorts, the dog's furry hips.
    static let hips = CGRect(x: -0.105, y: -0.08, width: 0.21, height: 0.11)
    static let hipsCorner = 0.035
    /// How much of the upper arm a short sleeve covers.
    static let sleeveLength = 0.5
    static let sleeveWidth = 0.085
    /// A dress has puffed sleeves, wider than a T-shirt's.
    static let puffedSleeveWidth = 0.095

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

    static func fill(_ rect: CGRect, cornerRadius: Double, color: Color, in body: GraphicsContext) {
        body.fill(Path(roundedRect: rect, cornerRadius: cornerRadius), with: .color(color))
    }

    /// The dress with a thin edge in `edge` round it (I-034): the outline is stroked on the
    /// dress's outline and the fill covers its inner half, so `Sketch.edgeWidth` shows outside.
    static func drawDress(color: Color, edge: Color, in body: GraphicsContext) {
        body.stroke(dress, with: .color(edge), style: StrokeStyle(lineWidth: 2 * Sketch.edgeWidth, lineJoin: .round))
        body.fill(dress, with: .color(color))
    }

    /// The T-shirt with a thin edge in `edge` round it (I-034).
    static func drawTShirt(color: Color, edge: Color, in body: GraphicsContext) {
        let outline = tShirt.insetBy(dx: -Sketch.edgeWidth, dy: -Sketch.edgeWidth)
        fill(outline, cornerRadius: tShirtCorner + Sketch.edgeWidth, color: edge, in: body)
        fill(tShirt, cornerRadius: tShirtCorner, color: color, in: body)
    }

    /// A short sleeve over the top of the upper arm, with a thin edge in `edge` so it stands out
    /// from the clothes in the same colour (I-034). Drawn after the arm, in the figure's frame.
    static func sleeve(on arm: HumanoidSkeleton.LimbPoints, width: Double, color: Color, edge: Color, in context: GraphicsContext) {
        let end = Sketch.point(sleeveLength, from: arm.root, to: arm.joint)
        Sketch.outlinedStroke([arm.root, end], width: width, color: color, edge: edge, in: context)
    }
}
