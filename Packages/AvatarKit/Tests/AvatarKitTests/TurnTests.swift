import Foundation
import Testing
@testable import AvatarKit

/// The 2.5D turn: the body keeps its depth, the limbs close in, the far arm goes behind (I-018).
struct TurnTests {
    private static let tolerance = 1e-9

    @Test func test_bodyScale_whenFacingTheViewer_isFullWidth() {
        // Arrange / Act
        let scale = Turn(spin: 0).bodyScale

        // Assert
        #expect(abs(scale - 1) < Self.tolerance)
    }

    @Test func test_bodyScale_whenSideOn_neverGetsThinnerThanMinimum() {
        // Arrange / Act
        let scale = Turn(spin: 90).bodyScale

        // Assert
        #expect(abs(scale - Turn.minimumBodyWidth) < Self.tolerance)
    }

    @Test func test_bodyScale_whenFacingAway_isMirrored() {
        // Arrange / Act
        let scale = Turn(spin: 180).bodyScale

        // Assert
        #expect(abs(scale + 1) < Self.tolerance)
    }

    @Test(arguments: [0.0, 30, 60, 90, 120, 150, 180, 270, 540])
    func test_limbSpread_atAnyAngle_placesJointsWhereARealTurnWould(spin: Double) {
        // Arrange
        let turn = Turn(spin: spin)

        // Act
        let projected = turn.limbSpread * turn.bodyScale

        // Assert: on screen a joint sits at x·cos(spin), whatever the body's own width.
        #expect(abs(projected - cos(spin * .pi / 180)) < Self.tolerance)
    }

    @Test func test_isArmInFront_whenFacingTheViewer_bothArmsAreInFront() {
        // Arrange
        let turn = Turn(spin: 0)

        // Act / Assert
        #expect(turn.isArmInFront(side: 1) && turn.isArmInFront(side: -1))
    }

    @Test func test_isArmInFront_whenFacingAway_bothArmsAreBehind() {
        // Arrange
        let turn = Turn(spin: 180)

        // Act / Assert
        #expect(!turn.isArmInFront(side: 1) && !turn.isArmInFront(side: -1))
    }

    @Test func test_isArmInFront_whenSideOn_onlyTheNearArmIsInFront() {
        // Arrange
        let turn = Turn(spin: 90)

        // Act / Assert
        #expect(turn.isArmInFront(side: 1) && !turn.isArmInFront(side: -1))
    }

    @Test func test_arms_whenSideOn_splitsTheArmsBetweenFrontAndBack() {
        // Arrange
        let skeleton = HumanoidSkeleton(pose: .neutral)
        let turn = Turn(spin: 90)

        // Act
        let front = turn.arms(of: skeleton, inFront: true)
        let behind = turn.arms(of: skeleton, inFront: false)

        // Assert
        #expect(front == [skeleton.leftArm] && behind == [skeleton.rightArm])
    }

    @Test(arguments: [0.0, 30, 60, 90, 120, 150, 180, 270, 540])
    func test_depthShift_atAnyAngle_movesForwardPointsWhereARealTurnWould(spin: Double) {
        // Arrange
        let turn = Turn(spin: spin)

        // Act
        let projected = turn.depthShift * turn.bodyScale

        // Assert: on screen a point in front of the body sits at -depth·sin(spin), like the face.
        #expect(abs(projected + sin(spin * .pi / 180)) < Self.tolerance)
    }

    // MARK: - The head (I-020)

    @Test func test_faceShift_whenFacingTheViewer_keepsTheFaceCentred() {
        // Arrange / Act
        let shift = Turn(spin: 0).faceShift(radius: 0.1)

        // Assert
        #expect(abs(shift) < Self.tolerance)
    }

    @Test func test_faceShift_whenTurningLeftSideForward_slidesTheFaceToTheOtherSide() {
        // Arrange / Act
        let shift = Turn(spin: 30).faceShift(radius: 0.1)

        // Assert: the left arm comes forward, so the face moves away from it, by r·sin 30°.
        #expect(abs(shift + 0.05) < Self.tolerance)
    }

    @Test(arguments: [0.0, 45, 89])
    func test_faceWidth_whileFacingTheViewer_narrowsWithTheTurn(spin: Double) {
        // Arrange / Act
        let width = Turn(spin: spin).faceWidth

        // Assert
        #expect(abs(width - cos(spin * .pi / 180)) < Self.tolerance)
    }

    @Test func test_faceWidth_whenFacingAway_isZero() {
        // Arrange / Act
        let width = Turn(spin: 135).faceWidth

        // Assert
        #expect(width == 0)
    }

    @Test func test_headSideScale_whenSideOn_isTinyButNeverZero() {
        // Arrange / Act
        let scale = Turn(spin: 90).headSideScale

        // Assert
        #expect(scale > 0 && scale < 0.01)
    }

    @Test func test_headSideScale_whenFacingAway_swapsTheSides() {
        // Arrange / Act
        let scale = Turn(spin: 180).headSideScale

        // Assert
        #expect(abs(scale + 1) < Self.tolerance)
    }

    @Test(arguments: [0.0, 180])
    func test_isInFront_whenLevelWithTheFaceAndNotTurned_keepsBothSidesInFront(spin: Double) {
        // Arrange
        let turn = Turn(spin: spin)

        // Act / Assert: sin 180° is 1e-16, not 0; neither side may drop behind because of it.
        #expect(turn.isInFront(side: 1, depth: 0) && turn.isInFront(side: -1, depth: 0))
    }

    @Test func test_isInFront_whenBehindTheFaceAndFacingTheViewer_isBehind() {
        // Arrange
        let turn = Turn(spin: 0)

        // Act / Assert
        #expect(!turn.isInFront(side: 1, depth: -0.3) && !turn.isInFront(side: -1, depth: -0.3))
    }

    @Test func test_isInFront_whenSideOn_onlyTheNearSideIsInFront() {
        // Arrange
        let turn = Turn(spin: 90)

        // Act / Assert
        #expect(turn.isInFront(side: 1, depth: -0.3) && !turn.isInFront(side: -1, depth: -0.3))
    }
}
