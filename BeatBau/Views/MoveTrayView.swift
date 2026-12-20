import AvatarKit
import BeatBauCore
import SwiftUI

/// The library of move cards, on a warm toy shelf: the cards stand raised with a soft shadow,
/// so they look like things to pick up, unlike the cards riding flat in the train (I-015).
/// Tap a card to add it to the next free count, or drag it onto the count you want. The studio's
/// tray, and a world's Show's (F24).
struct MoveTrayView<Board: TrainBoard>: View {
    let store: Board
    /// The cards on the shelf: in the studio the core moves and the dancer's own; in a Show the
    /// world's cards.
    let moves: [MoveInfo]
    let dragState: CardDragState
    /// The board's columns, the train's. A dancer with a move of its own may get one more
    /// (`TrayLayout`).
    let columns: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Goes up each time a tap adds a card, so the phone ticks once per card.
    @State private var cardsAdded = 0

    var body: some View {
        let trayColumns = TrayLayout.columns(forCards: moves.count, boardColumns: columns)
        CardGrid(
            items: moves,
            columns: trayColumns,
            columnSpacing: trayColumns > columns ? Shelf.crowdedSpacing : Theme.spacing
        ) { move in
            MoveCardView(move: move, showsLength: true)
                .cardCell()
                .shadow(color: Theme.raisedCardShadow, radius: Shelf.shadowRadius, y: Shelf.shadowDrop)
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .named(CardDragState.coordinateSpace))
                } action: { frame in
                    dragState.setFrame(frame, forTrayCard: move.id)
                }
                .onTapGesture {
                    add(move.id)
                }
                .cardDrag(move.id, from: .tray, dragState: dragState, store: store)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(Text("tray.addHint"))
                .accessibilityIdentifier("card-\(move.id.rawValue)")
        }
        .padding(Theme.spacing)
        .background(Theme.shelf, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .overlay(alignment: .bottom) {
            // The shelf's front edge, a little darker, like a plank seen from the front.
            UnevenRoundedRectangle(bottomLeadingRadius: Theme.panelCorner, bottomTrailingRadius: Theme.panelCorner, style: .continuous)
                .fill(Theme.shelfEdge)
                .frame(height: Shelf.edgeHeight)
                .accessibilityHidden(true)
        }
        // The same light tick as picking a dancer or a colour, once per card added.
        .sensoryFeedback(.selection, trigger: cardsAdded)
        // A soft bump when the train has no room; the train shakes at the same time.
        .sensoryFeedback(.impact(flexibility: .soft), trigger: store.fullTrainTaps)
    }

    /// Adds the card to the first free count (a long card to the first free pair) and sends a
    /// copy flying there from the tapped card. With Reduce Motion on, the card just appears.
    private func add(_ move: MoveID) {
        guard let slot = store.tapTrayCard(move), let counts = store.cardCounts(covering: slot) else { return }
        cardsAdded += 1
        if !reduceMotion {
            dragState.startFlight(move: move, toCounts: counts, cardInset: Wagon.cardInset)
        }
    }
}

private enum Shelf {
    /// Between the cards of a tray with an extra column, so five still clear the 60 pt touch
    /// target on a 375 pt-wide iPhone.
    static let crowdedSpacing: CGFloat = 6
    static let shadowRadius: CGFloat = 3
    static let shadowDrop: CGFloat = 3
    static let edgeHeight: CGFloat = 6
}
