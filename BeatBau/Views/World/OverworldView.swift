import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// The overworld, the app's first screen (F23, D17): a sea with islands along a dotted path, the
/// studio (home) first, then each world in order, then one foggy island. A tap on the studio's
/// island opens the studio; on an open world's island, that world's map (F21). Both open as
/// full-screen covers and close back here. A tap on a closed island or the fog does nothing.
struct OverworldView<Studio: View>: View {
    let store: OverworldStore
    let dancerStore: DancerStore
    /// Creates the map of a world (F21).
    let makeWorldMap: @MainActor (WorldScript) -> WorldMapStore
    /// A fresh battle for a step on a world's path; `nil` if it can't (logged by the composition
    /// root).
    let makeBattle: @MainActor (WorldBattle) -> BattleStore?
    /// The studio, as it was before the overworld; it has its own way home.
    @ViewBuilder let studio: () -> Studio

    @State private var isStudioPresented = false
    @State private var worldMap: MapSession?

    var body: some View {
        OverworldMap(islands: store.islands) { island, size in
            IslandButton(island: island, size: size, isOpen: store.destination(of: island.id) != nil) {
                open(island.id)
            }
        }
        .fullScreenCover(isPresented: $isStudioPresented) {
            studio()
        }
        .fullScreenCover(item: $worldMap) { session in
            WorldMapView(store: session.store, dancerStore: dancerStore, makeBattle: makeBattle)
                .tvStage(.worldMap) { TVWorldMapView(store: session.store) }
        }
    }

    private func open(_ island: IslandID) {
        switch store.destination(of: island) {
        case .studio:
            isStudioPresented = true
        case let .world(world):
            worldMap = MapSession(store: makeWorldMap(world))
        case nil:
            return
        }
    }
}

/// The sea, the dotted path and the islands at their places, in path order: up from the bottom in
/// portrait, across from the left in landscape. Draws no controls; `island` draws each one.
struct OverworldMap<IslandContent: View>: View {
    let islands: [Island]
    @ViewBuilder let island: (Island, _ size: CGFloat) -> IslandContent

    var body: some View {
        GeometryReader { proxy in
            let layout = OverworldLayout(size: proxy.size, count: islands.count)
            ZStack {
                ForEach(Array(zip(layout.points, layout.points.dropFirst()).enumerated()), id: \.offset) { _, way in
                    SeaWay(from: way.0, to: way.1)
                        .stroke(.white.opacity(0.85), style: OverworldLayout.wayStyle)
                }
                ForEach(Array(islands.enumerated()), id: \.element.id) { index, item in
                    island(item, layout.islandSize)
                        .position(layout.points[index])
                }
            }
        }
        .background {
            OverworldSea()
                .ignoresSafeArea()
        }
    }
}

/// Where the islands go on a screen of a given size.
private struct OverworldLayout {
    let points: [CGPoint]
    let islandSize: CGFloat

    static let wayStyle = StrokeStyle(lineWidth: 10, lineCap: .round, dash: [2, 22])

    /// The island's share of the screen's shorter side, kept between a size a child taps easily on
    /// the smallest iPhone and one that still leaves room for the sea on an iPad.
    private static let islandShare: CGFloat = 0.26
    private static let smallestIsland: CGFloat = 84
    private static let largestIsland: CGFloat = 150
    /// How far along the screen the path runs: the first island near one end, the last near the
    /// other.
    private static let start: CGFloat = 0.86
    private static let end: CGFloat = 0.14
    /// The path zigzags between two lines, so neighbouring islands never touch.
    private static let portraitSides: (even: CGFloat, odd: CGFloat) = (0.3, 0.7)
    private static let landscapeSides: (even: CGFloat, odd: CGFloat) = (0.68, 0.42)

    init(size: CGSize, count: Int) {
        let isWide = size.width > size.height
        let steps = CGFloat(max(count - 1, 1))
        points = (0..<count).map { index in
            let along = Self.start + (Self.end - Self.start) * CGFloat(index) / steps
            if isWide {
                let across = index.isMultiple(of: 2) ? Self.landscapeSides.even : Self.landscapeSides.odd
                return CGPoint(x: (1 - along) * size.width, y: across * size.height)
            }
            let across = index.isMultiple(of: 2) ? Self.portraitSides.even : Self.portraitSides.odd
            return CGPoint(x: across * size.width, y: along * size.height)
        }
        islandSize = min(max(min(size.width, size.height) * Self.islandShare, Self.smallestIsland), Self.largestIsland)
    }
}

/// One stretch of the dotted way, from an island to the next.
private struct SeaWay: Shape {
    let from: CGPoint
    let to: CGPoint

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        let control = CGPoint(x: (from.x + to.x) / 2, y: max(from.y, to.y))
        path.addQuadCurve(to: to, control: control)
        return path
    }
}

/// The sea: calm blue water with a few still waves. Decoration only.
private struct OverworldSea: View {
    private static let top = Color(red: 0.45, green: 0.78, blue: 0.95)
    private static let bottom = Color(red: 0.22, green: 0.55, blue: 0.85)
    /// Where the waves are, as shares of the sea.
    private static let waves: [CGPoint] = [
        CGPoint(x: 0.12, y: 0.2), CGPoint(x: 0.85, y: 0.12), CGPoint(x: 0.55, y: 0.38),
        CGPoint(x: 0.1, y: 0.62), CGPoint(x: 0.9, y: 0.75), CGPoint(x: 0.45, y: 0.92),
    ]
    private static let waveWidth: CGFloat = 34

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: [Self.top, Self.bottom], startPoint: .top, endPoint: .bottom)
                ForEach(Array(Self.waves.enumerated()), id: \.offset) { _, wave in
                    Wave()
                        .stroke(.white.opacity(0.4), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: Self.waveWidth, height: Self.waveWidth / 4)
                        .position(x: wave.x * proxy.size.width, y: wave.y * proxy.size.height)
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// A little wave: two humps.
private struct Wave: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.width * 0.25, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.width * 0.75, y: rect.minY))
        return path
    }
}

/// An island to tap. VoiceOver reads what it is; a closed one can't be tapped.
private struct IslandButton: View {
    let island: Island
    let size: CGFloat
    let isOpen: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            IslandFace(island: island, size: size)
        }
        .buttonStyle(IslandButtonStyle())
        .disabled(!isOpen)
        .accessibilityLabel(IslandLabels.name(of: island))
        .accessibilityIdentifier(IslandLabels.identifier(of: island))
    }
}

/// A press only shrinks the island a little; the plain style would fade it, so the sea would show
/// through.
private struct IslandButtonStyle: ButtonStyle {
    private static let pressedScale: CGFloat = 0.94

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Self.pressedScale : 1)
    }
}

/// One island, drawn: a sandy island in the sea with a round window on top: the studio's little
/// stage, a world as awake as the child has made it, or fog.
struct IslandFace: View {
    let island: Island
    let size: CGFloat

    private static let sand = Color(red: 0.98, green: 0.88, blue: 0.62)
    private static let sandWidth: CGFloat = 1.35
    private static let sandHeight: CGFloat = 0.5
    private static let sandDrop: CGFloat = 0.36
    private static let ring: CGFloat = 4
    private static let badgeShare: CGFloat = 0.3

    var body: some View {
        ZStack {
            Ellipse()
                .fill(Self.sand)
                .frame(width: size * Self.sandWidth, height: size * Self.sandHeight)
                .offset(y: size * Self.sandDrop)
            window
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: Self.ring) }
                .overlay(alignment: .topTrailing) { badge }
        }
        .frame(width: size * Self.sandWidth, height: size)
    }

    @ViewBuilder
    private var window: some View {
        switch island.kind {
        case .studio:
            LittleStage()
        case let .world(world):
            BackdropView(world: world.world, layers: island.layers, cue: .still)
        case .fog:
            FogWindow()
        }
    }

    /// The studio is home: a little house on its window, as the champion's trophy marks a battle.
    @ViewBuilder
    private var badge: some View {
        if case .studio = island.kind {
            let badgeSize = size * Self.badgeShare
            Image(systemName: "house.fill")
                .font(.system(size: badgeSize * 0.5, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: badgeSize, height: badgeSize)
                .background(Theme.highlight, in: Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                .offset(x: 4, y: -4)
        }
    }
}

/// The studio's window: a little stage with red curtains and a wooden floor.
private struct LittleStage: View {
    private static let curtain = Color(red: 0.85, green: 0.25, blue: 0.35)
    private static let floor = Color(red: 0.85, green: 0.62, blue: 0.38)
    private static let curtainShare: CGFloat = 0.24
    private static let floorShare: CGFloat = 0.3
    private static let noteShare: CGFloat = 0.32

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                BackdropView(world: .studio, cue: .still)
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Self.floor
                        .frame(height: size.height * Self.floorShare)
                }
                HStack(spacing: 0) {
                    Self.curtain
                        .frame(width: size.width * Self.curtainShare)
                    Spacer(minLength: 0)
                    Self.curtain
                        .frame(width: size.width * Self.curtainShare)
                }
                Image(systemName: "music.note")
                    .font(.system(size: size.height * Self.noteShare, weight: .heavy))
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}

/// The fog's window: pale grey with clouds, no face.
private struct FogWindow: View {
    private static let mist = Color(red: 0.86, green: 0.88, blue: 0.92)
    private static let cloudShare: CGFloat = 0.45

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Self.mist
                Image(systemName: "cloud.fog.fill")
                    .font(.system(size: proxy.size.height * Self.cloudShare))
                    .foregroundStyle(.white)
            }
        }
    }
}

/// What VoiceOver and the UI tests call an island.
private enum IslandLabels {
    static func name(of island: Island) -> Text {
        switch island.kind {
        case .studio: Text("overworld.studio")
        case let .world(world): Text(ChampionLabels(rival: world.champion.rival).world)
        case .fog: Text("overworld.fog")
        }
    }

    static func identifier(of island: Island) -> String {
        switch island.kind {
        case .studio: "island-studio"
        case let .world(world): "island-\(world.world.rawValue)"
        case .fog: "island-fog"
        }
    }
}

#Preview("At first launch") {
    OverworldMap(islands: Overworld.alpha.islands(in: QuestProgress())) { island, size in
        IslandFace(island: island, size: size)
    }
}
