import SwiftUI

/// The scenery behind the dancers: a world's backdrop, drawn in code like the dancers (D16). It
/// follows the music only through `cue`, which the app derives from the audio playhead, so the
/// backdrop and the dancer keep one clock. `layers` says how awake the world is. Decoration only:
/// VoiceOver skips it. A world this version doesn't know shows the studio.
public struct BackdropView: View {
    private let world: WorldID
    private let layers: WorldLayers
    private let cue: SceneCue

    public init(world: WorldID, layers: WorldLayers = .all, cue: SceneCue) {
        self.world = world
        self.layers = layers
        self.cue = cue
    }

    public var body: some View {
        StudioBackdrop()
            .accessibilityHidden(true)
    }
}

#Preview("Studio") {
    BackdropView(world: .studio, cue: .still)
        .frame(width: 390, height: 300)
}
