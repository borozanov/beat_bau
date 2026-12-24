import SwiftUI

/// The app's name in letters of our own: thick round strokes, like the app's rounded labels.
/// Drawn here because Apple's rounded system font may not be used for artwork.
struct Wordmark: View {
    let height: CGFloat
    let color: Color

    var body: some View {
        WordmarkShape()
            .stroke(
                color,
                style: StrokeStyle(lineWidth: height * WordmarkShape.strokeShare, lineCap: .round, lineJoin: .round)
            )
            .padding(height * WordmarkShape.strokeShare / 2)
            .frame(width: height * WordmarkShape.aspect, height: height)
            .accessibilityLabel(Text(verbatim: Letter.name.map(\.rawValue).joined()))
    }
}

/// The centre lines of the letters, one after the other. A capital is 1 high.
struct WordmarkShape: Shape {
    /// The stroke's width over the wordmark's height, edges included.
    static let strokeShare: CGFloat = 0.17
    /// Room between two letters' centre lines; the strokes take a part of it.
    private static let gap: CGFloat = 0.34

    private static let lettersWidth = Letter.name.map(\.width).reduce(0, +) + gap * CGFloat(Letter.name.count - 1)
    /// Width over height of the whole wordmark, strokes included.
    static let aspect = lettersWidth * (1 - strokeShare) + strokeShare

    func path(in rect: CGRect) -> Path {
        var word = Path()
        var x: CGFloat = 0
        for letter in Letter.name {
            word.addPath(letter.path, transform: CGAffineTransform(translationX: x, y: 0))
            x += letter.width + Self.gap
        }
        return word.applying(
            CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: rect.height, y: rect.height)
        )
    }
}

/// The letters "BeatBau" needs, as centre lines on a grid where a capital is 1 high and y grows
/// downwards.
enum Letter: String, CaseIterable {
    case capitalB = "B"
    case e, a, t, u

    static let name: [Letter] = [.capitalB, .e, .a, .t, .capitalB, .a, .u]

    /// The top of a small letter, and the radius of its round part.
    private static let bowl: CGFloat = 0.33
    private static let bowlCenterY: CGFloat = 1 - bowl
    private static let xHeight: CGFloat = 1 - 2 * bowl
    private static let waist: CGFloat = 0.47
    /// Where the capital's upper bowl starts to turn, and how wide its lower one reaches.
    private static let upperTurn: CGFloat = 0.28
    private static let capitalWidth: CGFloat = 0.58
    private static let crossbar: CGFloat = 0.44
    private static let tTop: CGFloat = 0.06

    var width: CGFloat {
        switch self {
        case .capitalB: Self.capitalWidth
        case .e, .a, .u: 2 * Self.bowl
        case .t: Self.crossbar
        }
    }

    var path: Path {
        switch self {
        case .capitalB: Self.capitalBPath
        case .e: Self.ePath
        case .a: Self.aPath
        case .t: Self.tPath
        case .u: Self.uPath
        }
    }

    private static var capitalBPath: Path {
        let upper = waist / 2
        let lower = (1 - waist) / 2
        return Path { path in
            path.move(to: CGPoint(x: 0, y: waist))
            path.addLine(to: .zero)
            path.addLine(to: CGPoint(x: upperTurn, y: 0))
            path.addArc(center: CGPoint(x: upperTurn, y: upper), radius: upper, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
            path.addLine(to: CGPoint(x: 0, y: waist))
            path.addLine(to: CGPoint(x: 0, y: 1))
            path.addLine(to: CGPoint(x: capitalWidth - lower, y: 1))
            path.addArc(center: CGPoint(x: capitalWidth - lower, y: 1 - lower), radius: lower, startAngle: .degrees(90), endAngle: .degrees(-90), clockwise: true)
        }
    }

    private static var ePath: Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: bowlCenterY))
            path.addLine(to: CGPoint(x: 2 * bowl, y: bowlCenterY))
            path.addArc(center: bowlCenter, radius: bowl, startAngle: .degrees(0), endAngle: .degrees(56), clockwise: true)
        }
    }

    private static var aPath: Path {
        Path { path in
            path.addEllipse(in: CGRect(x: 0, y: xHeight, width: 2 * bowl, height: 2 * bowl))
            path.move(to: CGPoint(x: 2 * bowl, y: xHeight))
            path.addLine(to: CGPoint(x: 2 * bowl, y: 1))
        }
    }

    private static var tPath: Path {
        Path { path in
            path.move(to: CGPoint(x: crossbar / 2, y: tTop))
            path.addLine(to: CGPoint(x: crossbar / 2, y: 1))
            path.move(to: CGPoint(x: 0, y: xHeight))
            path.addLine(to: CGPoint(x: crossbar, y: xHeight))
        }
    }

    private static var uPath: Path {
        Path { path in
            path.move(to: CGPoint(x: 0, y: xHeight))
            path.addLine(to: CGPoint(x: 0, y: bowlCenterY))
            path.addArc(center: bowlCenter, radius: bowl, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
            path.move(to: CGPoint(x: 2 * bowl, y: xHeight))
            path.addLine(to: CGPoint(x: 2 * bowl, y: 1))
        }
    }

    private static var bowlCenter: CGPoint { CGPoint(x: bowl, y: bowlCenterY) }
}
