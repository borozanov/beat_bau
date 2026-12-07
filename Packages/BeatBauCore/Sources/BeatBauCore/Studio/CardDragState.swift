import AvatarKit
import CoreGraphics
import Observation

/// View state for a card that is being dragged, plus where the slots are on screen.
@MainActor
@Observable
public final class CardDragState {
    public nonisolated static let coordinateSpace = "studio"
    public static let minimumDistance: CGFloat = 8

    public struct Session: Equatable {
        public let move: MoveID
        public let origin: DragOrigin
        public var location: CGPoint
    }

    public private(set) var session: Session?
    @ObservationIgnored private var slotFrames: [Int: CGRect] = [:]

    public init() {}

    /// The slot under the dragged card, if any.
    public var hoveredSlot: Int? {
        guard let session else { return nil }
        return slot(at: session.location)
    }

    public func setFrame(_ frame: CGRect, forSlot index: Int) {
        slotFrames[index] = frame
    }

    public func update(move: MoveID, origin: DragOrigin, location: CGPoint) {
        session = Session(move: move, origin: origin, location: location)
    }

    /// Ends the drag and returns the slot the card was released on.
    public func finish(at location: CGPoint) -> Int? {
        session = nil
        return slot(at: location)
    }

    /// Ends a drag that never finished, for example when a system gesture took over.
    /// Only that card's drag is ended; another finger's drag keeps going.
    public func cancel(move: MoveID, origin: DragOrigin) {
        guard session?.move == move, session?.origin == origin else { return }
        session = nil
    }

    public func isDragging(fromSlot index: Int) -> Bool {
        session?.origin == .slot(index)
    }

    private func slot(at location: CGPoint) -> Int? {
        slotFrames.first { $0.value.contains(location) }?.key
    }
}
