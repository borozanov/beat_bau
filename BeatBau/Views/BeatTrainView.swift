import AvatarKit
import BeatBauCore
import SwiftUI

/// The 8-count timeline, drawn as a train: each count is a wagon on a track that carries at most
/// one move card. An empty wagon has a dashed outline, so it reads as "a card goes here"; the
/// tray below looks like a shelf of raised cards instead (I-015).
struct BeatTrainView: View {
    let store: StudioStore
    /// Who dances: a special card of another avatar shows that avatar's badge.
    let dancer: DancerSelection
    let dragState: CardDragState
    let columns: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Slot: Identifiable {
        let id: Int
    }

    var body: some View {
        CardGrid(items: (0..<Routine.slotCount).map(Slot.init), columns: columns, rowSpacing: Wagon.rowSpacing) { slot in
            slotView(slot.id)
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.top, Theme.spacing)
        .padding(.bottom, Wagon.bottomPadding)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .animation(.snappy(duration: 0.2), value: store.routine)
        .fullTrainShake(trigger: store.fullTrainTaps, reduceMotion: reduceMotion)
    }

    private func slotView(_ index: Int) -> some View {
        let move = store.routine.move(at: index).map(store.card(for:))
        return WagonSlot(
            number: index + 1,
            card: move,
            badge: move?.badge(for: dancer.avatar),
            badgeSkin: dancer.skin,
            isLit: store.litCount == index,
            isHovered: dragState.hoveredSlot == index,
            cardOpacity: cardOpacity(at: index)
        )
        .contentShape(WagonSlot.shape)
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
        .accessibilityValue(spokenValue(for: move))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("slot-\(index + 1)")
    }
}

extension BeatTrainView {
    /// The card's name for VoiceOver, and whose own move it is when another dancer dances it.
    private func spokenValue(for move: MoveInfo?) -> Text {
        guard let move else { return Text(verbatim: "") }
        guard let owner = move.badge(for: dancer.avatar).flatMap(AvatarCatalog.info(for:)) else {
            return Text(move.label)
        }
        return Text("slot.otherDancersMove \(Text(move.label)) \(Text(owner.label))")
    }

    /// A card being dragged away shows faintly; a card still flying here is hidden until it lands.
    private func cardOpacity(at index: Int) -> Double {
        if dragState.isFlying(toSlot: index) { return 0 }
        return dragState.isDragging(fromSlot: index) ? Self.draggedAwayOpacity : 1
    }

    private static let draggedAwayOpacity = 0.25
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
