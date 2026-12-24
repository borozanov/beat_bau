import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// The map of a world (F21): the world's backdrop, as awake as the child has made it, and its path
/// of stones: each stop, then the finale with the champion's face. A passed stone has a tick and
/// its stars; the next one gently pulses; one still to come is faint and can't be tapped (no
/// padlock, no price). A tap opens that step's battle over the map; after a stop the battle closes
/// back onto the map, where the next stone pulses and the world is a little more awake. After the
/// finale's win the map closes too, back onto the overworld, where the path grows to the next world
/// (F23). A round window at the
/// top right leads on to the next world, faint until this world's champion is beaten; one at the
/// bottom left leads back to the world before. At the bottom right, off the path, the world's Show
/// (F24): its practice field, open from the start, with a tick once a dance there was danced.
/// With Reduce Motion nothing pulses; the ring still shows the next stone.
struct WorldMapView: View {
    let store: WorldMapStore
    let dancerStore: DancerStore
    /// A fresh battle for a step; `nil` if it can't (logged by the composition root).
    let makeBattle: @MainActor (WorldBattle) -> BattleStore?
    /// A fresh visit to the world's Show (F24).
    let makeShow: @MainActor (ShowVisit) -> ShowStore

    @Environment(\.dismiss) private var dismiss
    @State private var battle: MapBattle?
    @State private var show: MapShow?
    /// The battle that just closed, to know whether its champion was won.
    @State private var closedBattle: MapBattle?

    private static let closeSize: CGFloat = 60
    private static let edge: CGFloat = 16
    private static let pathShade = 0.45
    private static let pathShadeRadius: CGFloat = 2
    /// Where the stones sit, as shares of the map, in path order: a winding way up from the
    /// bottom left to the top right, clear of the close button.
    private static let portraitSpots: [CGPoint] = [CGPoint(x: 0.28, y: 0.78), CGPoint(x: 0.7, y: 0.55), CGPoint(x: 0.4, y: 0.3)]
    /// The finale stays left of the Show's stone in the bottom right corner (F24).
    private static let landscapeSpots: [CGPoint] = [CGPoint(x: 0.2, y: 0.7), CGPoint(x: 0.5, y: 0.42), CGPoint(x: 0.72, y: 0.5)]

    var body: some View {
        GeometryReader { proxy in
            let spots = proxy.size.width > proxy.size.height ? Self.landscapeSpots : Self.portraitSpots
            let points = spots.map { CGPoint(x: $0.x * proxy.size.width, y: $0.y * proxy.size.height) }
            ZStack {
                PathLine(points: points)
                    .stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: 10, lineCap: .round, dash: [2, 22]))
                    // The white dots show on a pale ground too, like Candy's cream stripes (F25).
                    .shadow(color: Theme.ink.opacity(Self.pathShade), radius: Self.pathShadeRadius)
                ForEach(Array(store.steps.enumerated()), id: \.element.id) { index, step in
                    StepStone(
                        step: step,
                        labels: ChampionLabels(rival: store.world.champion.rival),
                        championAvatar: store.championAvatar,
                        championSkin: store.championSkin
                    ) {
                        open(step.id)
                    }
                    .position(points[min(index, points.count - 1)])
                }
            }
        }
        .background {
            BackdropView(world: store.world.world, layers: store.layers, cue: .still)
                .ignoresSafeArea()
        }
        .overlay(alignment: .topLeading) { closeButton.padding(Self.edge) }
        .overlay(alignment: .topTrailing) { nextWorldStone.padding(Self.edge) }
        .overlay(alignment: .bottomLeading) { previousWorldStone.padding(Self.edge) }
        .overlay(alignment: .bottomTrailing) { showStone.padding(Self.edge) }
        .fullScreenCover(item: $battle, onDismiss: closeIfChampionWon) { session in
            BattleView(store: session.store, dancerStore: dancerStore)
                .tvStage(.battle) { TVBattleView(store: session.store, dancerStore: dancerStore) }
        }
        .fullScreenCover(item: $show) { session in
            ShowView(store: session.store, dancerStore: dancerStore)
                .tvStage(.show) { TVShowView(store: session.store, dancerStore: dancerStore) }
        }
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 26, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .frame(width: Self.closeSize, height: Self.closeSize)
                .background(Theme.emptySlot, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("control.close")
        .accessibilityIdentifier("worldMapClose")
    }

    @ViewBuilder
    private var nextWorldStone: some View {
        if let next = store.nextWorld {
            WorldStone(
                world: next,
                layers: store.layers(of: next),
                direction: .onward,
                isOpen: store.isNextWorldOpen
            ) {
                withAnimation(.easeInOut) { store.goToNextWorld() }
            }
        }
    }

    /// The world's Show, beside the path (F24).
    @ViewBuilder
    private var showStone: some View {
        if let state = store.showState {
            ShowStone(state: state, action: openShow)
        }
    }

    @ViewBuilder
    private var previousWorldStone: some View {
        if let previous = store.previousWorld {
            WorldStone(world: previous, layers: store.layers(of: previous), direction: .back, isOpen: true) {
                withAnimation(.easeInOut) { store.goToPreviousWorld() }
            }
        }
    }

    private func open(_ step: WorldStep) {
        guard let worldBattle = store.battle(for: step), let battleStore = makeBattle(worldBattle) else { return }
        let session = MapBattle(store: battleStore)
        closedBattle = session
        battle = session
    }

    /// Opens the world's Show over the map (F24); back on the map its stone has its tick.
    private func openShow() {
        guard let visit = store.showVisit() else { return }
        show = MapShow(store: makeShow(visit))
    }

    /// After the finale's win the battle has made the champion's dancer the child's: back to where
    /// the map was opened, the overworld (where the path grows to the next world, F23) or the
    /// studio (for a map opened from the picker).
    private func closeIfChampionWon() {
        if closedBattle?.store.isChampionsMoment == true {
            dismiss()
        }
        closedBattle = nil
    }
}

/// A world's map, opened from its island on the overworld (F23) or from a locked dancer in the
/// picker (F21): the cover shows it while it is set, and a new one each time.
struct MapSession: Identifiable {
    let id = UUID()
    let store: WorldMapStore
}

/// A battle opened from the map.
private struct MapBattle: Identifiable {
    let id = UUID()
    let store: BattleStore
}

/// A world's Show opened from the map (F24).
private struct MapShow: Identifiable {
    let id = UUID()
    let store: ShowStore
}

/// The dotted way between the stones.
private struct PathLine: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        for (previous, point) in zip(points, points.dropFirst()) {
            let control = CGPoint(x: (previous.x + point.x) / 2, y: max(previous.y, point.y))
            path.addQuadCurve(to: point, control: control)
        }
        return path
    }
}

/// Draws a stone as `StepStone` draws it. The plain style would also dim a closed stone and fade a
/// pressed one, so the path would show through it; here a press only shrinks the stone a little.
private struct StoneButtonStyle: ButtonStyle {
    private static let pressedScale: CGFloat = 0.94

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Self.pressedScale : 1)
    }
}

/// One stone on the path: a white circle with what the step is (cards to copy, a hand tapping the
/// drum, or the champion's face for the finale), a tick and stars once passed. A closed stone is a
/// solid pale circle with a faint picture, so the path never shows through it.
private struct StepStone: View {
    let step: WorldMapStore.Step
    /// What VoiceOver calls the steps: with the champion's name.
    let labels: ChampionLabels
    let championAvatar: AvatarID
    let championSkin: SkinID
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPulsing = false

    private static let size: CGFloat = 96
    private static let finaleSize: CGFloat = 120
    private static let closedOpacity = 0.4
    private static let starSize: CGFloat = 16

    var body: some View {
        let size = step.kind == .finale ? Self.finaleSize : Self.size
        let isClosed = step.state == .closed
        Button(action: action) {
            VStack(spacing: 4) {
                face(size: size)
                    .opacity(isClosed ? Self.closedOpacity : 1)
                    .frame(width: size, height: size)
                    .background(isClosed ? Theme.emptySlot : .white, in: Circle())
                    .clipShape(Circle())
                    .overlay { Circle().strokeBorder(ringColor, lineWidth: step.isNext ? 6 : 3) }
                    .overlay(alignment: .topTrailing) { StoneTick(state: step.state) }
                    .scaleEffect(isPulsing ? 1.08 : 1)
                if case let .passed(stars) = step.state {
                    StarsView(count: stars, size: Self.starSize)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(.white, in: Capsule())
                }
            }
        }
        .buttonStyle(StoneButtonStyle())
        .disabled(isClosed)
        .onAppear(perform: startPulsing)
        .onChange(of: step.isNext) { _, _ in startPulsing() }
        .accessibilityLabel(label)
        .accessibilityValue(value)
        .accessibilityIdentifier("step-\(identifier)")
    }

    @ViewBuilder
    private func face(size: CGFloat) -> some View {
        switch step.kind {
        case .copy:
            Image(systemName: "rectangle.on.rectangle.angled")
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundStyle(Theme.accent)
        case .groove:
            Image(systemName: "hand.tap.fill")
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundStyle(Theme.drum)
        case .finale:
            AvatarPortrait(avatar: championAvatar, skin: championSkin)
                .overlay(alignment: .bottom) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: size * 0.16, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .padding(6)
                        .background(Theme.highlight, in: Circle())
                        .offset(y: -4)
                }
        }
    }

    private var ringColor: Color {
        step.isNext ? Theme.highlight : .white
    }

    /// The next stone breathes, so a child sees where to go; nothing else moves.
    private func startPulsing() {
        guard step.isNext, !reduceMotion else {
            isPulsing = false
            return
        }
        withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
            isPulsing = true
        }
    }

    private var identifier: String {
        switch step.kind {
        case .copy: "copy"
        case .groove: "groove"
        case .finale: "finale"
        }
    }

    private var label: Text {
        switch step.kind {
        case .copy: Text(labels.copy)
        case .groove: Text(labels.groove)
        case .finale: Text(labels.finale)
        }
    }

    private var value: Text {
        switch step.state {
        case let .passed(stars): Text("map.step.passed \(stars)")
        case .open: step.isNext ? Text("map.step.next") : Text(verbatim: "")
        case .closed: Text("map.step.closed")
        }
    }
}

/// The green tick on a passed stone, at its top right.
private struct StoneTick: View {
    let state: StepState

    private static let size: CGFloat = 34

    var body: some View {
        if case .passed = state {
            Image(systemName: "checkmark")
                .font(.system(size: Self.size * 0.5, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: Self.size, height: Self.size)
                .background(Theme.right, in: Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                .offset(x: 4, y: -4)
        }
    }
}

/// The world's Show (F24): a stone off the path with the studio's little stage, where the child
/// makes up a dance. Open from the start; a tick, and no stars, once a dance there was danced to its
/// end. It never pulses: the path's next stone is where the quest goes on, and this one is free play.
private struct ShowStone: View {
    let state: StepState
    let action: () -> Void

    private static let size: CGFloat = 96
    private static let closedOpacity = 0.4

    var body: some View {
        let isClosed = state == .closed
        Button(action: action) {
            LittleStage()
                .opacity(isClosed ? Self.closedOpacity : 1)
                .frame(width: Self.size, height: Self.size)
                .background(isClosed ? Theme.emptySlot : .white)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
                .overlay(alignment: .topTrailing) { StoneTick(state: state) }
        }
        .buttonStyle(StoneButtonStyle())
        .disabled(isClosed)
        .accessibilityLabel("map.show")
        .accessibilityValue(value)
        .accessibilityIdentifier("step-show")
    }

    private var value: Text {
        switch state {
        case .passed: Text("map.step.done")
        case .open: Text(verbatim: "")
        case .closed: Text("map.step.closed")
        }
    }
}

/// The way to a neighbouring world (F21): a round window onto it, as awake as the child has made
/// it, with an arrow the way it lies. The way on stays faint and can't be tapped until this world's
/// champion is beaten (no padlock, no price).
private struct WorldStone: View {
    enum Direction {
        case back
        case onward
    }

    let world: WorldScript
    let layers: WorldLayers
    let direction: Direction
    let isOpen: Bool
    let action: () -> Void

    private static let size: CGFloat = 76
    private static let closedOpacity = 0.4
    private static let arrowSize: CGFloat = 30

    var body: some View {
        Button(action: action) {
            BackdropView(world: world.world, layers: layers, cue: .still)
                .opacity(isOpen ? 1 : Self.closedOpacity)
                .frame(width: Self.size, height: Self.size)
                .background(Theme.emptySlot)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
                .overlay(alignment: direction == .onward ? .bottomTrailing : .bottomLeading) { arrow }
        }
        .buttonStyle(StoneButtonStyle())
        .disabled(!isOpen)
        .accessibilityLabel(Text(ChampionLabels(rival: world.champion.rival).world))
        .accessibilityValue(isOpen ? Text(verbatim: "") : Text("map.step.closed"))
        .accessibilityIdentifier(direction == .onward ? "nextWorld" : "previousWorld")
    }

    private var arrow: some View {
        Image(systemName: direction == .onward ? "arrow.right" : "arrow.left")
            .font(.system(size: Self.arrowSize * 0.5, weight: .heavy))
            .foregroundStyle(Theme.ink)
            .frame(width: Self.arrowSize, height: Self.arrowSize)
            .background(isOpen ? Theme.highlight : Theme.emptySlot, in: Circle())
            .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
            .offset(x: direction == .onward ? 4 : -4, y: 4)
    }
}
