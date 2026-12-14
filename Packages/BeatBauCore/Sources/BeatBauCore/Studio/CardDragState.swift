import AvatarKit
import CoreGraphics
import Observation

/// View state for a card that is being dragged or is flying to its count after a tap, plus
/// where the slots are on screen.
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

    /// A tapped tray card on its way to the count it was added to. Purely visual: the routine
    /// already has the card; the slot hides it until the flight lands. It starts exactly over
    /// the tapped tray card and ends exactly where the slot shows its card, so there is no jump
    /// when it takes off or lands (I-021).
    public struct Flight: Equatable, Identifiable {
        public let id: Int
        public let move: MoveID
        public let slot: Int
        public let start: CGRect
        public let destination: CGRect
    }

    public private(set) var session: Session?
    public private(set) var flight: Flight?
    @ObservationIgnored private var slotFrames: [Int: CGRect] = [:]
    @ObservationIgnored private var trayCardFrames: [MoveID: CGRect] = [:]
    @ObservationIgnored private var flightsStarted = 0

    public init() {}

    /// The slot under the dragged card, if any.
    public var hoveredSlot: Int? {
        guard let session else { return nil }
        return slot(at: session.location)
    }

    public func setFrame(_ frame: CGRect, forSlot index: Int) {
        slotFrames[index] = frame
    }

    public func setFrame(_ frame: CGRect, forTrayCard move: MoveID) {
        trayCardFrames[move] = frame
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

    /// Starts the tapped tray card flying to the counts it was added to: one count, or both of a
    /// long card's pair (F20). It lands on their frames joined and shrunk by `cardInset` on every
    /// side, where the wagon draws its card. Returns `nil`, and nothing flies, when the tray card's
    /// or a count's place on screen isn't known yet. A new flight replaces one still in the air;
    /// that card simply shows in its wagon.
    @discardableResult
    public func startFlight(move: MoveID, toCounts counts: Range<Int>, cardInset: CGFloat) -> Flight? {
        let countFrames = counts.compactMap { slotFrames[$0] }
        guard let start = trayCardFrames[move], let first = countFrames.first, countFrames.count == counts.count else {
            return nil
        }
        let wagonFrame = countFrames.dropFirst().reduce(first) { $0.union($1) }
        flightsStarted += 1
        let flight = Flight(
            id: flightsStarted,
            move: move,
            slot: counts.lowerBound,
            start: start,
            destination: wagonFrame.insetBy(dx: cardInset, dy: cardInset)
        )
        self.flight = flight
        return flight
    }

    /// Ends a flight when it lands. A flight that was already replaced is ignored.
    public func land(_ flight: Flight) {
        guard self.flight?.id == flight.id else { return }
        self.flight = nil
    }

    /// Whether a card is still on its way to this slot, so the slot holds back its card.
    public func isFlying(toSlot index: Int) -> Bool {
        flight?.slot == index
    }

    public func isDragging(fromSlot index: Int) -> Bool {
        session?.origin == .slot(index)
    }

    private func slot(at location: CGPoint) -> Int? {
        slotFrames.first { $0.value.contains(location) }?.key
    }
}
