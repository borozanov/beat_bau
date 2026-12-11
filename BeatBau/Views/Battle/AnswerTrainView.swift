import AvatarKit
import BeatBauCore
import SwiftUI

/// The child's answer in a Copy round: as many wagons as the rival's phrase has counts, the same
/// train as in the studio. Tap a card on the tray to fill the next free wagon, tap a wagon to take
/// its card off. While the child's dancer dances it, each wagon lights up, and a right card gets a
/// green ✓; after a wrong answer the first wrong card glows orange (never red) until it is changed
/// or tried again. In the intro the two cards go on by themselves.
struct AnswerTrainView: View {
    let store: BattleStore
    let columns: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Count: Identifiable {
        let id: Int
    }

    var body: some View {
        let slots = store.answerSlots
        // The wagons a shorter phrase lost stay at the end for its count-in, puffing away.
        let dropped = store.droppedAnswerSlots
        let wagonCount = slots.count + dropped.count
        CardGrid(
            items: (0..<wagonCount).map(Count.init),
            columns: min(columns, wagonCount),
            rowSpacing: Wagon.rowSpacing
        ) { count in
            if count.id < slots.count {
                wagon(count.id, card: slots[count.id].map(store.card(for:)))
            } else {
                droppedWagon(count.id, card: dropped[count.id - slots.count].map(store.card(for:)))
            }
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.top, Theme.spacing)
        .padding(.bottom, Wagon.bottomPadding)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: slots)
        .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: dropped.count)
        .fullTrainShake(trigger: store.fullTrainTaps, reduceMotion: reduceMotion)
    }

    /// A wagon the shorter phrase lost, with the child's card still on it, puffing away.
    private func droppedWagon(_ index: Int, card: MoveInfo?) -> some View {
        WagonSlot(number: index + 1, card: card, isLit: false, isHinted: false, isRight: false)
            .modifier(PuffAway(reduceMotion: reduceMotion))
    }

    private func wagon(_ index: Int, card: MoveInfo?) -> some View {
        let isHinted = store.battle.hint == index
        let isRight = store.rightAnswerCounts.contains(index)
        return WagonSlot(
            number: index + 1,
            card: card,
            isLit: store.litAnswerCount == index,
            isHinted: isHinted,
            isRight: isRight
        )
        .contentShape(WagonSlot.shape)
        .onTapGesture {
            store.tapSlot(index)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("slot.count \(index + 1)"))
        .accessibilityValue(spokenValue(card: card, isHinted: isHinted, isRight: isRight))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("answer-\(index + 1)")
    }

    private func spokenValue(card: MoveInfo?, isHinted: Bool, isRight: Bool) -> Text {
        let name = card.map { Text($0.label) } ?? Text(verbatim: "")
        if isHinted { return Text("battle.hinted \(name)") }
        return isRight ? Text("battle.right \(name)") : name
    }
}

/// The rival's phrase as cards, on a row of its own above the child's train, with the rival's face:
/// what to copy, in view. Shown in a guided battle, and in a rematch once the child has missed.
/// The card the rival is dancing lights up.
struct RivalCardsView: View {
    let cards: [MoveInfo]
    let litCount: Int?
    let rivalAvatar: AvatarID
    let rivalSkin: SkinID
    /// The cards a shorter phrase lost, at the end of the row, puffing away during its count-in.
    var droppedCards: [MoveInfo] = []

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let height: CGFloat = 64
    private static let faceSize: CGFloat = 48
    private static let litScale: CGFloat = 1.1
    private static let litBorder: CGFloat = 4

    var body: some View {
        HStack(spacing: Theme.spacing) {
            AvatarPortrait(avatar: rivalAvatar, skin: rivalSkin)
                .frame(width: Self.faceSize, height: Self.faceSize)
                .background(.white)
                .clipShape(Circle())
            ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                let isLit = litCount == index
                MoveCardView(move: card, showsLabel: false, emojiSize: Theme.emojiSize * 0.8)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
                            .strokeBorder(Theme.highlight, lineWidth: Self.litBorder)
                            .opacity(isLit ? 1 : 0)
                    }
                    .scaleEffect(isLit ? Self.litScale : 1)
                    .animation(.spring(response: 0.18, dampingFraction: 0.6), value: isLit)
            }
            ForEach(Array(droppedCards.enumerated()), id: \.offset) { _, card in
                MoveCardView(move: card, showsLabel: false, emojiSize: Theme.emojiSize * 0.8)
                    .modifier(PuffAway(reduceMotion: reduceMotion))
            }
        }
        .animation(reduceMotion ? nil : .snappy(duration: 0.3), value: droppedCards.count)
        .frame(height: Self.height)
        .padding(.horizontal, Theme.spacing)
        .padding(.vertical, Theme.spacing / 2)
        .background(Theme.rivalRow, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("battle.rivalCards")
        .accessibilityValue(Text(cards.map { String(localized: $0.label) }.joined(separator: ", ")))
        .accessibilityIdentifier("rivalCards")
    }
}

/// A wagon or a card the phrase lost when it got shorter (after two misses): it stays a moment, so
/// the child sees which, then shrinks away in a puff of sparkles, so the shorter phrase doesn't
/// look like a glitch. With Reduce Motion it only fades. Never tapped, never read out: the train
/// and the rival's row read the shorter phrase. It rests gone, like the drum's sparkle, so it
/// can't pop back once the puff is over.
struct PuffAway: ViewModifier {
    let reduceMotion: Bool

    @State private var hasAppeared = false

    private struct Values {
        /// How small a lost card shrinks as it goes.
        static let goneScale: CGFloat = 0.2
        var scale: CGFloat = Values.goneScale
        var opacity: Double = 0
    }

    /// How long a lost card stays before it goes, and how long going takes (seconds).
    private static let stay = 0.6
    private static let vanish = 0.6
    private static let sparkleSize: CGFloat = 40

    func body(content: Content) -> some View {
        content
            .keyframeAnimator(initialValue: Values(), trigger: hasAppeared) { [reduceMotion] view, values in
                view
                    .scaleEffect(reduceMotion ? 1 : values.scale)
                    .opacity(values.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    MoveKeyframe(1)
                    LinearKeyframe(1, duration: Self.stay)
                    CubicKeyframe(Values.goneScale, duration: Self.vanish)
                }
                KeyframeTrack(\.opacity) {
                    MoveKeyframe(1)
                    LinearKeyframe(1, duration: Self.stay)
                    LinearKeyframe(0, duration: Self.vanish)
                }
            }
            .overlay { sparkles }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear { hasAppeared = true }
    }

    /// The puff: sparkles bursting as the card goes; none with Reduce Motion.
    private var sparkles: some View {
        Image(systemName: "sparkles")
            .font(.system(size: Self.sparkleSize, weight: .bold))
            .foregroundStyle(Theme.star)
            .keyframeAnimator(initialValue: Values(), trigger: hasAppeared) { [reduceMotion] view, values in
                view
                    .scaleEffect(values.scale * 2)
                    .opacity(reduceMotion ? 0 : values.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.scale) {
                    LinearKeyframe(Values.goneScale, duration: Self.stay)
                    SpringKeyframe(1, duration: Self.vanish, spring: .snappy)
                }
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(0, duration: Self.stay)
                    LinearKeyframe(1, duration: Self.vanish / 3)
                    LinearKeyframe(0, duration: Self.vanish * 2 / 3)
                }
            }
    }
}

/// The battle's tray: in the first battle only the moves in play and one more, in a rematch every
/// core move, raised on the shelf like in the studio. Faded and disabled while it isn't the child's
/// turn, so VoiceOver says the cards are dimmed and the UI tests can wait for the turn. In the
/// intro a finger taps the cards that go on the train.
struct BattleTrayView: View {
    let store: BattleStore
    let columns: Int
    let isOpen: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Goes up each time a tap adds a card, so the phone ticks once per card.
    @State private var cardsAdded = 0

    private static let closedOpacity = 0.5
    private static let shadowRadius: CGFloat = 3
    private static let shadowDrop: CGFloat = 3
    private static let fingerSize: CGFloat = 34
    private static let tappedScale: CGFloat = 1.08

    var body: some View {
        let tapped = store.introTappedMove
        CardGrid(items: store.trayMoves, columns: columns) { move in
            let isTapped = tapped == move.id
            MoveCardView(move: move)
                .cardCell()
                .shadow(color: Theme.raisedCardShadow, radius: Self.shadowRadius, y: Self.shadowDrop)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "hand.point.up.left.fill")
                        .font(.system(size: Self.fingerSize))
                        .foregroundStyle(Theme.ink)
                        .opacity(isTapped ? 1 : 0)
                        .offset(x: 6, y: 8)
                        .accessibilityHidden(true)
                }
                .scaleEffect(isTapped && !reduceMotion ? Self.tappedScale : 1)
                .animation(.snappy(duration: 0.15), value: isTapped)
                // The intro's cards stand out even while the tray is closed.
                .opacity(isOpen || isTapped ? 1 : Self.closedOpacity)
                .onTapGesture {
                    if store.tapTrayCard(move.id) != nil {
                        cardsAdded += 1
                    }
                }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(Text("tray.addHint"))
                .accessibilityIdentifier("battleCard-\(move.id.rawValue)")
        }
        .padding(Theme.spacing)
        .background(Theme.shelf, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .disabled(!isOpen)
        .animation(.snappy(duration: 0.2), value: isOpen)
        .sensoryFeedback(.selection, trigger: cardsAdded)
        // A soft bump when the answer has no room; the train shakes at the same time.
        .sensoryFeedback(.impact(flexibility: .soft), trigger: store.fullTrainTaps)
    }
}
