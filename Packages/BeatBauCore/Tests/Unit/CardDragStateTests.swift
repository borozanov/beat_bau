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

    // MARK: - Flights (F8: a tapped card flies to its count)

    private static let tapLocation = CGPoint(x: 100, y: 400)

    private func withSlotFrame() -> CardDragState {
        let state = CardDragState()
        state.setFrame(Self.slotFrame, forSlot: 2)
        return state
    }

    @Test func test_startFlight_whenSlotFrameIsKnown_fliesToSlotCentre() throws {
        // Arrange
        let state = withSlotFrame()

        // Act
        let flight = try #require(state.startFlight(move: .clap, from: Self.tapLocation, toSlot: 2))

        // Assert
        #expect(flight.destination == CGPoint(x: 30, y: 30))
    }

    @Test func test_startFlight_whenSlotFrameIsUnknown_doesNotFly() {
        // Arrange
        let state = withSlotFrame()

        // Act
        state.startFlight(move: .clap, from: Self.tapLocation, toSlot: 5)

        // Assert
        #expect(state.flight == nil)
    }

    @Test func test_isFlying_whileCardIsOnItsWay_isTrueForThatSlot() {
        // Arrange
        let state = withSlotFrame()

        // Act
        state.startFlight(move: .clap, from: Self.tapLocation, toSlot: 2)

        // Assert
        #expect(state.isFlying(toSlot: 2))
    }

    @Test func test_land_whenFlightIsCurrent_endsIt() throws {
        // Arrange
        let state = withSlotFrame()
        let flight = try #require(state.startFlight(move: .clap, from: Self.tapLocation, toSlot: 2))

        // Act
        state.land(flight)

        // Assert
        #expect(state.flight == nil)
    }

    @Test func test_land_whenFlightWasReplaced_keepsNewFlight() throws {
        // Arrange
        let state = withSlotFrame()
        state.setFrame(Self.slotFrame.offsetBy(dx: 70, dy: 0), forSlot: 3)
        let first = try #require(state.startFlight(move: .clap, from: Self.tapLocation, toSlot: 2))
        state.startFlight(move: .jump, from: Self.tapLocation, toSlot: 3)

        // Act
        state.land(first)

        // Assert
        #expect(state.flight?.slot == 3)
    }
}
