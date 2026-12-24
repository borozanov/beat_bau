import SwiftUI

/// Clouds (D16, F16), the unicorn's world: a strong blue sky with the sun behind a small cloud, a
/// rainbow from one cloud to the other over the dancer's head, raindrops in the air, and clouds to
/// dance on. Not open yet it is grey and still; each layer of the music has one part in colour
/// (`CloudsScene`), and while the music plays the parts move on the beat. The dancer stands in the
/// middle, on the front clouds, so the middle stays clear.
struct CloudsBackdrop: View {
    let layers: WorldLayers
    let cue: SceneCue

    /// Where the clouds the dancer stands on begin, as a share of the height.
    private static let groundLine = 0.8
    /// How far the clouds sink on the beat, as a share of `unit`.
    private static let sinkDepth = 0.015
    /// How much wider a colour of the rainbow gets as it lights up.
    private static let litWidth = 1.5
    /// How far the sun turns with each beat, in degrees: half the way from one ray to the next.
    private static let sunStep = 15.0
    /// How big a raindrop gets as it glints.
    private static let glintScale = 1.35

    /// The rainbow's outer edge, as a share of the width and of the height: whichever is shorter, so
    /// it fits a tall map and a wide stage.
    private static let rainbowReach = (width: 0.46, height: 0.76)
    /// How wide one of its colours is, as a share of `unit`.
    private static let bandWidth = 0.034

    private static let sunSpot = CGPoint(x: 0.86, y: 0.17)
    /// In front of the sun is the second one.
    private static let skyClouds: [Cloud] = [
        Cloud(spot: CGPoint(x: 0.15, y: 0.17), width: 0.27),
        Cloud(spot: CGPoint(x: 0.93, y: 0.25), width: 0.24),
    ]
    /// How wide the clouds at the rainbow's ends are, as a share of `unit`, and where they float.
    private static let endCloud = (width: 0.44, y: 0.735)
    /// Clear of the middle, where the dancers' heads are.
    private static let raindropSpots: [CGPoint] = [
        CGPoint(x: 0.07, y: 0.36), CGPoint(x: 0.16, y: 0.44), CGPoint(x: 0.24, y: 0.34), CGPoint(x: 0.30, y: 0.10),
        CGPoint(x: 0.42, y: 0.05), CGPoint(x: 0.60, y: 0.06), CGPoint(x: 0.71, y: 0.12), CGPoint(x: 0.80, y: 0.38),
        CGPoint(x: 0.93, y: 0.46), CGPoint(x: 0.88, y: 0.36),
    ]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                sky
                sun(in: size)
                rainbow(in: size)
                skyClouds(in: size)
                raindrops(in: size)
                endClouds(in: size)
                ground(in: size)
            }
            .frame(width: size.width, height: size.height)
            // The clouds and the sun's rays go past the edges.
            .clipped()
        }
        .animation(motion, value: cue)
    }

    // MARK: - Parts

    private var sky: some View {
        let awake = CloudsScene.awakeness(of: layers)
        return LinearGradient(
            colors: zip(Palette.skyAsleep, Palette.sky).map { asleep, blue in asleep.mixed(with: blue, by: awake).color },
            startPoint: .top,
            endPoint: UnitPoint(x: 0.5, y: Self.groundLine)
        )
    }

    private func sun(in size: CGSize) -> some View {
        let isAwake = CloudsScene.isAwake(.sun, in: layers)
        let diameter = Self.unit(of: size) * 0.19
        return ZStack {
            SunRaysShape()
                .fill((isAwake ? Palette.sunRim : Palette.asleepLight).color)
                .frame(width: diameter * 1.8, height: diameter * 1.8)
                .rotationEffect(.degrees(isAwake ? Double(CloudsScene.turns(at: cue)) * Self.sunStep : 0))
            Circle()
                .fill((isAwake ? Palette.sunRim : Palette.asleepLight).color)
                .frame(width: diameter, height: diameter)
            Circle()
                .fill((isAwake ? Palette.sun : Palette.asleepPale).color)
                .frame(width: diameter * 0.8, height: diameter * 0.8)
        }
        .position(x: size.width * Self.sunSpot.x, y: size.height * Self.sunSpot.y)
    }

    private func rainbow(in size: CGSize) -> some View {
        let isAwake = CloudsScene.isAwake(.rainbow, in: layers)
        let band = Self.unit(of: size) * Self.bandWidth
        let reach = Self.reach(in: size)
        return ZStack {
            ForEach(Palette.rainbow.indices, id: \.self) { index in
                let lights = isAwake && CloudsScene.lights(band: index, at: cue)
                let asleep = index.isMultiple(of: 2) ? Palette.asleepMid : Palette.asleepLight
                let color = isAwake ? Palette.rainbow[index] : asleep
                ArchShape()
                    .stroke(
                        (lights ? color.mixed(with: Palette.white, by: 0.45) : color).color,
                        // A little wider than its step, so no sky shows between two colours.
                        lineWidth: band * (lights ? Self.litWidth : 1.04)
                    )
                    .frame(width: 2 * (reach - Double(index) * band), height: reach - Double(index) * band)
                    .frame(height: reach, alignment: .bottom)
                    // The colour that lights up shows whole, over its neighbours.
                    .zIndex(lights ? 1 : 0)
            }
        }
        .position(x: size.width / 2, y: size.height * Self.groundLine - reach / 2)
    }

    private func skyClouds(in size: CGSize) -> some View {
        let color = CloudsScene.isAwake(.clouds, in: layers) ? Palette.white : Palette.asleepPale
        return ForEach(Self.skyClouds.indices, id: \.self) { index in
            let cloud = Self.skyClouds[index]
            self.cloud(color, at: cloud.spot, width: cloud.width, in: size)
        }
    }

    /// The clouds the rainbow comes down behind.
    private func endClouds(in size: CGSize) -> some View {
        let color = CloudsScene.isAwake(.clouds, in: layers) ? Palette.cloud : Palette.asleepLight
        let reach = Self.reach(in: size) - Self.unit(of: size) * Self.bandWidth * 2.5
        return ForEach([-1.0, 1.0], id: \.self) { side in
            let x = 0.5 + side * reach / max(size.width, 1)
            self.cloud(color, at: CGPoint(x: x, y: Self.endCloud.y), width: Self.endCloud.width, in: size)
        }
    }

    private func cloud(_ color: RGB, at spot: CGPoint, width: Double, in size: CGSize) -> some View {
        let unit = Self.unit(of: size)
        return CloudShape()
            .fill(color.color)
            .frame(width: unit * width, height: unit * width * CloudShape.heightShare)
            .position(x: size.width * spot.x, y: size.height * spot.y + sink(in: size))
    }

    /// Two rows of clouds. The back one sinks on the beat; the front one, under the dancer's feet,
    /// stands still, so nobody seems to float.
    private func ground(in size: CGSize) -> some View {
        let isAwake = CloudsScene.isAwake(.clouds, in: layers)
        let unit = Self.unit(of: size)
        return ZStack(alignment: .bottom) {
            CloudBankShape(puffSize: unit * 0.15, shift: 0)
                .fill((isAwake ? Palette.bankBack : Palette.asleepMid).color)
                .frame(width: size.width, height: size.height * (1 - Self.groundLine) + unit * 0.02)
                .offset(y: sink(in: size))
            CloudBankShape(puffSize: unit * 0.19, shift: 0.5)
                .fill((isAwake ? Palette.bankFront : Palette.asleepLight).color)
                .frame(width: size.width, height: size.height * (1 - Self.groundLine) - unit * 0.03)
        }
        .frame(height: size.height, alignment: .bottom)
    }

    private func raindrops(in size: CGSize) -> some View {
        let isAwake = CloudsScene.isAwake(.raindrops, in: layers)
        let unit = Self.unit(of: size)
        return ForEach(Self.raindropSpots.indices, id: \.self) { index in
            let spot = Self.raindropSpots[index]
            let glints = isAwake && CloudsScene.glints(raindrop: index, at: cue)
            RaindropShape()
                .fill((glints ? Palette.white : Palette.raindrop).color)
                .frame(width: unit * 0.034, height: unit * 0.058)
                .scaleEffect(glints ? Self.glintScale : 1)
                .opacity(isAwake ? 1 : 0)
                .position(x: size.width * spot.x, y: size.height * spot.y)
        }
    }

    // MARK: - Measures

    private func sink(in size: CGSize) -> CGFloat {
        let sinks = CloudsScene.isAwake(.clouds, in: layers) && CloudsScene.sinks(at: cue)
        return sinks ? Self.unit(of: size) * Self.sinkDepth : 0
    }

    /// How far the rainbow's outer colour is from the middle, in points.
    private static func reach(in size: CGSize) -> CGFloat {
        min(size.width * rainbowReach.width, size.height * rainbowReach.height)
    }

    /// What the parts are measured in: the shorter side, so a cloud keeps its shape on a tall map, a
    /// wide stage and the TV.
    private static func unit(of size: CGSize) -> CGFloat {
        min(size.width, size.height)
    }

    /// Each change of the cue moves the parts over half a beat, the time until the next change.
    private var motion: Animation? {
        guard case let .beat(beat) = cue else { return nil }
        return .easeInOut(duration: beat.beatDuration.seconds / 2)
    }
}

/// Where a cloud floats, as shares of the backdrop, and its width in units.
private struct Cloud {
    let spot: CGPoint
    let width: Double
}

// MARK: - Colours

/// Clouds' colours, and the greys it shows while it isn't open yet. The blue is stronger than the
/// studio's pale sky, and the clouds are a soft lavender, so the white unicorn stands out from both.
private enum Palette {
    static let sky = [RGB(0.27, 0.55, 0.93), RGB(0.52, 0.78, 0.99), RGB(0.82, 0.92, 1.0)]
    static let skyAsleep = [RGB(0.60, 0.62, 0.66), RGB(0.74, 0.75, 0.78), RGB(0.85, 0.86, 0.87)]
    static let white = RGB(1.0, 1.0, 1.0)
    static let cloud = RGB(0.88, 0.89, 1.0)
    static let bankBack = RGB(0.80, 0.80, 0.97)
    static let bankFront = RGB(0.89, 0.88, 1.0)
    static let sun = RGB(1.0, 0.93, 0.55)
    static let sunRim = RGB(1.0, 0.86, 0.35)
    static let raindrop = RGB(0.80, 0.93, 1.0)
    /// From the outside in, the unicorn's own mane.
    static let rainbow = [
        RGB(0.98, 0.45, 0.58), RGB(1.0, 0.70, 0.36), RGB(1.0, 0.87, 0.42),
        RGB(0.50, 0.83, 0.62), RGB(0.46, 0.72, 0.97), RGB(0.72, 0.56, 0.95),
    ]
    static let asleepPale = RGB(0.88, 0.89, 0.90)
    static let asleepLight = RGB(0.78, 0.79, 0.81)
    static let asleepMid = RGB(0.66, 0.68, 0.71)
}

// MARK: - Shapes

/// Half a circle standing on its frame's bottom edge: one colour of the rainbow.
private struct ArchShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.maxY), radius: rect.width / 2,
            startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false
        )
        return path
    }
}

/// The sun's rays: long and short ones in turn, with round ends, around an empty middle.
private struct SunRaysShape: Shape {
    private static let rays = 12
    /// Where a ray starts and ends, as shares of the frame's half: past the sun's own edge.
    private static let start = 0.66
    private static let ends = (long: 0.98, short: 0.88)
    private static let width = 0.11

    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        for index in 0..<Self.rays {
            let end = index.isMultiple(of: 2) ? Self.ends.long : Self.ends.short
            let ray = Path(
                roundedRect: CGRect(
                    x: radius * Self.start, y: -radius * Self.width / 2,
                    width: radius * (end - Self.start), height: radius * Self.width
                ),
                cornerRadius: radius * Self.width / 2
            )
            let turn = CGAffineTransform(translationX: rect.midX, y: rect.midY)
                .rotated(by: 2 * .pi * Double(index) / Double(Self.rays))
            path.addPath(ray, transform: turn)
        }
        return path
    }
}

/// A cloud: round puffs over a flat, rounded foot.
private struct CloudShape: Shape {
    /// Its height, as a share of its width.
    static let heightShare = 0.54
    /// The puffs: the middle and the radius of each, as shares of the width.
    private static let puffs: [(x: Double, y: Double, radius: Double)] = [
        (0.21, 0.36, 0.16), (0.43, 0.23, 0.23), (0.69, 0.31, 0.19), (0.84, 0.40, 0.12),
    ]
    private static let foot = 0.20

    func path(in rect: CGRect) -> Path {
        let width = rect.width
        var path = Path()
        for puff in Self.puffs {
            path.addEllipse(in: CGRect(
                x: rect.minX + width * (puff.x - puff.radius), y: rect.minY + width * (puff.y - puff.radius),
                width: width * puff.radius * 2, height: width * puff.radius * 2
            ))
        }
        path.addRoundedRect(
            in: CGRect(x: rect.minX + width * 0.02, y: rect.maxY - width * Self.foot, width: width * 0.96, height: width * Self.foot),
            cornerSize: CGSize(width: width * Self.foot / 2, height: width * Self.foot / 2)
        )
        return path
    }
}

/// A row of clouds to dance on: round puffs along the top edge, as many as fit the width, standing a
/// little above the frame.
private struct CloudBankShape: Shape {
    /// How wide one puff is, about.
    let puffSize: CGFloat
    /// How far the puffs are moved sideways, as a share of one, so two rows don't line up.
    let shift: Double
    /// How much a puff overlaps its neighbours, and how high it stands, as shares of its width.
    private static let overlap = 0.08
    private static let rise = 0.30

    func path(in rect: CGRect) -> Path {
        let puffs = max(1, Int((rect.width / max(puffSize, 1)).rounded()))
        let width = rect.width / CGFloat(puffs)
        var path = Path(rect)
        for index in -1...puffs {
            path.addEllipse(in: CGRect(
                x: rect.minX + (CGFloat(index) + shift - Self.overlap) * width, y: rect.minY - width * Self.rise,
                width: width * (1 + 2 * Self.overlap), height: width * 0.9
            ))
        }
        return path
    }
}

/// A raindrop: a round foot, narrowing to a point at the top.
private struct RaindropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let tip = CGPoint(x: rect.midX, y: rect.minY)
        let foot = CGPoint(x: rect.midX, y: rect.maxY)
        var path = Path()
        path.move(to: tip)
        path.addCurve(
            to: foot,
            control1: CGPoint(x: rect.midX + rect.width * 0.15, y: rect.minY + rect.height * 0.38),
            control2: CGPoint(x: rect.maxX + rect.width * 0.16, y: rect.maxY)
        )
        path.addCurve(
            to: tip,
            control1: CGPoint(x: rect.minX - rect.width * 0.16, y: rect.maxY),
            control2: CGPoint(x: rect.midX - rect.width * 0.15, y: rect.minY + rect.height * 0.38)
        )
        path.closeSubpath()
        return path
    }
}
