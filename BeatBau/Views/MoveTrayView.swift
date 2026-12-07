import AvatarKit
import SwiftUI

/// The library of move cards. Drag a card onto a slot, or tap it and then tap slots.
struct MoveTrayView: View {
    let store: StudioStore
    let dragState: CardDragState
    let columns: Int

    var body: some View {
        CardGrid(items: store.trayMoves, columns: columns) { move in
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
    }
}
