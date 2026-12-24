import SwiftUI

/// The scenery behind the dancers: a world's backdrop, drawn in code like the dancers (D16). It
/// follows the music only through `cue`, which the app derives from the audio playhead, so the
/// backdrop and the dancer keep one clock. `layers` says how awake the world is. With Reduce Motion
/// it stands still; its colours still show the world. Decoration only: VoiceOver skips it. A world
/// this version doesn't know shows the studio.
public struct BackdropView: View {
    private let world: WorldID
    private let layers: WorldLayers
    private let cue: SceneCue

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(world: WorldID, layers: WorldLayers = .all, cue: SceneCue) {
        self.world = world
        self.layers = layers
        self.cue = cue
    }

    public var body: some View {
        scenery
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var scenery: some View {
        let cue = cue.calmed(byReduceMotion: reduceMotion)
        switch world {
        case .jungle:
            JungleBackdrop(layers: layers, cue: cue)
        case .ice:
            IceBackdrop(layers: layers, cue: cue)
        case .candy:
            CandyBackdrop(layers: layers, cue: cue)
        case .clouds:
            CloudsBackdrop(layers: layers, cue: cue)
        default:
            // The studio is always fully awake: it is the toy, never a world to wake up.
            StudioBackdrop()
        }
    }
}

#Preview("Studio") {
    BackdropView(world: .studio, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Jungle, awake") {
    BackdropView(world: .jungle, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Jungle, asleep") {
    BackdropView(world: .jungle, layers: .asleep, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Jungle, bass and drums") {
    BackdropView(world: .jungle, layers: [.bass, .drums], cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Ice, awake") {
    BackdropView(world: .ice, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Ice, asleep") {
    BackdropView(world: .ice, layers: .asleep, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Ice, bass and drums") {
    BackdropView(world: .ice, layers: [.bass, .drums], cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Candy, awake") {
    BackdropView(world: .candy, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Candy, asleep") {
    BackdropView(world: .candy, layers: .asleep, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Candy, bass and drums") {
    BackdropView(world: .candy, layers: [.bass, .drums], cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Clouds, awake") {
    BackdropView(world: .clouds, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Clouds, asleep") {
    BackdropView(world: .clouds, layers: .asleep, cue: .still)
        .frame(width: 390, height: 300)
}

#Preview("Clouds, bass and drums") {
    BackdropView(world: .clouds, layers: [.bass, .drums], cue: .still)
        .frame(width: 390, height: 300)
}
