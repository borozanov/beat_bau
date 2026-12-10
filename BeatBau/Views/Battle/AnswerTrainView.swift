import AvatarKit
import BeatBauCore
import SwiftUI

/// The child's answer in a Copy round: as many wagons as the rival's phrase has counts, the same
/// train as in the studio. Tap a card on the tray to fill the next free wagon, tap a wagon to take
/// its card off. While the rival dances, the wagon of the count it is on lights up; after a wrong
/// answer the first wrong card glows orange (never red) until it is changed or tried again.
struct AnswerTrainView: View {
    let store: BattleStore
    let columns: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Count: Identifiable {
        let id: Int
    }

    var body: some View {
        let answer = store.battle.answer
        CardGrid(
            items: answer.slots.indices.map(Count.init),
            columns: min(columns, answer.counts),
            rowSpacing: Wagon.rowSpacing
        ) { count in
            wagon(count.id, card: answer.slots[count.id].map(store.card(for:)))
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.top, Theme.spacing)
        .padding(.bottom, Wagon.bottomPadding)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .animation(reduceMotion ? nil : .snappy(duration: 0.2), value: answer)
        .fullTrainShake(trigger: store.fullTrainTaps, reduceMotion: reduceMotion)
    }

    private func wagon(_ index: Int, card: MoveInfo?) -> some View {
        let isHinted = store.battle.hint == index
        return WagonSlot(
            number: index + 1,
            card: card,
            isLit: store.litAnswerCount == index,
            isHinted: isHinted
        )
        .contentShape(WagonSlot.shape)
        .onTapGesture {
            store.tapSlot(index)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("slot.count \(index + 1)"))
        .accessibilityValue(spokenValue(card: card, isHinted: isHinted))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("answer-\(index + 1)")
    }

    private func spokenValue(card: MoveInfo?, isHinted: Bool) -> Text {
        let name = card.map { Text($0.label) } ?? Text(verbatim: "")
        return isHinted ? Text("battle.hinted \(name)") : name
    }
}

/// The battle's tray: the core moves, raised on the shelf like in the studio. Every phrase a child
/// copies is made of them. Faded and disabled while it isn't the child's turn, so VoiceOver says
/// the cards are dimmed and the UI tests can wait for the turn.
struct BattleTrayView: View {
    let store: BattleStore
    let columns: Int
    let isOpen: Bool

    /// Goes up each time a tap adds a card, so the phone ticks once per card.
    @State private var cardsAdded = 0

    private static let closedOpacity = 0.5
    private static let shadowRadius: CGFloat = 3
    private static let shadowDrop: CGFloat = 3

    var body: some View {
        CardGrid(items: store.trayMoves, columns: columns) { move in
            MoveCardView(move: move)
                .cardCell()
                .shadow(color: Theme.raisedCardShadow, radius: Self.shadowRadius, y: Self.shadowDrop)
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
        .opacity(isOpen ? 1 : Self.closedOpacity)
        .animation(.snappy(duration: 0.2), value: isOpen)
        .sensoryFeedback(.selection, trigger: cardsAdded)
        // A soft bump when the answer has no room; the train shakes at the same time.
        .sensoryFeedback(.impact(flexibility: .soft), trigger: store.fullTrainTaps)
    }
}
