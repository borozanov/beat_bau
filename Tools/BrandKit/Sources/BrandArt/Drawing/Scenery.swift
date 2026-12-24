import SwiftUI

/// Eight rays from a point, one per count of the beat train.
struct BeatRays: View {
    let color: Color
    var center = UnitPoint.center

    private static let count = 8

    var body: some View {
        Canvas { context, size in
            let middle = CGPoint(x: size.width * center.x, y: size.height * center.y)
            let radius = hypot(size.width, size.height)
            let slice = Angle.degrees(360 / Double(Self.count))
            var rays = Path()
            for index in 0..<Self.count {
                let start = slice * Double(index) - slice / 4
                rays.move(to: middle)
                rays.addArc(center: middle, radius: radius, startAngle: start, endAngle: start + slice / 2, clockwise: false)
                rays.closeSubpath()
            }
            context.fill(rays, with: .color(color))
        }
    }
}

/// The eight counts of a dance as a row of dots, the first one lit, like the dots on a wagon.
struct CountDots: View {
    let size: CGSize

    private static let count = 8
    private static let dotShare: CGFloat = 0.36
    private static let lineShare: CGFloat = 0.14

    var body: some View {
        let cell = size.width / CGFloat(Self.count)
        let dot = min(cell * Self.dotShare, size.height)
        HStack(spacing: 0) {
            ForEach(0..<Self.count, id: \.self) { index in
                Circle()
                    .fill(index == 0 ? Theme.highlight : .clear)
                    .overlay { Circle().strokeBorder(index == 0 ? Theme.highlight : Theme.accent, lineWidth: dot * Self.lineShare) }
                    .frame(width: dot, height: dot)
                    .frame(width: cell)
            }
        }
        .frame(width: size.width, height: size.height)
    }
}

/// Confetti over the whole picture except `clear`. Its places come from a fixed sequence, not from
/// chance, so a picture is the same every time it is drawn.
struct Confetti: View {
    let pieceSize: CGFloat
    let clear: CGRect

    private static let count = 90
    private static let colors = [Theme.highlight, Theme.drum, Theme.background, Theme.right]

    var body: some View {
        Canvas { context, size in
            for index in 1...Self.count {
                let place = CGPoint(
                    x: size.width * Self.spread(index, base: 2),
                    y: size.height * Self.spread(index, base: 3)
                )
                guard !clear.insetBy(dx: -pieceSize, dy: -pieceSize).contains(place) else { continue }
                var piece = context
                piece.translateBy(x: place.x, y: place.y)
                piece.rotate(by: .degrees(Double(index) * 47))
                let isDot = Self.spread(index, base: 5) < 0.5
                let color = Self.colors[Int(Self.spread(index, base: 7) * CGFloat(Self.colors.count))]
                let area = CGRect(
                    x: -pieceSize / 2, y: -pieceSize / 4,
                    width: isDot ? pieceSize / 2 : pieceSize, height: isDot ? pieceSize / 2 : pieceSize / 3
                )
                piece.fill(Path(roundedRect: area, cornerRadius: area.height / 2), with: .color(color))
            }
        }
    }

    /// The Halton sequence: spreads points evenly between 0 and 1 without a visible grid.
    static func spread(_ index: Int, base: Int) -> CGFloat {
        var result: CGFloat = 0
        var fraction: CGFloat = 1
        var rest = index
        while rest > 0 {
            fraction /= CGFloat(base)
            result += fraction * CGFloat(rest % base)
            rest /= base
        }
        return result
    }
}
