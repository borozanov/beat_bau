import AvatarKit
import CoreGraphics
import Testing
@testable import BeatBauCore

@MainActor
struct CardDragStateTests {
    private static let slotFrame = CGRect(x: 0, y: 0, width: 60, height: 60)
    private static let insideSlot = CGPoint(x: 30, y: 30)
    private static let outsideSlot = CGPoint(x: 300, y: 300)

    private func dragging(_ move: MoveID, from origin: DragOrigin) -> CardDragState {
        let state = CardDragState()
        state.setFrame(Self.slotFrame, forSlot: 2)
        state.update(move: move, origin: origin, location: Self.outsideSlot)
        return state
    }

    @Test func test_cancel_whenThatCardIsBeingDragged_endsSession() {
        // Arrange
        let state = dragging(.clap, from: .tray)

        // Act
        state.cancel(move: .clap, origin: .tray)

        // Assert
        #expect(state.session == nil)
    }

    @Test func test_cancel_whenAnotherTrayCardIsBeingDragged_keepsItsSession() {
        // Arrange
        let state = dragging(.jump, from: .tray)

        // Act
        state.cancel(move: .clap, origin: .tray)

        // Assert
        #expect(state.session?.move == .jump)
    }

    @Test func test_cancel_whenSameCardIsDraggedFromAnotherPlace_keepsItsSession() {
        // Arrange
        let state = dragging(.clap, from: .slot(4))

        // Act
        state.cancel(move: .clap, origin: .tray)

        // Assert
        #expect(state.session?.origin == .slot(4))
    }

    @Test func test_cancel_whenNothingIsDragged_leavesNoSession() {
        // Arrange
        let state = CardDragState()

        // Act
        state.cancel(move: .clap, origin: .tray)

        // Assert
        #expect(state.session == nil)
    }

    @Test func test_finish_afterCancel_stillReturnsSlotUnderFinger() {
        // Arrange: SwiftUI may reset the gesture state (cancel) before calling onEnded (finish).
        let state = dragging(.clap, from: .tray)
        state.cancel(move: .clap, origin: .tray)

        // Act
        let target = state.finish(at: Self.insideSlot)

        // Assert
        #expect(target == 2)
    }

    @Test func test_hoveredSlot_afterCancel_isNil() {
        // Arrange
        let state = CardDragState()
        state.setFrame(Self.slotFrame, forSlot: 2)
        state.update(move: .clap, origin: .tray, location: Self.insideSlot)

        // Act
        state.cancel(move: .clap, origin: .tray)

        // Assert
        #expect(state.hoveredSlot == nil)
    }

    // MARK: - Flights (F8: a tapped card flies to its count; I-021: frame to frame)

    private static let trayCardFrame = CGRect(x: 100, y: 400, width: 80, height: 90)
    private static let cardInset: CGFloat = 5

    private func withFrames() -> CardDragState {
        let state = CardDragState()
        state.setFrame(Self.slotFrame, forSlot: 2)
        state.setFrame(Self.trayCardFrame, forTrayCard: .clap)
        state.setFrame(Self.trayCardFrame.offsetBy(dx: 90, dy: 0), forTrayCard: .jump)
        return state
    }

    @Test func test_startFlight_whenFramesAreKnown_startsOverTappedTrayCard() throws {
        // Arrange
        let state = withFrames()

        // Act
        let flight = try #require(state.startFlight(move: .clap, toCounts: 2..<3, cardInset: Self.cardInset))

        // Assert
        #expect(flight.start == Self.trayCardFrame)
    }

    @Test func test_startFlight_whenFramesAreKnown_landsWhereSlotDrawsItsCard() throws {
        // Arrange
        let state = withFrames()

        // Act
        let flight = try #require(state.startFlight(move: .clap, toCounts: 2..<3, cardInset: Self.cardInset))

        // Assert
        #expect(flight.destination == CGRect(x: 5, y: 5, width: 50, height: 50))
    }

    @Test func test_startFlight_whenSlotFrameIsUnknown_doesNotFly() {
        // Arrange
        let state = withFrames()

        // Act
        state.startFlight(move: .clap, toCounts: 5..<6, cardInset: Self.cardInset)

        // Assert
        #expect(state.flight == nil)
    }

    @Test func test_startFlight_whenLongCard_landsOnBothCountsJoined() throws {
        // Arrange: count 4 sits right of count 3 with a 10 pt gap (F20).
        let state = withFrames()
        state.setFrame(Self.slotFrame.offsetBy(dx: 70, dy: 0), forSlot: 3)

        // Act
        let flight = try #require(state.startFlight(move: .clap, toCounts: 2..<4, cardInset: Self.cardInset))

        // Assert
        #expect(flight.destination == CGRect(x: 5, y: 5, width: 120, height: 50))
    }

    @Test func test_startFlight_whenOneCountOfALongCardIsUnknown_doesNotFly() {
        // Arrange
        let state = withFrames()

        // Act
        state.startFlight(move: .clap, toCounts: 2..<4, cardInset: Self.cardInset)

        // Assert
        #expect(state.flight == nil)
    }

    @Test func test_startFlight_whenTrayCardFrameIsUnknown_doesNotFly() {
        // Arrange
        let state = withFrames()

        // Act
        state.startFlight(move: .stomp, toCounts: 2..<3, cardInset: Self.cardInset)

        // Assert
        #expect(state.flight == nil)
    }

    @Test func test_isFlying_whileCardIsOnItsWay_isTrueForThatSlot() {
        // Arrange
        let state = withFrames()

        // Act
        state.startFlight(move: .clap, toCounts: 2..<3, cardInset: Self.cardInset)

        // Assert
        #expect(state.isFlying(toSlot: 2))
    }

    @Test func test_land_whenFlightIsCurrent_endsIt() throws {
        // Arrange
        let state = withFrames()
        let flight = try #require(state.startFlight(move: .clap, toCounts: 2..<3, cardInset: Self.cardInset))

        // Act
        state.land(flight)

        // Assert
        #expect(state.flight == nil)
    }

    @Test func test_land_whenFlightWasReplaced_keepsNewFlight() throws {
        // Arrange
        let state = withFrames()
        state.setFrame(Self.slotFrame.offsetBy(dx: 70, dy: 0), forSlot: 3)
        let first = try #require(state.startFlight(move: .clap, toCounts: 2..<3, cardInset: Self.cardInset))
        state.startFlight(move: .jump, toCounts: 3..<4, cardInset: Self.cardInset)

        // Act
        state.land(first)

        // Assert
        #expect(state.flight?.slot == 3)
    }
}
