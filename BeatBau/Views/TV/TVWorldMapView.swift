import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// What the TV shows while the phone shows a world's map (F21): the world as awake as the child has
/// made it, with its champion waiting in the middle. Nothing on the TV can be touched.
struct TVWorldMapView: View {
    let store: WorldMapStore

    var body: some View {
        GeometryReader { proxy in
            AvatarView(avatar: store.championAvatar, skin: store.championSkin, cue: .idle)
                .padding(TVLayout.margin(for: proxy.size))
        }
        .background {
            BackdropView(world: store.world.world, layers: store.layers, cue: .still)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
