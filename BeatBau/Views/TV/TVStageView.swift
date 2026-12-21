import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// What the TV shows while the phone is in the studio or the dancer picker (F9): the dancer as big
/// as fits, and the eight counts underneath with the one being danced lit. Everything follows the
/// same playhead as the phone, so both show the same beat. Nothing here can be touched.
struct TVStageView: View {
    let store: StudioStore
    let dancerStore: DancerStore

    private static let stripHeightFraction: CGFloat = 0.2

    var body: some View {
        GeometryReader { proxy in
            let margin = TVLayout.margin(for: proxy.size)
            VStack(spacing: margin / 2) {
                TVDancerView(store: store, dancerStore: dancerStore, showsCountIn: true)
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

/// Sizes shared by the TV pictures.
enum TVLayout {
    /// Kept clear at every edge, because many TVs crop the border of the picture (overscan).
    private static let marginFraction: CGFloat = 0.05

    static func margin(for size: CGSize) -> CGFloat {
        min(size.width, size.height) * marginFraction
    }
}

/// The dancer on the stage, as big as the space allows; optionally the count-in (5-6-7-8) over it.
struct TVDancerView: View {
    let store: StudioStore
    let dancerStore: DancerStore
    /// "Jetzt du!" has its own counter beside the dancer, so it leaves this out.
    let showsCountIn: Bool

    /// Big enough to read from the sofa: about a third of a 1080-point-high TV picture.
    private static let countInSize: CGFloat = 360
    private static let countInMinimumScale: CGFloat = 0.3
    private static let dancerPadding: CGFloat = 24

    var body: some View {
        ZStack {
            BackdropView(world: dancerStore.dancer.place, cue: store.sceneCue)
                .clipShape(RoundedRectangle(cornerRadius: Theme.panelCorner * 2, style: .continuous))

            AvatarView(avatar: dancerStore.dancer.avatar, skin: dancerStore.dancer.skin, cue: store.stageCue)
                .padding(.vertical, Self.dancerPadding)

            if showsCountIn, let playhead = store.playhead, playhead.section == .countIn {
                Text(verbatim: "\(playhead.displayNumber)")
                    .font(.system(size: Self.countInSize, weight: .black, design: .rounded))
                    .minimumScaleFactor(Self.countInMinimumScale)
                    .foregroundStyle(Theme.accent.opacity(0.85))
                    .id(playhead.absoluteBeat)
                    .transition(.scale(scale: 1.6).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: store.playhead?.absoluteBeat)
    }
}

/// The eight counts in a row, each with its card's picture; the count being danced is lit, as on
/// the phone's train. A long card (F20) is one picture over its two counts, lit for both beats. The
/// studio's train, and a world's Show's (F24).
struct TVCountStrip<Board: TrainBoard>: View {
    let store: Board

    var body: some View {
        GeometryReader { proxy in
            Grid(horizontalSpacing: CountStripLook.spacing) {
                GridRow {
                    ForEach(TrainLayout.wagons(for: store.routine)) { wagon in
                        count(wagon, emojiSize: proxy.size.height * CountStripLook.emojiFraction)
                            .gridCellColumns(wagon.counts.count)
                    }
                }
            }
        }
    }

    private func count(_ wagon: TrainLayout.Wagon, emojiSize: CGFloat) -> some View {
        let isLit = store.litCounts == wagon.counts
        let shape = RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
        return Group {
            if let move = wagon.move {
                MoveCardView(move: store.card(for: move), showsLabel: false, emojiSize: emojiSize)
            } else {
                shape
                    .fill(Theme.emptyWagon)
                    .overlay {
                        shape.strokeBorder(
                            Theme.emptyWagonOutline,
                            style: StrokeStyle(lineWidth: CountStripLook.emptyBorder, dash: CountStripLook.emptyDash)
                        )
                    }
            }
        }
        .overlay {
            shape
                .strokeBorder(Theme.highlight, lineWidth: CountStripLook.litBorder)
                .opacity(isLit ? 1 : 0)
        }
        .scaleEffect(isLit ? CountStripLook.litScale : 1)
        .animation(.spring(response: 0.18, dampingFraction: 0.6), value: isLit)
    }
}

/// The strip's constants, apart from its generic view (a generic type can't store them).
private enum CountStripLook {
    static let spacing: CGFloat = 16
    static let emojiFraction: CGFloat = 0.5
    static let litScale: CGFloat = 1.08
    static let litBorder: CGFloat = 6
    static let emptyBorder: CGFloat = 3
    static let emptyDash: [CGFloat] = [10, 8]
}
