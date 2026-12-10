import AvatarKit
import BeatBauCore
import SwiftUI

/// What the TV shows during "Jetzt du!" (F9): the dancer dancing the move on one side, to copy from
/// across the room; on the other the card to dance, big, with the counter and the next card below
/// it. Follows the same playhead as the phone. Nothing here can be touched.
struct TVNowYouView: View {
    let store: StudioStore
    let dancerStore: DancerStore

    /// How much of the width the dancer takes; the cards take the rest.
    private static let dancerShare: CGFloat = 0.45
    private static let footerFraction: CGFloat = 0.3
    private static let cardEmojiFraction: CGFloat = 0.32
    private static let labelFraction: CGFloat = 0.2
    private static let counterSize: CGFloat = 200
    private static let counterMinimumScale: CGFloat = 0.3
    private static let previewEmojiFraction: CGFloat = 0.5

    var body: some View {
        GeometryReader { proxy in
            let margin = TVLayout.margin(for: proxy.size)
            let innerWidth = proxy.size.width - 3 * margin
            let innerHeight = proxy.size.height - 2 * margin
            HStack(spacing: margin) {
                TVDancerView(store: store, dancerStore: dancerStore, showsCountIn: false)
                    .frame(width: innerWidth * Self.dancerShare)
                VStack(spacing: margin / 2) {
                    currentCard(emojiSize: innerHeight * Self.cardEmojiFraction)
                    footer(height: innerHeight * Self.footerFraction, spacing: margin / 2)
                }
            }
            .padding(margin)
        }
        .background(Theme.background)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func currentCard(emojiSize: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.panelCorner * 1.5, style: .continuous)
        return Group {
            if let move = store.currentCard {
                MoveCardView(move: move, emojiSize: emojiSize, labelSize: emojiSize * Self.labelFraction)
                    .clipShape(shape)
            } else {
                Text(verbatim: Theme.restEmoji)
                    .font(.system(size: emojiSize))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.emptySlot, in: shape)
            }
        }
        .scaleEffect(store.isOnBeat ? 1.0 : 0.95)
        .animation(.spring(response: 0.2, dampingFraction: 0.5), value: store.isOnBeat)
    }

    private func footer(height: CGFloat, spacing: CGFloat) -> some View {
        HStack(spacing: spacing) {
            counter
                .frame(maxWidth: .infinity)
            nextPreview(size: height)
        }
        .frame(height: height)
    }

    private var counter: some View {
        let isCountIn = store.playhead?.section == .countIn
        return Text(verbatim: store.playhead.map { "\($0.displayNumber)" } ?? " ")
            .font(.system(size: Self.counterSize, weight: .black, design: .rounded))
            .minimumScaleFactor(Self.counterMinimumScale)
            .lineLimit(1)
            .foregroundStyle(isCountIn ? Theme.accent : Theme.ink)
            .scaleEffect(store.isOnBeat ? 1.15 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: store.isOnBeat)
    }

    private func nextPreview(size: CGFloat) -> some View {
        let emojiSize = size * Self.previewEmojiFraction
        return Group {
            if let move = store.upcomingCard {
                MoveCardView(move: move, showsLabel: false, emojiSize: emojiSize)
            } else {
                Text(verbatim: store.isOnLastBeat ? Theme.finishEmoji : Theme.restEmoji)
                    .font(.system(size: emojiSize))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.emptySlot, in: RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
            }
        }
        .frame(width: size, height: size)
        .opacity(store.isPlaying ? 1 : 0)
    }
}
