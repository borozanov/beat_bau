import SwiftUI

/// Candy (D16, F25), the gingerbread man's world: a mint sky with clouds of candy floss over
/// striped pink and mint candy hills, lollipops at the sides, gumdrops on the icing and sprinkles
/// in the air. Not open yet it is grey and still; each layer of the music has one part in colour
/// (`CandyScene`), and while the music plays the parts move on the beat. The dancer stands in the
/// middle, on the icing, so the middle stays clear and light.
struct CandyBackdrop: View {
    let layers: WorldLayers
    let cue: SceneCue

    /// Where the icing the dancer stands on begins, as a share of the height.
    private static let groundLine = 0.8
    /// How far a lollipop leans each way on the beat, in degrees.
    private static let leanDegrees = 4.0
    /// How far a lollipop dips on the beat, and how high a gumdrop hops, as shares of `unit`.
    private static let dipDepth = 0.03
    private static let hopHeight = 0.05
    /// How wide a wave of the icing is, as a share of `unit`.
    private static let icingWave = 0.17
    /// How big a sprinkle gets as it pops.
    private static let popScale = 1.7

    private static let clouds: [Cloud] = [
        Cloud(spot: CGPoint(x: 0.20, y: 0.17), width: 0.40),
        Cloud(spot: CGPoint(x: 0.84, y: 0.24), width: 0.32),
        Cloud(spot: CGPoint(x: 0.56, y: 0.07), width: 0.26),
    ]
    /// The small ones first, so the big ones stand in front.
    private static let lollipops: [Lollipop] = [
        Lollipop(x: 0.27, height: 0.34, head: 0.17, colour: 1),
        Lollipop(x: 0.74, height: 0.38, head: 0.17, colour: 3),
        Lollipop(x: 0.14, height: 0.52, head: 0.27, colour: 0),
        Lollipop(x: 0.86, height: 0.56, head: 0.27, colour: 2),
    ]
    /// The two in the middle stand beside the feet of one dancer and of two, never between them.
    private static let gumdropSpots: [CGPoint] = [
        CGPoint(x: 0.06, y: 0.95), CGPoint(x: 0.33, y: 0.89), CGPoint(x: 0.67, y: 0.89), CGPoint(x: 0.94, y: 0.95),
    ]
    private static let sprinkleSpots: [CGPoint] = [
        CGPoint(x: 0.04, y: 0.30), CGPoint(x: 0.17, y: 0.05), CGPoint(x: 0.31, y: 0.33),
        CGPoint(x: 0.38, y: 0.13), CGPoint(x: 0.10, y: 0.14), CGPoint(x: 0.47, y: 0.04),
        CGPoint(x: 0.66, y: 0.14), CGPoint(x: 0.69, y: 0.36), CGPoint(x: 0.79, y: 0.07),
        CGPoint(x: 0.74, y: 0.22), CGPoint(x: 0.95, y: 0.11), CGPoint(x: 0.63, y: 0.27),
    ]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                sky
                candyFloss(in: size)
                sprinkles(in: size)
                hills(in: size)
                lollipops(in: size)
                ground(in: size)
                gumdrops(in: size)
            }
            .frame(width: size.width, height: size.height)
            // The hills are whole ovals: their lower half and their far sides are out of the picture.
            .clipped()
        }
        .animation(motion, value: cue)
    }

    // MARK: - Parts

    private var sky: some View {
        let awake = CandyScene.awakeness(of: layers)
        return LinearGradient(
            colors: [
                Palette.skyAsleepTop.mixed(with: Palette.skyTop, by: awake).color,
                Palette.skyAsleepBottom.mixed(with: Palette.skyBottom, by: awake).color,
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func candyFloss(in size: CGSize) -> some View {
        let color = CandyScene.isAwake(.hills, in: layers) ? Palette.candyFloss : Palette.asleepPale
        return ForEach(Self.clouds.indices, id: \.self) { index in
            let cloud = Self.clouds[index]
            let width = Self.unit(of: size) * cloud.width
            CandyFlossShape()
                .fill(color.color)
                .frame(width: width, height: width * CandyFlossShape.heightShare)
                .position(x: size.width * cloud.spot.x, y: size.height * cloud.spot.y)
        }
    }

    private func hills(in size: CGSize) -> some View {
        let isAwake = CandyScene.isAwake(.hills, in: layers)
        let cream = isAwake ? Palette.cream : Palette.asleepPale
        return ZStack {
            hill(isAwake ? Palette.vanilla : Palette.asleepLight, cream, in: size, centre: 0.55, width: 0.70, height: 0.24)
            hill(isAwake ? Palette.pink : Palette.asleepMid, cream, in: size, centre: 0.10, width: 0.84, height: 0.44)
            hill(isAwake ? Palette.mint : Palette.asleepMid, cream, in: size, centre: 0.94, width: 0.76, height: 0.38)
        }
    }

    /// A round hill of striped candy: ever smaller domes, in the hill's colour and cream in turn.
    private func hill(_ color: RGB, _ cream: RGB, in size: CGSize, centre: Double, width: Double, height: Double) -> some View {
        let stripes: [(scale: Double, color: RGB)] = [(1, color), (0.8, cream), (0.6, color), (0.4, cream), (0.2, color)]
        return ZStack {
            ForEach(stripes.indices, id: \.self) { index in
                Ellipse()
                    .fill(stripes[index].color.color)
                    .frame(
                        width: size.width * width * stripes[index].scale,
                        height: Self.unit(of: size) * height * 2 * stripes[index].scale
                    )
            }
        }
        .position(x: size.width * centre, y: size.height * Self.groundLine)
    }

    private func lollipops(in size: CGSize) -> some View {
        let isAwake = CandyScene.isAwake(.lollipops, in: layers)
        let unit = Self.unit(of: size)
        let dip = isAwake && CandyScene.dips(at: cue) ? unit * Self.dipDepth : 0
        let lean = isAwake ? CandyScene.lean(at: cue) * Self.leanDegrees : 0
        return ForEach(Self.lollipops.indices, id: \.self) { index in
            let lollipop = Self.lollipops[index]
            LollipopView(
                candy: (isAwake ? Palette.lollipops[lollipop.colour] : Palette.asleepMid).color,
                swirl: (isAwake ? Palette.cream : Palette.asleepPale).color,
                stick: (isAwake ? Palette.stick : Palette.asleepLight).color,
                headDiameter: unit * lollipop.head
            )
            .frame(width: unit * lollipop.head, height: unit * lollipop.height)
            .rotationEffect(.degrees(lean), anchor: .bottom)
            // The stick's foot is in the icing, which is drawn over it.
            .position(x: size.width * lollipop.x, y: size.height * Self.groundLine - unit * (lollipop.height / 2 - Self.dipDepth) + dip)
        }
    }

    private func ground(in size: CGSize) -> some View {
        let color = CandyScene.isAwake(.hills, in: layers) ? Palette.icing : Palette.asleepLight
        return IcingShape(waveSize: Self.unit(of: size) * Self.icingWave)
            .fill(color.color)
            .frame(width: size.width, height: size.height * (1 - Self.groundLine))
            .position(x: size.width / 2, y: size.height * (1 + Self.groundLine) / 2)
    }

    private func gumdrops(in size: CGSize) -> some View {
        let isAwake = CandyScene.isAwake(.gumdrops, in: layers)
        let unit = Self.unit(of: size)
        let width = unit * 0.11
        let height = unit * 0.10
        return ForEach(Self.gumdropSpots.indices, id: \.self) { index in
            let spot = Self.gumdropSpots[index]
            let hop = isAwake && CandyScene.hops(gumdrop: index, at: cue) ? unit * Self.hopHeight : 0
            GumdropShape()
                .fill((isAwake ? Palette.gumdrops[index % Palette.gumdrops.count] : Palette.asleepMid).color)
                .overlay {
                    SugarShape()
                        .fill(Color.white.opacity(0.75))
                }
                .frame(width: width, height: height)
                .position(x: size.width * spot.x, y: size.height * spot.y - height / 2 - hop)
        }
    }

    private func sprinkles(in size: CGSize) -> some View {
        let isAwake = CandyScene.isAwake(.sprinkles, in: layers)
        let unit = Self.unit(of: size)
        return ForEach(Self.sprinkleSpots.indices, id: \.self) { index in
            let spot = Self.sprinkleSpots[index]
            let pops = isAwake && CandyScene.pops(sprinkle: index, at: cue)
            Capsule()
                .fill(Palette.sprinkles[index % Palette.sprinkles.count].color)
                .frame(width: unit * 0.045, height: unit * 0.016)
                .rotationEffect(.degrees(Double(index) * 47))
                .scaleEffect(pops ? Self.popScale : 1)
                .opacity(isAwake ? 1 : 0)
                .position(x: size.width * spot.x, y: size.height * spot.y)
        }
    }

    /// What the candy is measured in: the shorter side, so a lollipop keeps its shape and its
    /// place beside the dancer on a tall map, a wide stage and the TV.
    private static func unit(of size: CGSize) -> CGFloat {
        min(size.width, size.height)
    }

    /// Each change of the cue moves the parts over half a beat, the time until the next change.
    private var motion: Animation? {
        guard case let .beat(beat) = cue else { return nil }
        return .easeInOut(duration: beat.beatDuration.seconds / 2)
    }
}

/// Where a cloud of candy floss floats, as shares of the backdrop, and its width in units.
private struct Cloud {
    let spot: CGPoint
    let width: Double
}

/// Where a lollipop stands, as a share of the width, and its size in units.
private struct Lollipop {
    let x: Double
    /// From the foot of its stick to the top of its head.
    let height: Double
    /// The head's diameter.
    let head: Double
    /// Which of the lollipop colours it has.
    let colour: Int
}

// MARK: - Colours

/// Candy's colours, and the greys it shows while it isn't open yet. The sky and the icing are light
/// where the dancers stand, so the brown gingerbread man, the penguin's dark coat and pink clothes
/// all stand out; the sky stays minty down to the hills, so the map's white path (F21) shows on it.
private enum Palette {
    static let skyTop = RGB(0.56, 0.87, 0.87)
    static let skyBottom = RGB(0.74, 0.93, 0.87)
    static let skyAsleepTop = RGB(0.62, 0.65, 0.68)
    static let skyAsleepBottom = RGB(0.85, 0.86, 0.87)
    static let candyFloss = RGB(1.0, 0.86, 0.93)
    static let cream = RGB(1.0, 0.97, 0.94)
    static let vanilla = RGB(1.0, 0.90, 0.66)
    static let pink = RGB(0.98, 0.62, 0.76)
    static let mint = RGB(0.52, 0.86, 0.74)
    static let icing = RGB(1.0, 0.88, 0.92)
    static let stick = RGB(1.0, 0.99, 0.97)
    static let lollipops = [RGB(0.95, 0.27, 0.45), RGB(1.0, 0.62, 0.16), RGB(0.10, 0.66, 0.70), RGB(0.62, 0.42, 0.90)]
    static let gumdrops = [RGB(1.0, 0.78, 0.18), RGB(0.40, 0.76, 0.38), RGB(0.95, 0.35, 0.40), RGB(0.45, 0.55, 0.95)]
    static let sprinkles = [
        RGB(0.95, 0.30, 0.50), RGB(1.0, 0.70, 0.10), RGB(0.12, 0.66, 0.72), RGB(0.60, 0.40, 0.90), RGB(1.0, 0.48, 0.25),
    ]
    static let asleepPale = RGB(0.88, 0.89, 0.90)
    static let asleepLight = RGB(0.78, 0.79, 0.81)
    static let asleepMid = RGB(0.66, 0.68, 0.71)
}

// MARK: - Candy

/// A lollipop on its stick: a round head with a swirl, at the top of its frame.
private struct LollipopView: View {
    let candy: Color
    let swirl: Color
    let stick: Color
    let headDiameter: CGFloat

    var body: some View {
        ZStack(alignment: .top) {
            Capsule()
                .fill(stick)
                .frame(width: headDiameter * 0.11)
                .padding(.top, headDiameter / 2)
            Circle()
                .fill(candy)
                .overlay { SwirlShape().fill(swirl) }
                .overlay { Circle().strokeBorder(candy, lineWidth: headDiameter * 0.06) }
                .frame(width: headDiameter, height: headDiameter)
        }
    }
}

/// The swirl of a lollipop: arms that widen from the middle to the rim and turn as they go.
private struct SwirlShape: Shape {
    private static let arms = 5
    /// How far an arm turns between the middle and the rim, in radians.
    private static let twist = 1.1

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let step = 2 * Double.pi / Double(Self.arms)
        func point(_ angle: Double, _ distance: Double) -> CGPoint {
            CGPoint(x: centre.x + cos(angle) * distance, y: centre.y + sin(angle) * distance)
        }
        var path = Path()
        for arm in 0..<Self.arms {
            let start = Double(arm) * step
            let end = start + step / 2
            path.move(to: centre)
            path.addQuadCurve(to: point(start, radius), control: point(start - Self.twist, radius * 0.6))
            path.addArc(center: centre, radius: radius, startAngle: .radians(start), endAngle: .radians(end), clockwise: false)
            path.addQuadCurve(to: centre, control: point(end - Self.twist, radius * 0.6))
            path.closeSubpath()
        }
        return path
    }
}

/// A cloud of candy floss: round puffs along a flat bottom.
private struct CandyFlossShape: Shape {
    /// Its height, as a share of its width.
    static let heightShare = 0.5
    /// The puffs: the middle and the radius of each, as shares of the width.
    private static let puffs: [(x: Double, y: Double, radius: Double)] = [
        (0.18, 0.34, 0.16), (0.40, 0.22, 0.22), (0.65, 0.26, 0.19), (0.84, 0.36, 0.14),
    ]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        for puff in Self.puffs {
            let radius = width * puff.radius
            path.addEllipse(in: CGRect(
                x: rect.minX + width * puff.x - radius, y: rect.minY + width * puff.y - radius,
                width: radius * 2, height: radius * 2
            ))
        }
        let foot = width * 0.26
        path.addRoundedRect(
            in: CGRect(x: rect.minX + width * 0.02, y: rect.maxY - foot, width: width * 0.96, height: foot),
            cornerSize: CGSize(width: foot / 2, height: foot / 2)
        )
        return path
    }
}

/// The icing on the ground: soft waves along its top edge, as many as fit the width.
private struct IcingShape: Shape {
    /// How wide one wave is, about.
    let waveSize: CGFloat
    /// How high a wave stands, as a share of its width.
    private static let waveHeight = 0.2

    func path(in rect: CGRect) -> Path {
        let waves = max(1, Int((rect.width / max(waveSize, 1)).rounded()))
        let width = rect.width / CGFloat(waves)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        for index in 0..<waves {
            let start = rect.minX + CGFloat(index) * width
            // A quad curve reaches half way to its control point.
            path.addQuadCurve(
                to: CGPoint(x: start + width, y: rect.minY),
                control: CGPoint(x: start + width / 2, y: rect.minY - width * Self.waveHeight * 2)
            )
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// A gumdrop: a flat bottom with round corners, narrowing to a round top.
private struct GumdropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let corner = rect.height * 0.18
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + corner, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - corner, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY - corner), control: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control1: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.midY),
            control2: CGPoint(x: rect.maxX - rect.width * 0.18, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - corner),
            control1: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.minY),
            control2: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.midY)
        )
        path.addQuadCurve(to: CGPoint(x: rect.minX + corner, y: rect.maxY), control: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// The sugar on a gumdrop: a few grains.
private struct SugarShape: Shape {
    private static let grains: [CGPoint] = [
        CGPoint(x: 0.36, y: 0.30), CGPoint(x: 0.60, y: 0.22), CGPoint(x: 0.52, y: 0.50),
        CGPoint(x: 0.24, y: 0.62), CGPoint(x: 0.76, y: 0.56), CGPoint(x: 0.42, y: 0.78), CGPoint(x: 0.68, y: 0.80),
    ]
    private static let grainShare = 0.09

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let grain = rect.width * Self.grainShare
        for spot in Self.grains {
            path.addEllipse(in: CGRect(
                x: rect.minX + rect.width * spot.x - grain / 2, y: rect.minY + rect.height * spot.y - grain / 2,
                width: grain, height: grain
            ))
        }
        return path
    }
}
