import AvatarKit
import BeatBauCore
import SwiftUI

/// The library of move cards. Tap a card to add it to the next free count, or drag it onto
/// the count you want.
struct MoveTrayView: View {
    let store: StudioStore
    /// The tray offers this avatar's special moves next to the core moves.
    let dancer: AvatarID
    let dragState: CardDragState
    let columns: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Goes up each time a tap adds a card, so the phone ticks once per card.
    @State private var cardsAdded = 0

    var body: some View {
        CardGrid(items: store.trayMoves(for: dancer), columns: columns) { move in
            MoveCardView(move: move)
                .cardCell()
                .onTapGesture(coordinateSpace: .named(CardDragState.coordinateSpace)) { location in
                    add(move.id, from: location)
                }
                .cardDrag(move.id, from: .tray, dragState: dragState, store: store)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(Text("tray.addHint"))
                .accessibilityIdentifier("card-\(move.id.rawValue)")
        }
        // The same light tick as picking a dancer or a colour, once per card added.
        .sensoryFeedback(.selection, trigger: cardsAdded)
        // A soft bump when the train has no room; the train shakes at the same time.
        .sensoryFeedback(.impact(flexibility: .soft), trigger: store.fullTrainTaps)
    }

    /// Adds the card to the first free count and sends a copy flying there from the finger.
    /// With Reduce Motion on, the card just appears in its count.
    private func add(_ move: MoveID, from location: CGPoint) {
        guard let slot = store.tapTrayCard(move) else { return }
        cardsAdded += 1
        if !reduceMotion {
            dragState.startFlight(move: move, from: location, toSlot: slot)
        }
    }
}
