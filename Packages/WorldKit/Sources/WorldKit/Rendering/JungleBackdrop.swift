import SwiftUI

/// The jungle (D16): a sky over green hills, a small volcano at the back, big leaves at the sides,
/// flowers on the ground and fireflies in the air. Asleep it is grey and still; each layer of the
/// music brings back one part (`JungleScene`), and while the music plays the parts move on the
/// beat. The dancer stands in the middle, on the grass, so the middle stays clear.
/// With Reduce Motion nothing moves; the colours still show how awake the jungle is.
struct JungleBackdrop: View {
    let layers: WorldLayers
    let cue: SceneCue

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Where the grass begins, as a share of the height; the dancer's feet are below it.
    private static let groundLine = 0.8
    /// How far a leaf leans each way on the beat, in degrees.
    private static let swayDegrees = 5.0
    private static let fireflySpots: [CGPoint] = [
        CGPoint(x: 0.16, y: 0.30), CGPoint(x: 0.30, y: 0.16), CGPoint(x: 0.27, y: 0.50),
        CGPoint(x: 0.66, y: 0.18), CGPoint(x: 0.86, y: 0.40), CGPoint(x: 0.90, y: 0.62),
        CGPoint(x: 0.10, y: 0.60),
    ]
    private static let flowerSpots: [CGPoint] = [
        CGPoint(x: 0.20, y: 0.88), CGPoint(x: 0.80, y: 0.9), CGPoint(x: 0.33, y: 0.95),
    ]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                sky
                volcano(in: size)
                hills(in: size)
                ground(in: size)
                leaves(in: size)
                flowers(in: size)
                fireflies(in: size)
            }
            .frame(width: size.width, height: size.height)
        }
        .animation(motion, value: cue)
    }

    // MARK: - Parts

    private var sky: some View {
        let awake = JungleScene.awakeness(of: layers)
        return LinearGradient(
            colors: [
                Palette.skyAsleepTop.mixed(with: Palette.skyTop, by: awake).color,
                Palette.skyAsleepBottom.mixed(with: Palette.skyBottom, by: awake).color,
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func volcano(in size: CGSize) -> some View {
        let isAwake = JungleScene.isAwake(.volcano, in: layers)
        let crater = CGPoint(x: size.width * 0.72, y: size.height * 0.42)
        let puffs = isAwake && JungleScene.puffs(at: cue)
        return ZStack {
            VolcanoShape()
                .fill((isAwake ? Palette.volcano : Palette.asleepDark).color)
                .frame(width: size.width * 0.56, height: size.height * 0.4)
                .position(x: crater.x, y: crater.y + size.height * 0.2)
            if isAwake {
                Ellipse()
                    .fill(Palette.lava.color.opacity(puffs ? 1 : 0.6))
                    .frame(width: size.width * 0.1, height: size.height * 0.03)
                    .position(crater)
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(0.85))
                        .frame(width: size.height * (0.05 + 0.02 * Double(index)))
                        .scaleEffect(puffs ? 1.15 : 0.8)
                        .position(
                            x: crater.x + size.width * 0.03 * Double(index - 1),
                            y: crater.y - size.height * (0.06 + 0.06 * Double(index))
                        )
                }
            }
        }
    }

    private func hills(in size: CGSize) -> some View {
        let isAwake = JungleScene.isAwake(.leaves, in: layers)
        let near = isAwake ? Palette.hill : Palette.asleepLight
        let far = isAwake ? Palette.hill.mixed(with: Palette.hillDark, by: 0.4) : Palette.asleepMid
        return ZStack {
            Ellipse()
                .fill(near.color)
                .frame(width: size.width * 0.9, height: size.height * 0.36)
                .position(x: size.width * 0.18, y: size.height * Self.groundLine)
            Ellipse()
                .fill(far.color)
                .frame(width: size.width * 0.8, height: size.height * 0.3)
                .position(x: size.width * 0.86, y: size.height * Self.groundLine)
        }
    }

    private func ground(in size: CGSize) -> some View {
        let color = JungleScene.isAwake(.leaves, in: layers) ? Palette.grass : Palette.asleepMid
        return Rectangle()
            .fill(color.color)
            .frame(width: size.width, height: size.height * (1 - Self.groundLine))
            .position(x: size.width / 2, y: size.height * (1 + Self.groundLine) / 2)
    }

    private func leaves(in size: CGSize) -> some View {
        let isAwake = JungleScene.isAwake(.leaves, in: layers)
        let lean = isAwake ? JungleScene.sway(at: cue) * Self.swayDegrees : 0
        let light = (isAwake ? Palette.leaf : Palette.asleepMid).color
        let dark = (isAwake ? Palette.leafDark : Palette.asleepDark).color
        let vein = (isAwake ? Palette.leafVein : Palette.asleepLight).color
        let height = size.height * 0.7
        return ZStack {
            leaf(dark, vein, height: height, tilt: -30 + lean, base: CGPoint(x: size.width * 0.02, y: size.height))
            leaf(light, vein, height: height * 0.6, tilt: -6 + lean, base: CGPoint(x: size.width * 0.1, y: size.height))
            leaf(dark, vein, height: height, tilt: 30 + lean, base: CGPoint(x: size.width * 0.98, y: size.height))
            leaf(light, vein, height: height * 0.6, tilt: 6 + lean, base: CGPoint(x: size.width * 0.9, y: size.height))
            leaf(light, vein, height: height * 0.6, tilt: 140 + lean, base: CGPoint(x: 0, y: 0))
            leaf(dark, vein, height: height * 0.45, tilt: 112 + lean, base: CGPoint(x: size.width * 0.1, y: 0))
            leaf(light, vein, height: height * 0.6, tilt: -140 + lean, base: CGPoint(x: size.width, y: 0))
            leaf(dark, vein, height: height * 0.45, tilt: -112 + lean, base: CGPoint(x: size.width * 0.9, y: 0))
        }
    }

    /// A leaf growing from `base`, tilted from upright by `tilt` degrees about its stalk.
    private func leaf(_ color: Color, _ vein: Color, height: CGFloat, tilt: Double, base: CGPoint) -> some View {
        LeafShape()
            .fill(color)
            .overlay(LeafVein().stroke(vein, style: StrokeStyle(lineWidth: max(1.5, height * 0.012), lineCap: .round)))
            .frame(width: height * 0.42, height: height)
            .rotationEffect(.degrees(tilt), anchor: .bottom)
            .position(x: base.x, y: base.y - height / 2)
    }

    private func flowers(in size: CGSize) -> some View {
        let isAwake = JungleScene.isAwake(.flowers, in: layers)
        let bobs = isAwake && JungleScene.bobs(at: cue)
        let diameter = size.height * 0.09
        return ForEach(Self.flowerSpots.indices, id: \.self) { index in
            let spot = Self.flowerSpots[index]
            FlowerShape()
                .fill((isAwake ? Palette.petals[index % Palette.petals.count] : Palette.asleepLight).color)
                .overlay(Circle().fill((isAwake ? Palette.flowerHeart : Palette.asleepMid).color).frame(width: diameter * 0.3))
                .frame(width: diameter, height: diameter)
                .scaleEffect(isAwake ? (bobs ? 1.15 : 1) : 0.6)
                .position(x: size.width * spot.x, y: size.height * spot.y)
        }
    }

    private func fireflies(in size: CGSize) -> some View {
        let isAwake = JungleScene.isAwake(.fireflies, in: layers)
        let diameter = size.height * 0.03
        return ForEach(Self.fireflySpots.indices, id: \.self) { index in
            let spot = Self.fireflySpots[index]
            let isLit = isAwake && JungleScene.isLit(firefly: index, at: cue)
            Circle()
                .fill(Palette.firefly.color)
                .frame(width: diameter, height: diameter)
                .shadow(color: Palette.firefly.color, radius: isLit ? diameter : 0)
                .opacity(isAwake ? (isLit ? 1 : 0.35) : 0)
                .position(x: size.width * spot.x, y: size.height * spot.y)
        }
    }

    /// Each change of the cue moves the parts over half a beat, the time until the next change.
    private var motion: Animation? {
        guard !reduceMotion, case let .beat(beat) = cue else { return nil }
        return .easeInOut(duration: beat.beatDuration.seconds / 2)
    }
}

// MARK: - Colours

/// The jungle's colours, and the greys it shows asleep.
private enum Palette {
    static let skyTop = RGB(0.55, 0.85, 0.80)
    static let skyBottom = RGB(0.93, 0.97, 0.78)
    static let skyAsleepTop = RGB(0.62, 0.66, 0.70)
    static let skyAsleepBottom = RGB(0.84, 0.85, 0.87)
    static let hill = RGB(0.47, 0.76, 0.45)
    static let hillDark = RGB(0.25, 0.50, 0.30)
    static let grass = RGB(0.42, 0.72, 0.33)
    static let leaf = RGB(0.30, 0.68, 0.36)
    static let leafDark = RGB(0.16, 0.50, 0.28)
    static let leafVein = RGB(0.62, 0.85, 0.55)
    static let volcano = RGB(0.58, 0.44, 0.38)
    static let lava = RGB(1.0, 0.55, 0.15)
    static let petals = [RGB(1.0, 0.45, 0.62), RGB(1.0, 0.68, 0.20), RGB(0.70, 0.45, 0.95)]
    static let flowerHeart = RGB(1.0, 0.88, 0.30)
    static let firefly = RGB(1.0, 0.95, 0.45)
    static let asleepLight = RGB(0.74, 0.76, 0.78)
    static let asleepMid = RGB(0.62, 0.64, 0.66)
    static let asleepDark = RGB(0.48, 0.50, 0.53)
}

/// A colour that can be mixed with another, so the sky can be partly awake.
struct RGB: Equatable {
    let red: Double
    let green: Double
    let blue: Double

    init(_ red: Double, _ green: Double, _ blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    /// This colour moved `amount` of the way (0...1) towards `other`.
    func mixed(with other: RGB, by amount: Double) -> RGB {
        let amount = min(max(amount, 0), 1)
        return RGB(
            red + (other.red - red) * amount,
            green + (other.green - green) * amount,
            blue + (other.blue - blue) * amount
        )
    }

    var color: Color {
        Color(red: red, green: green, blue: blue)
    }
}

// MARK: - Shapes

/// A big tropical leaf, pointed at the tip, its stalk at the bottom middle.
private struct LeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let stalk = CGPoint(x: rect.midX, y: rect.maxY)
        let tip = CGPoint(x: rect.midX, y: rect.minY)
        path.move(to: stalk)
        path.addCurve(
            to: tip,
            control1: CGPoint(x: rect.minX - rect.width * 0.2, y: rect.maxY - rect.height * 0.35),
            control2: CGPoint(x: rect.minX + rect.width * 0.1, y: rect.minY + rect.height * 0.15)
        )
        path.addCurve(
            to: stalk,
            control1: CGPoint(x: rect.maxX - rect.width * 0.1, y: rect.minY + rect.height * 0.15),
            control2: CGPoint(x: rect.maxX + rect.width * 0.2, y: rect.maxY - rect.height * 0.35)
        )
        path.closeSubpath()
        return path
    }
}

/// The midrib of a `LeafShape`, from the stalk almost to the tip.
private struct LeafVein: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.12),
            control: CGPoint(x: rect.midX + rect.width * 0.08, y: rect.midY)
        )
        return path
    }
}

/// A volcano: a wide cone with a flat top for its crater.
private struct VolcanoShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX - rect.width * 0.12, y: rect.minY),
            control: CGPoint(x: rect.midX - rect.width * 0.2, y: rect.maxY - rect.height * 0.3)
        )
        path.addLine(to: CGPoint(x: rect.midX + rect.width * 0.12, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY),
            control: CGPoint(x: rect.midX + rect.width * 0.2, y: rect.maxY - rect.height * 0.3)
        )
        path.closeSubpath()
        return path
    }
}

/// A flower of five round petals.
private struct FlowerShape: Shape {
    private static let petalCount = 5

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(rect.width, rect.height) / 4
        for index in 0..<Self.petalCount {
            let angle = Double(index) / Double(Self.petalCount) * 2 * .pi - .pi / 2
            let center = CGPoint(x: rect.midX + cos(angle) * radius, y: rect.midY + sin(angle) * radius)
            path.addEllipse(in: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
        }
        return path
    }
}

extension Duration {
    /// The duration in seconds, for an animation.
    var seconds: Double {
        let parts = components
        return Double(parts.seconds) + Double(parts.attoseconds) / 1e18
    }
}
