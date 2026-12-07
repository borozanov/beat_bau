import AvatarKit
import BeatBauCore
import SwiftUI

/// "Jetzt du!": the child dances the routine. One huge card for the current count,
/// a small preview of the next one and a big beat counter. No scoring, no feedback.
struct NowYouView: View {
    let store: StudioStore
    @Environment(\.dismiss) private var dismiss

    private static let restEmoji = "🧍"
    private static let finishEmoji = "🎉"
    private static let buttonSize: CGFloat = 68
    private static let previewSize: CGFloat = 110

    var body: some View {
        GeometryReader { proxy in
            let isWide = proxy.size.width > proxy.size.height
            let layout = isWide ? AnyLayout(HStackLayout(spacing: 16)) : AnyLayout(VStackLayout(spacing: 16))
            layout {
                currentCard(in: proxy.size)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                sidePanel(isWide: isWide)
            }
            .padding(16)
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear(perform: store.play)
        .onDisappear(perform: store.stop)
    }

    // MARK: - Current card

    @ViewBuilder
    private func currentCard(in size: CGSize) -> some View {
        let emojiSize = min(size.width, size.height) * 0.42
        let labelSize = max(Theme.labelSize * 2, emojiSize * 0.2)
        let shape = RoundedRectangle(cornerRadius: Theme.panelCorner * 1.5, style: .continuous)

        Group {
            if !store.isPlaying {
                Button(action: store.play) {
                    Image(systemName: "play.fill")
                        .font(.system(size: emojiSize * 0.8, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.green, in: shape)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("control.play")
                .accessibilityIdentifier("nowYouPlay")
            } else if let move = currentMove {
                MoveCardView(move: move, emojiSize: emojiSize, labelSize: labelSize)
                    .clipShape(shape)
            } else {
                Text(verbatim: Self.restEmoji)
                    .font(.system(size: emojiSize))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.emptySlot, in: shape)
                    .accessibilityHidden(true)
            }
        }
        .scaleEffect(isOnBeat ? 1.0 : 0.95)
        .animation(.spring(response: 0.2, dampingFraction: 0.5), value: isOnBeat)
    }

    // MARK: - Counter, preview, buttons

    private func sidePanel(isWide: Bool) -> some View {
        let layout = isWide ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            closeButton
            beatCounter
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            nextPreview
        }
        .frame(maxWidth: isWide ? 200 : .infinity, maxHeight: isWide ? .infinity : 130)
    }

    private var beatCounter: some View {
        let isCountIn = store.playhead?.section == .countIn
        return Text(verbatim: store.playhead.map { "\($0.displayNumber)" } ?? " ")
            .font(.system(size: 110, weight: .black, design: .rounded))
            .minimumScaleFactor(0.4)
            .lineLimit(1)
            .foregroundStyle(isCountIn ? Theme.accent : Theme.ink)
            .contentTransition(.identity)
            .scaleEffect(isOnBeat ? 1.15 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: isOnBeat)
            .accessibilityIdentifier("beatCounter")
    }

    private var nextPreview: some View {
        Group {
            if let move = upcomingMove {
                MoveCardView(move: move, showsLabel: false, emojiSize: 52)
            } else {
                Text(verbatim: isLastBeat ? Self.finishEmoji : Self.restEmoji)
                    .font(.system(size: 52))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.emptySlot, in: RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
                    .accessibilityHidden(true)
            }
        }
        .frame(width: Self.previewSize, height: Self.previewSize)
        .opacity(store.isPlaying ? 1 : 0)
        .overlay(alignment: .topLeading) {
            Image(systemName: "arrow.right.circle.fill")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Theme.accent, .white)
                .offset(x: -10, y: -10)
                .opacity(store.isPlaying ? 1 : 0)
                .accessibilityHidden(true)
        }
        .accessibilityIdentifier("nextCard")
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 28, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .frame(width: Self.buttonSize, height: Self.buttonSize)
                .background(Theme.emptySlot, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("control.close")
        .accessibilityIdentifier("nowYouClose")
    }

    // MARK: - Derived

    private var currentMove: MoveInfo? {
        store.routine.move(at: store.playhead).map(store.card(for:))
    }

    private var upcomingMove: MoveInfo? {
        store.routine.move(at: store.upcomingPosition).map(store.card(for:))
    }

    private var isLastBeat: Bool {
        store.playhead != nil && store.upcomingPosition == nil
    }

    private var isOnBeat: Bool {
        store.playhead?.isOffBeat == false
    }
}
