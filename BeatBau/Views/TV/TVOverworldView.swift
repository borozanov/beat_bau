import BeatBauCore
import SwiftUI

/// What the TV shows while the phone shows the overworld (F23): the same sea, islands and dancer,
/// standing still, with bigger islands and a margin the TV may crop. Nothing on the TV can be
/// touched, and nothing on it breathes.
struct TVOverworldView: View {
    let store: OverworldStore
    let dancerStore: DancerStore

    /// Islands can grow bigger than on the phone: the TV is watched from the sofa.
    private static let largestIsland: CGFloat = 260

    var body: some View {
        GeometryReader { proxy in
            OverworldMap(
                islands: store.islands,
                dancer: dancerStore.dancer,
                margin: TVLayout.margin(for: proxy.size),
                largestIsland: Self.largestIsland
            ) { island, size in
                IslandFace(island: island, size: size)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
