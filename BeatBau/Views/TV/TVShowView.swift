import BeatBauCore
import SwiftUI

/// What the TV shows while the phone shows a world's Show (F24): the child's dancer as big as fits,
/// in the world's whole backdrop, with the count-in over it, and the child's eight counts
/// underneath with the one being danced lit, as in the studio's TV picture. It reads the same
/// store and playhead as the phone, so both show the same beat. Nothing here can be touched.
struct TVShowView: View {
    let store: ShowStore
    let dancerStore: DancerStore

    private static let stripHeightFraction: CGFloat = 0.2
    /// Big enough to read from the sofa, as the studio's TV count-in.
    private static let countInSize: CGFloat = 360
    private static let sparkleSize: CGFloat = 220

    var body: some View {
        GeometryReader { proxy in
            let margin = TVLayout.margin(for: proxy.size)
            VStack(spacing: margin / 2) {
                ShowStage(
                    store: store,
                    dancer: dancerStore.dancer,
                    countInSize: Self.countInSize,
                    sparkleSize: Self.sparkleSize
                )
                TVCountStrip(store: store)
                    .frame(height: proxy.size.height * Self.stripHeightFraction)
            }
            .padding(margin)
        }
        .background(Theme.background)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
