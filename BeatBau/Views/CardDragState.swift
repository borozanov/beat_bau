import AvatarKit
import SwiftUI

/// View state for a card that is being dragged, plus where the slots are on screen.
@MainActor
@Observable
final class CardDragState {
    nonisolated static let coordinateSpace = "studio"
    static let minimumDistance: CGFloat = 8

    struct Session: Equatable {
        let move: MoveID
        let origin: DragOrigin
        var location: CGPoint
    }

    private(set) var session: Session?
    @ObservationIgnored private var slotFrames: [Int: CGRect] = [:]

    /// The slot under the dragged card, if any.
    var hoveredSlot: Int? {
        guard let session else { return nil }
        return slot(at: session.location)
    }

    func setFrame(_ frame: CGRect, forSlot index: Int) {
        slotFrames[index] = frame
    }

    func update(move: MoveID, origin: DragOrigin, location: CGPoint) {
        session = Session(move: move, origin: origin, location: location)
    }

    /// Ends the drag and returns the slot the card was released on.
    func finish(at location: CGPoint) -> Int? {
        session = nil
        return slot(at: location)
    }

    func isDragging(fromSlot index: Int) -> Bool {
        session?.origin == .slot(index)
    }

    private func slot(at location: CGPoint) -> Int? {
        slotFrames.first { $0.value.contains(location) }?.key
    }
}

/// Lets a card be picked up immediately (no long-press) and dropped on a slot.
private struct CardDragModifier: ViewModifier {
    let move: MoveID
    let origin: DragOrigin
    let dragState: CardDragState
    let store: StudioStore

    func body(content: Content) -> some View {
        content.gesture(
            DragGesture(
                minimumDistance: CardDragState.minimumDistance,
                coordinateSpace: .named(CardDragState.coordinateSpace)
            )
            .onChanged { value in
                dragState.update(move: move, origin: origin, location: value.location)
            }
            .onEnded { value in
                let target = dragState.finish(at: value.location)
                store.drop(move, from: origin, onSlot: target)
            }
        )
    }
}

extension View {
    func cardDrag(_ move: MoveID, from origin: DragOrigin, dragState: CardDragState, store: StudioStore) -> some View {
        modifier(CardDragModifier(move: move, origin: origin, dragState: dragState, store: store))
    }
}
