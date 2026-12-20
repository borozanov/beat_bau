import AvatarKit
import BeatBauCore
import SwiftUI

/// Lets a card be picked up immediately (no long-press) and dropped on a slot.
///
/// `onEnded` is not called when the system cancels a drag (a system gesture, an alert, the
/// app going to the background). SwiftUI does reset `@GestureState` in that case, so its
/// reset is what ends a cancelled drag. On a normal release `finish` has usually already
/// ended the session and `cancel` does nothing; if SwiftUI resets first, `finish` still
/// returns the slot under the finger, so the order doesn't matter.
private struct CardDragModifier<Board: TrainBoard>: ViewModifier {
    let move: MoveID
    let origin: DragOrigin
    let dragState: CardDragState
    let store: Board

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
    /// Works on any train: the studio's, and a world's Show (F24).
    func cardDrag(_ move: MoveID, from origin: DragOrigin, dragState: CardDragState, store: some TrainBoard) -> some View {
        modifier(CardDragModifier(move: move, origin: origin, dragState: dragState, store: store))
    }
}
