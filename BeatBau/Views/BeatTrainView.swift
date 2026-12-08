import AvatarKit
import BeatBauCore
import SwiftUI

/// The 8-count timeline. Each slot holds at most one move card.
struct BeatTrainView: View {
    let store: StudioStore
    let dragState: CardDragState
    let columns: Int

    private struct Slot: Identifiable {
        let id: Int
    }

    var body: some View {
        CardGrid(items: (0..<Routine.slotCount).map(Slot.init), columns: columns) { slot in
            slotView(slot.id)
        }
        .padding(Theme.spacing)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .animation(.snappy(duration: 0.2), value: store.routine)
    }

    private func slotView(_ index: Int) -> some View {
        let move = store.routine.move(at: index).map(store.card(for:))
        let isLit = store.playhead?.section == .routine && store.playhead?.count == index
        let isHovered = dragState.hoveredSlot == index
        let shape = RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)

        return ZStack {
            shape.fill(Theme.emptySlot)
            if let move {
                MoveCardView(move: move, showsLabel: false)
                    .opacity(dragState.isDragging(fromSlot: index) ? 0.25 : 1)
                    .transition(.scale.combined(with: .opacity))
            }
            Text(verbatim: "\(index + 1)")
                .font(Theme.label(18))
                .foregroundStyle(Theme.ink.opacity(move == nil ? 0.45 : 0.8))
                .padding(.leading, 8)
                .padding(.top, 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .overlay {
            shape.strokeBorder(
                isLit ? Theme.highlight : (isHovered ? Theme.accent : .clear),
                lineWidth: 6
            )
        }
        .cardCell()
        .scaleEffect(isLit ? 1.08 : (isHovered ? 1.05 : 1))
        .animation(.spring(response: 0.18, dampingFraction: 0.6), value: isLit)
        .animation(.snappy(duration: 0.15), value: isHovered)
        .contentShape(shape)
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(CardDragState.coordinateSpace))
        } action: { frame in
            dragState.setFrame(frame, forSlot: index)
        }
        .onTapGesture {
            store.tapSlot(index)
        }
        .modifier(SlotDrag(move: move?.id, index: index, dragState: dragState, store: store))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("slot.count \(index + 1)"))
        .accessibilityValue(move.map { Text($0.label) } ?? Text(verbatim: ""))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("slot-\(index + 1)")
    }
}

/// Only a filled slot can be dragged.
private struct SlotDrag: ViewModifier {
    let move: MoveID?
    let index: Int
    let dragState: CardDragState
    let store: StudioStore

    func body(content: Content) -> some View {
        if let move {
            content.cardDrag(move, from: .slot(index), dragState: dragState, store: store)
        } else {
            content
        }
    }
}
