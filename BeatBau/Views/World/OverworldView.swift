import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// The overworld, the app's first screen (F23, D17): a sea with islands along a dotted path, the
/// studio (home) first, then each world in order, then one foggy island. The child's dancer stands
/// on the world they are in now, which breathes (not with Reduce Motion). A tap on the studio's
/// island opens the studio; on an open world's island, that world's map (F21). Both open as
/// full-screen covers and close back here. A world not open yet is grey and still, and a tap on it
/// or on the fog does nothing (no padlock, no price). Back from a cover after a new champion's win,
/// the dotted path grows to the world it opened, which wakes from grey, and the dancer moves onto
/// it; with Reduce Motion it is simply there.
struct OverworldView<Studio: View>: View {
    let store: OverworldStore
    let dancerStore: DancerStore
    /// Creates the map of a world (F21).
    let makeWorldMap: @MainActor (WorldScript) -> WorldMapStore
    /// A fresh battle for a step on a world's path; `nil` if it can't (logged by the composition
    /// root).
    let makeBattle: @MainActor (WorldBattle) -> BattleStore?
    /// A fresh visit to a world's Show (F24).
    let makeShow: @MainActor (ShowVisit) -> ShowStore
    /// Hears a TV come and go (F9). The overworld's TV registration stays under every other
    /// screen, so it is the one that tells the studio's store.
    let onTVAvailabilityChange: @MainActor (Bool) -> Void
    /// The studio, as it was before the overworld; it has its own way home.
    @ViewBuilder let studio: () -> Studio

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isStudioPresented = false
    @State private var worldMap: MapSession?

    /// The path grows after a short pause, so the cover that closed has gone first. Computed: a
    /// generic view can't keep a static constant.
    private static var growth: Animation {
        .easeInOut(duration: 1.2).delay(0.4)
    }

    var body: some View {
        OverworldMap(islands: store.islands, dancer: dancerStore.dancer) { island, size in
            IslandButton(island: island, size: size, isOpen: store.destination(of: island.id) != nil) {
                open(island.id)
            }
        }
        // The TV (F9) shows a still picture of the overworld while it is the top screen.
        .tvStage(.overworld, onAvailabilityChange: onTVAvailabilityChange) {
            TVOverworldView(store: store, dancerStore: dancerStore)
        }
        .onAppear(perform: showPath)
        .fullScreenCover(isPresented: $isStudioPresented, onDismiss: showPath) {
            studio()
        }
        .fullScreenCover(item: $worldMap, onDismiss: showPath) { session in
            WorldMapView(store: session.store, dancerStore: dancerStore, makeBattle: makeBattle, makeShow: makeShow)
                .tvStage(.worldMap) { TVWorldMapView(store: session.store) }
        }
    }

    /// The overworld shows (again): the path grows to a world a new win has opened, once.
    private func showPath() {
        guard store.arrival != nil, !reduceMotion else {
            store.show()
            return
        }
        withAnimation(Self.growth) {
            store.show()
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
/// portrait, across from the left in landscape; the child's dancer stands on the world they are in
/// now. The way to an island not open yet is faint. Draws no controls; `island` draws each one.
/// Shared by the phone and the TV, which keeps a margin clear and lets the islands grow bigger.
struct OverworldMap<IslandContent: View>: View {
    let islands: [Island]
    let dancer: DancerSelection
    /// Kept clear at every edge.
    var margin: CGFloat = 0
    var largestIsland: CGFloat = OverworldLayout.largestIsland
    @ViewBuilder let island: (Island, _ size: CGFloat) -> IslandContent

    var body: some View {
        GeometryReader { proxy in
            let layout = OverworldLayout(
                size: proxy.size,
                count: islands.count,
                margin: margin,
                largestIsland: largestIsland
            )
            ZStack {
                // Each way leads to the island after it, and is walked once that island is open.
                ForEach(Array(islands.dropFirst().enumerated()), id: \.element.id) { index, next in
                    SeaWayView(from: layout.points[index], to: layout.points[index + 1], isWalked: next.state != .closed)
                }
                ForEach(Array(islands.enumerated()), id: \.element.id) { index, item in
                    island(item, layout.islandSize)
                        .position(layout.points[index])
                }
                if let current = islands.firstIndex(where: \.isCurrent) {
                    AvatarView(avatar: dancer.avatar, skin: dancer.skin, cue: .idle)
                        .frame(width: layout.dancerSize.width, height: layout.dancerSize.height)
                        .position(layout.dancerPoint(onIslandAt: current))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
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
struct OverworldLayout {
    let points: [CGPoint]
    let islandSize: CGFloat

    /// The dancer on an island: a little smaller than the island, its feet on the window's top.
    var dancerSize: CGSize {
        CGSize(width: islandSize * Self.dancerWidth, height: islandSize * Self.dancerHeight)
    }

    func dancerPoint(onIslandAt index: Int) -> CGPoint {
        let island = points[index]
        return CGPoint(x: island.x, y: island.y - islandSize * Self.dancerFeet - dancerSize.height / 2)
    }

    static let wayStyle = StrokeStyle(lineWidth: 10, lineCap: .round, dash: [2, 22])

    /// The island's share of the screen's shorter side, kept between a size a child taps easily on
    /// the smallest iPhone and one that still leaves room for the sea on an iPad.
    private static let islandShare: CGFloat = 0.26
    private static let smallestIsland: CGFloat = 84
    /// On the phone; the TV lets them grow bigger.
    static let largestIsland: CGFloat = 150
    /// How far along the screen the path runs: the first island near one end, the last near the
    /// other.
    private static let start: CGFloat = 0.86
    private static let end: CGFloat = 0.14
    /// The path zigzags between two lines, so neighbouring islands never touch.
    private static let portraitSides: (even: CGFloat, odd: CGFloat) = (0.3, 0.7)
    private static let landscapeSides: (even: CGFloat, odd: CGFloat) = (0.68, 0.42)
    private static let dancerWidth: CGFloat = 0.7
    private static let dancerHeight: CGFloat = 0.9
    /// How far above the island's middle the dancer's feet are: on the window, below its top edge.
    private static let dancerFeet: CGFloat = 0.3

    init(size: CGSize, count: Int, margin: CGFloat = 0, largestIsland: CGFloat = Self.largestIsland) {
        let area = CGRect(origin: .zero, size: size).insetBy(dx: margin, dy: margin)
        let isWide = area.width > area.height
        let steps = CGFloat(max(count - 1, 1))
        points = (0..<count).map { index in
            let along = Self.start + (Self.end - Self.start) * CGFloat(index) / steps
            if isWide {
                let across = index.isMultiple(of: 2) ? Self.landscapeSides.even : Self.landscapeSides.odd
                return CGPoint(x: area.minX + (1 - along) * area.width, y: area.minY + across * area.height)
            }
            let across = index.isMultiple(of: 2) ? Self.portraitSides.even : Self.portraitSides.odd
            return CGPoint(x: area.minX + across * area.width, y: area.minY + along * area.height)
        }
        let share = min(area.width, area.height) * Self.islandShare
        islandSize = min(max(share, Self.smallestIsland), largestIsland)
    }
}

/// The way to an island: faint until the island is open, then bright, drawn along the way from
/// the island before, so it grows when it changes inside an animation.
private struct SeaWayView: View {
    let from: CGPoint
    let to: CGPoint
    let isWalked: Bool

    private static let faint = 0.3
    private static let bright = 0.9

    var body: some View {
        ZStack {
            SeaWay(from: from, to: to)
                .stroke(.white.opacity(Self.faint), style: OverworldLayout.wayStyle)
            SeaWay(from: from, to: to)
                .trim(from: 0, to: isWalked ? 1 : 0)
                .stroke(.white.opacity(Self.bright), style: OverworldLayout.wayStyle)
        }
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

/// An island to tap. The one the dancer stands on breathes, so a child sees where to go; nothing
/// else moves. VoiceOver reads what it is and where it stands; a closed one can't be tapped.
private struct IslandButton: View {
    let island: Island
    let size: CGFloat
    let isOpen: Bool
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isBreathing = false

    private static let breathScale: CGFloat = 1.06
    private static let breath = Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true)

    var body: some View {
        Button(action: action) {
            IslandFace(island: island, size: size)
                .scaleEffect(isBreathing ? Self.breathScale : 1)
        }
        .buttonStyle(IslandButtonStyle())
        .disabled(!isOpen)
        .onAppear(perform: breathe)
        .onChange(of: island.isCurrent) { _, _ in breathe() }
        .accessibilityLabel(IslandLabels.name(of: island))
        .accessibilityValue(IslandLabels.value(of: island))
        .accessibilityIdentifier(IslandLabels.identifier(of: island))
    }

    private func breathe() {
        guard island.isCurrent, !reduceMotion else {
            isBreathing = false
            return
        }
        withAnimation(Self.breath) {
            isBreathing = true
        }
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
/// stage, a world as awake as the child has made it with its champion's face, or fog with no face.
/// A beaten world shows its stars; a world not open yet, and the fog, are grey and pale, but solid,
/// so the path never shows through them.
struct IslandFace: View {
    let island: Island
    let size: CGFloat

    private static let sand = Color(red: 0.98, green: 0.88, blue: 0.62)
    private static let sandWidth: CGFloat = 1.35
    private static let sandHeight: CGFloat = 0.5
    private static let sandDrop: CGFloat = 0.36
    private static let ring: CGFloat = 4
    private static let badgeShare: CGFloat = 0.3
    private static let faceShare: CGFloat = 0.42
    private static let faceDrop: CGFloat = 0.45
    private static let starShare: CGFloat = 0.13
    private static let starsDrop: CGFloat = 0.8
    /// A closed island: grey, with its contrast lowered and lightened, instead of see-through.
    private static let closedContrast = 0.55
    private static let closedBrightness = 0.15

    var body: some View {
        let isClosed = island.state == .closed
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
            champion
                .offset(y: size * Self.faceDrop)
            stars
                .offset(y: size * Self.starsDrop)
        }
        .frame(width: size * Self.sandWidth, height: size)
        .grayscale(isClosed ? 1 : 0)
        .contrast(isClosed ? Self.closedContrast : 1)
        .brightness(isClosed ? Self.closedBrightness : 0)
    }

    /// A world's champion, waiting at the foot of its window.
    @ViewBuilder
    private var champion: some View {
        if case let .world(world) = island.kind {
            let faceSize = size * Self.faceShare
            AvatarPortrait(avatar: world.champion.avatar, skin: world.champion.wornSkin)
                .frame(width: faceSize, height: faceSize)
                .background(.white)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
        }
    }

    /// A beaten world's best stars, so a rematch has a reason (they were on the stage before F23).
    @ViewBuilder
    private var stars: some View {
        if case let .beaten(count) = island.state {
            StarsView(count: count, size: size * Self.starShare)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.white, in: Capsule())
        }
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

/// The studio's window: a little stage with red curtains and a wooden floor. Also the face of a
/// world's Show on its map (F24): the practice field, where the child makes up a dance as at home.
struct LittleStage: View {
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

    /// Where the island stands: not yet, or beaten with its stars; and whether the child is there.
    static func value(of island: Island) -> String {
        var parts: [String] = []
        switch island.state {
        case .open:
            break
        case let .beaten(stars):
            parts.append(String(localized: "overworld.island.beaten \(stars)"))
        case .closed:
            parts.append(String(localized: "map.step.closed"))
        }
        if island.isCurrent {
            parts.append(String(localized: "overworld.island.here"))
        }
        return parts.joined(separator: ", ")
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
    OverworldMap(islands: Overworld.alpha.islands(in: QuestProgress()), dancer: .starter) { island, size in
        IslandFace(island: island, size: size)
    }
}

#Preview("After Rex") {
    OverworldMap(
        islands: Overworld.alpha.islands(in: QuestProgress(beaten: [.dino: 2], stops: [.ice: [.copy: 3]])),
        dancer: DancerSelection(avatar: .dino, skin: .leaf)
    ) { island, size in
        IslandFace(island: island, size: size)
    }
}
