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
}
