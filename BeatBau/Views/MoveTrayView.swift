import AvatarKit
import BeatBauCore
import SwiftUI

/// The library of move cards. Drag a card onto a slot, or tap it and then tap slots.
struct MoveTrayView: View {
    let store: StudioStore
    /// The tray offers this avatar's special moves next to the core moves.
    let dancer: AvatarID
    let dragState: CardDragState
    let columns: Int

    var body: some View {
        CardGrid(items: store.trayMoves(for: dancer), columns: columns) { move in
            MoveCardView(move: move, isSelected: store.selectedMove == move.id)
                .cardCell()
                .scaleEffect(store.selectedMove == move.id ? 1.06 : 1)
                .animation(.snappy(duration: 0.15), value: store.selectedMove)
                .onTapGesture {
                    store.tapTrayCard(move.id)
                }
                .cardDrag(move.id, from: .tray, dragState: dragState, store: store)
                .accessibilityAddTraits(store.selectedMove == move.id ? [.isButton, .isSelected] : .isButton)
                .accessibilityIdentifier("card-\(move.id.rawValue)")
        }
        // The same light tick as picking a dancer or a colour: when a card is picked up with a
        // tap, or another one is picked instead. Putting a card back down stays quiet.
        .sensoryFeedback(.selection, trigger: store.selectedMove) { _, picked in picked != nil }
    }
}
