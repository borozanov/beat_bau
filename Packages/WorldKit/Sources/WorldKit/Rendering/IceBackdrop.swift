import SwiftUI

/// The ice world (D16, F21): a polar evening sky over icy mountains, a dark sea with two icebergs,
/// the northern lights high up, stars, and snow in the air. Asleep it is grey and still, and the
/// northern lights are dark; each layer of the music brings back one part (`IceScene`), and while
/// the music plays the parts move on the beat. The dancer stands in the middle, on the ice, so the
/// middle stays clear and light. With Reduce Motion nothing moves; the colours still show how
/// awake the world is.
struct IceBackdrop: View {
    let layers: WorldLayers
    let cue: SceneCue

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Where the ice the dancer stands on begins, as a share of the height.
    private static let groundLine = 0.8
    /// Where the sea begins, behind the ice.
    private static let seaLine = 0.66
    /// How high an iceberg rises on the off-beat, as a share of the height.
    private static let bobHeight = 0.02
    /// How far the snow drifts each way on the beat, as a share of the width.
    private static let driftWidth = 0.015
    private static let starSpots: [CGPoint] = [
        CGPoint(x: 0.08, y: 0.10), CGPoint(x: 0.22, y: 0.32), CGPoint(x: 0.36, y: 0.08),
        CGPoint(x: 0.50, y: 0.20), CGPoint(x: 0.62, y: 0.06), CGPoint(x: 0.74, y: 0.30),
        CGPoint(x: 0.88, y: 0.12), CGPoint(x: 0.95, y: 0.40), CGPoint(x: 0.04, y: 0.42),
    ]
    private static let snowSpots: [CGPoint] = [
        CGPoint(x: 0.12, y: 0.22), CGPoint(x: 0.28, y: 0.50), CGPoint(x: 0.18, y: 0.70),
        CGPoint(x: 0.42, y: 0.14), CGPoint(x: 0.70, y: 0.44), CGPoint(x: 0.84, y: 0.24),
        CGPoint(x: 0.92, y: 0.62), CGPoint(x: 0.58, y: 0.36),
    ]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                sky
                aurora(in: size)
                stars(in: size)
                mountains(in: size)
                sea(in: size)
                icebergs(in: size)
                ground(in: size)
                snow(in: size)
            }
            .frame(width: size.width, height: size.height)
        }
        .animation(motion, value: cue)
    }

    // MARK: - Parts

    private var sky: some View {
        let awake = IceScene.awakeness(of: layers)
        return LinearGradient(
            colors: [
                Palette.skyAsleepTop.mixed(with: Palette.skyTop, by: awake).color,
                Palette.skyAsleepBottom.mixed(with: Palette.skyBottom, by: awake).color,
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func aurora(in size: CGSize) -> some View {
        let isAwake = IceScene.isAwake(.aurora, in: layers)
        let flares = isAwake && IceScene.flares(at: cue)
        return ZStack {
            ribbon(Palette.auroraGreen, in: size, top: 0.04, height: 0.3, waves: 1.5)
            ribbon(Palette.auroraPink, in: size, top: 0.16, height: 0.22, waves: 2)
        }
        .opacity(isAwake ? (flares ? 1 : 0.6) : 0)
        .scaleEffect(y: flares ? 1.08 : 1, anchor: .top)
    }

    private func ribbon(_ color: RGB, in size: CGSize, top: Double, height: Double, waves: Double) -> some View {
        AuroraRibbon(waves: waves)
            .fill(LinearGradient(
                colors: [color.color.opacity(0), color.color.opacity(0.85), color.color.opacity(0.15)],
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: size.width, height: size.height * height)
            .position(x: size.width / 2, y: size.height * (top + height / 2))
    }

    private func stars(in size: CGSize) -> some View {
        let isAwake = IceScene.isAwake(.stars, in: layers)
        let diameter = size.height * 0.045
        return ForEach(Self.starSpots.indices, id: \.self) { index in
            let spot = Self.starSpots[index]
            let twinkles = isAwake && IceScene.twinkles(star: index, at: cue)
            StarShape()
                .fill(Palette.star.color)
                .frame(width: diameter, height: diameter)
                .scaleEffect(twinkles ? 1.4 : 0.8)
                .opacity(isAwake ? (twinkles ? 1 : 0.7) : 0)
                .position(x: size.width * spot.x, y: size.height * spot.y)
        }
    }

    private func mountains(in size: CGSize) -> some View {
        let isAwake = IceScene.isAwake(.ice, in: layers)
        let rock = isAwake ? Palette.mountain : Palette.asleepMid
        let far = isAwake ? Palette.mountain.mixed(with: Palette.mountainFar, by: 0.6) : Palette.asleepLight
        let cap = isAwake ? Palette.snow : Palette.asleepPale
        return ZStack {
            mountain(far, cap, in: size, centre: 0.62, width: 0.5, height: 0.34)
            mountain(rock, cap, in: size, centre: 0.2, width: 0.56, height: 0.42)
            mountain(rock, cap, in: size, centre: 0.9, width: 0.44, height: 0.3)
        }
    }

    private func mountain(_ rock: RGB, _ cap: RGB, in size: CGSize, centre: Double, width: Double, height: Double) -> some View {
        MountainShape()
            .fill(rock.color)
            .overlay(SnowCapShape().fill(cap.color))
            .frame(width: size.width * width, height: size.height * height)
            .position(x: size.width * centre, y: size.height * (Self.seaLine - height / 2))
    }

    private func sea(in size: CGSize) -> some View {
        let color = IceScene.isAwake(.ice, in: layers) ? Palette.sea : Palette.asleepDark
        return Rectangle()
            .fill(color.color)
            .frame(width: size.width, height: size.height * (Self.groundLine - Self.seaLine))
            .position(x: size.width / 2, y: size.height * (Self.seaLine + Self.groundLine) / 2)
    }

    private func icebergs(in size: CGSize) -> some View {
        let isAwake = IceScene.isAwake(.ice, in: layers)
        let rise = isAwake && IceScene.bobs(at: cue) ? size.height * Self.bobHeight : 0
        let color = (isAwake ? Palette.iceberg : Palette.asleepLight).color
        let width = size.width * 0.16
        let height = size.height * 0.1
        let waterline = size.height * (Self.seaLine + Self.groundLine) / 2
        return ZStack {
            IcebergShape()
                .fill(color)
                .frame(width: width, height: height)
                .position(x: size.width * 0.12, y: waterline - height / 2 - rise)
            IcebergShape()
                .fill(color)
                .frame(width: width * 0.7, height: height * 0.75)
                .scaleEffect(x: -1)
                .position(x: size.width * 0.86, y: waterline - height * 0.375 - rise)
        }
    }

    private func ground(in size: CGSize) -> some View {
        let color = IceScene.isAwake(.ice, in: layers) ? Palette.iceSheet : Palette.asleepLight
        return Rectangle()
            .fill(color.color)
            .frame(width: size.width, height: size.height * (1 - Self.groundLine))
            .position(x: size.width / 2, y: size.height * (1 + Self.groundLine) / 2)
    }

    private func snow(in size: CGSize) -> some View {
        let isAwake = IceScene.isAwake(.snow, in: layers)
        let shift = isAwake ? IceScene.drift(at: cue) * size.width * Self.driftWidth : 0
        let diameter = size.height * 0.04
        return ForEach(Self.snowSpots.indices, id: \.self) { index in
            let spot = Self.snowSpots[index]
            SnowflakeShape()
                .stroke(Palette.snow.color, style: StrokeStyle(lineWidth: max(1, diameter * 0.12), lineCap: .round))
                .frame(width: diameter, height: diameter)
                .opacity(isAwake ? 0.95 : 0)
                .position(x: size.width * spot.x + shift, y: size.height * spot.y)
        }
    }

    /// Each change of the cue moves the parts over half a beat, the time until the next change.
    private var motion: Animation? {
        guard !reduceMotion, case let .beat(beat) = cue else { return nil }
        return .easeInOut(duration: beat.beatDuration.seconds / 2)
    }
}

// MARK: - Colours

/// The ice world's colours, and the greys it shows asleep. The sky stays light near the ice, so the
/// dancers, the penguin's dark coat too, stand out against it.
private enum Palette {
    static let skyTop = RGB(0.22, 0.26, 0.55)
    static let skyBottom = RGB(0.74, 0.84, 0.97)
    static let skyAsleepTop = RGB(0.40, 0.42, 0.47)
    static let skyAsleepBottom = RGB(0.80, 0.81, 0.83)
    static let auroraGreen = RGB(0.35, 0.95, 0.70)
    static let auroraPink = RGB(0.88, 0.55, 0.95)
    static let star = RGB(1.0, 0.97, 0.78)
    static let mountain = RGB(0.62, 0.74, 0.90)
    static let mountainFar = RGB(0.78, 0.80, 0.95)
    static let snow = RGB(0.98, 0.99, 1.0)
    static let sea = RGB(0.20, 0.42, 0.62)
    static let iceberg = RGB(0.86, 0.95, 1.0)
    static let iceSheet = RGB(0.90, 0.95, 1.0)
    static let asleepPale = RGB(0.88, 0.89, 0.90)
    static let asleepLight = RGB(0.78, 0.79, 0.81)
    static let asleepMid = RGB(0.64, 0.66, 0.69)
    static let asleepDark = RGB(0.50, 0.52, 0.55)
}

// MARK: - Shapes

/// A curtain of northern light: a band whose top and bottom edges wave together across the sky.
private struct AuroraRibbon: Shape {
    /// How many waves cross the width.
    let waves: Double
    private static let steps = 24

    func path(in rect: CGRect) -> Path {
        let amplitude = rect.height * 0.18
        let band = rect.height * 0.55
        func edge(_ step: Int) -> CGPoint {
            let progress = Double(step) / Double(Self.steps)
            let wave = sin(progress * waves * 2 * .pi) * amplitude
            return CGPoint(x: rect.minX + rect.width * progress, y: rect.minY + amplitude + wave)
        }
        var path = Path()
        path.move(to: edge(0))
        for step in 1...Self.steps {
            path.addLine(to: edge(step))
        }
        for step in stride(from: Self.steps, through: 0, by: -1) {
            let top = edge(step)
            path.addLine(to: CGPoint(x: top.x, y: top.y + band))
        }
        path.closeSubpath()
        return path
    }
}

/// A star of four curved points, like a sparkle.
private struct StarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let points = [
            CGPoint(x: rect.midX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.midY),
            CGPoint(x: rect.midX, y: rect.maxY), CGPoint(x: rect.minX, y: rect.midY),
        ]
        path.move(to: points[0])
        for index in 1...points.count {
            path.addQuadCurve(to: points[index % points.count], control: centre)
        }
        path.closeSubpath()
        return path
    }
}

/// An icy mountain: a peak a little off centre, its foot along the bottom.
private struct MountainShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.45, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// The snow on top of a `MountainShape` in the same frame, with a jagged lower edge.
private struct SnowCapShape: Shape {
    private static let depth = 0.32

    func path(in rect: CGRect) -> Path {
        let peak = CGPoint(x: rect.minX + rect.width * 0.45, y: rect.minY)
        let left = CGPoint(x: peak.x - rect.width * 0.45 * Self.depth, y: rect.minY + rect.height * Self.depth)
        let right = CGPoint(x: peak.x + rect.width * 0.55 * Self.depth, y: rect.minY + rect.height * Self.depth)
        let dip = rect.height * Self.depth * 0.3
        var path = Path()
        path.move(to: peak)
        path.addLine(to: left)
        path.addLine(to: CGPoint(x: left.x + (right.x - left.x) * 0.25, y: left.y - dip))
        path.addLine(to: CGPoint(x: left.x + (right.x - left.x) * 0.5, y: left.y))
        path.addLine(to: CGPoint(x: left.x + (right.x - left.x) * 0.75, y: left.y - dip))
        path.addLine(to: right)
        path.closeSubpath()
        return path
    }
}

/// An iceberg above the water: a flat bottom and a lopsided, blocky top.
private struct IcebergShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.15, y: rect.minY + rect.height * 0.35))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.4, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.62, y: rect.minY + rect.height * 0.25))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.8, y: rect.minY + rect.height * 0.2))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// A snowflake: three strokes crossing in the middle, six arms.
private struct SnowflakeShape: Shape {
    private static let arms = 3

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius = min(rect.width, rect.height) / 2
        for index in 0..<Self.arms {
            let angle = Double(index) / Double(Self.arms) * .pi + .pi / 2
            let offset = CGPoint(x: cos(angle) * radius, y: sin(angle) * radius)
            path.move(to: CGPoint(x: rect.midX + offset.x, y: rect.midY + offset.y))
            path.addLine(to: CGPoint(x: rect.midX - offset.x, y: rect.midY - offset.y))
        }
        return path
    }
}
