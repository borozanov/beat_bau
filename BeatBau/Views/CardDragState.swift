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

    /// Ends a drag that never finished, for example when a system gesture took over.
    /// Only that card's drag is ended; another finger's drag keeps going.
    func cancel(move: MoveID, origin: DragOrigin) {
        guard session?.move == move, session?.origin == origin else { return }
        session = nil
    }

    func isDragging(fromSlot index: Int) -> Bool {
        session?.origin == .slot(index)
    }

    private func slot(at location: CGPoint) -> Int? {
        slotFrames.first { $0.value.contains(location) }?.key
    }
}

/// Lets a card be picked up immediately (no long-press) and dropped on a slot.
///
/// `onEnded` is not called when the system cancels a drag (a system gesture, an alert, the
/// app going to the background). SwiftUI does reset `@GestureState` in that case, so its
/// reset is what ends a cancelled drag. On a normal release `finish` has usually already
/// ended the session and `cancel` does nothing; if SwiftUI resets first, `finish` still
/// returns the slot under the finger, so the order doesn't matter.
private struct CardDragModifier: ViewModifier {
    let move: MoveID
    let origin: DragOrigin
    let dragState: CardDragState
    let store: StudioStore

    @GestureState private var isPressed = false

    func body(content: Content) -> some View {
        content
            .gesture(
                DragGesture(
                    minimumDistance: CardDragState.minimumDistance,
                    coordinateSpace: .named(CardDragState.coordinateSpace)
                )
                .updating($isPressed) { _, isPressed, _ in
                    isPressed = true
                }
                .onChanged { value in
                    dragState.update(move: move, origin: origin, location: value.location)
                }
                .onEnded { value in
                    let target = dragState.finish(at: value.location)
                    store.drop(move, from: origin, onSlot: target)
                }
            )
            .onChange(of: isPressed) { _, isPressed in
                if !isPressed {
                    dragState.cancel(move: move, origin: origin)
                }
            }
    }
}

extension View {
    func cardDrag(_ move: MoveID, from origin: DragOrigin, dragState: CardDragState, store: StudioStore) -> some View {
        modifier(CardDragModifier(move: move, origin: origin, dragState: dragState, store: store))
    }
}
