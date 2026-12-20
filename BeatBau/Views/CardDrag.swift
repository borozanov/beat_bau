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

extension View {
    /// What floats over a screen with a train while cards move (the studio, a world's Show, F24):
    /// the card under the finger while dragging, and a tapped tray card flying to its count. Put it
    /// on the view that names `CardDragState.coordinateSpace`.
    func cardDragOverlays(dragState: CardDragState, card: @escaping (MoveID) -> MoveInfo) -> some View {
        modifier(CardDragOverlays(dragState: dragState, card: card))
    }
}

private struct CardDragOverlays: ViewModifier {
    let dragState: CardDragState
    let card: (MoveID) -> MoveInfo

    private static let floatingCardSize: CGFloat = 92

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topLeading) { floatingCard }
            .overlay(alignment: .topLeading) { flyingCard }
    }

    /// A tapped tray card on its way to the count it was added to.
    @ViewBuilder
    private var flyingCard: some View {
        if let flight = dragState.flight {
            FlyingCard(flight: flight, card: card(flight.move)) {
                dragState.land(flight)
            }
            .id(flight.id)
        }
    }

    /// The card under the finger while dragging.
    @ViewBuilder
    private var floatingCard: some View {
        if let session = dragState.session {
            MoveCardView(move: card(session.move), showsLabel: false, emojiSize: 44)
                .frame(width: Self.floatingCardSize, height: Self.floatingCardSize)
                .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
                .rotationEffect(.degrees(-4))
                .position(session.location)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Lifts off exactly over the tapped tray card and glides to exactly where its count shows
/// the card, matching its size, then hands over to the card in the slot (I-021). The label
/// fades as it goes, since cards ride in the train without one.
private struct FlyingCard: View {
    let flight: CardDragState.Flight
    let card: MoveInfo
    let onLand: () -> Void

    @State private var hasLanded = false

    /// Smooth, with no overshoot, so the landing matches the card in the slot without a pop.
    private static let flightAnimation = Animation.smooth(duration: 0.24)
    private static let shadowRadius: CGFloat = 6
    private static let shadowDrop: CGFloat = 4

    var body: some View {
        let frame = hasLanded ? flight.destination : flight.start
        MoveCardView(move: card, showsLabel: !hasLanded)
            .frame(width: frame.width, height: frame.height)
            .shadow(
                color: hasLanded ? .clear : Theme.raisedCardShadow,
                radius: Self.shadowRadius,
                y: Self.shadowDrop
            )
            .position(x: frame.midX, y: frame.midY)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear {
                withAnimation(Self.flightAnimation) {
                    hasLanded = true
                } completion: {
                    onLand()
                }
            }
    }
}
