import Testing
@testable import AvatarKit

struct PoseTests {
    private let lopsided = Pose(
        leftArm: Limb(upper: 150, lower: 20),
        rightArm: Limb(upper: 10, lower: 5),
        leftLeg: Limb(upper: 40, lower: -60),
        rightLeg: Limb(upper: 8, lower: 0),
        tilt: 6,
        sway: 0.05,
        lift: 0.1,
        spin: 90
    )

    @Test func test_mirrored_whenArmsDiffer_swapsArms() {
        // Arrange / Act
        let mirrored = lopsided.mirrored()

        // Assert
        #expect(mirrored.rightArm == lopsided.leftArm)
    }

    @Test func test_mirrored_whenLegsDiffer_swapsLegs() {
        // Arrange / Act
        let mirrored = lopsided.mirrored()

        // Assert
        #expect(mirrored.rightLeg == lopsided.leftLeg)
    }

    @Test func test_mirrored_whenLeaning_flipsTilt() {
        // Arrange / Act
        let mirrored = lopsided.mirrored()

        // Assert
        #expect(mirrored.tilt == -6)
    }

    /// The other side of a move is danced facing the same way: a dancer turned to the side stays
    /// turned, and only its limbs and lean swap (F13).
    @Test func test_mirrored_whenTurnedToTheSide_keepsFacingTheSameWay() {
        // Arrange / Act
        let mirrored = lopsided.mirrored()

        // Assert
        #expect(mirrored.spin == 90)
    }

    @Test func test_mirrored_whenArmReachesForward_keepsTheReachOnTheOtherArm() {
        // Arrange
        let reaching = Pose(leftArm: Limb(upper: 90, lower: 90, forward: 90))

        // Act
        let mirrored = reaching.mirrored()

        // Assert
        #expect(mirrored.rightArm.forward == 90)
    }

    @Test func test_scaled_whenHalfwayBetweenSidewaysAndForward_reachesHalfwayForward() {
        // Arrange
        let start = Pose(leftArm: Limb(upper: 90, lower: 0, forward: 0))
        let end = Pose(leftArm: Limb(upper: 90, lower: 0, forward: 90))

        // Act
        let midpoint = start + (end - start).scaled(by: 0.5)

        // Assert
        #expect(abs(midpoint.leftArm.forward - 45) < 1e-9)
    }

    @Test func test_mirrored_whenLifted_keepsLift() {
        // Arrange / Act
        let mirrored = lopsided.mirrored()

        // Assert
        #expect(mirrored.lift == 0.1)
    }

    @Test func test_mirrored_whenAppliedTwice_returnsOriginalPose() {
        // Arrange / Act
        let twice = lopsided.mirrored().mirrored()

        // Assert
        #expect(twice == lopsided)
    }

    @Test func test_scaled_whenHalfwayBetweenTwoPoses_interpolatesLinearly() {
        // Arrange
        let start = Pose(lift: 0)
        let end = Pose(lift: 0.2)

        // Act
        let midpoint = start + (end - start).scaled(by: 0.5)

        // Assert
        #expect(abs(midpoint.lift - 0.1) < 1e-9)
    }

    // MARK: - shortestTurn

    @Test func test_shortestTurn_whenHalfATurnAhead_turnsForward() {
        // Arrange / Act
        let pose = Pose(spin: 180).shortestTurn(after: 0)

        // Assert
        #expect(pose.spin == 180)
    }

    @Test func test_shortestTurn_whenHalfATurnBehind_stillTurnsForward() {
        // Arrange / Act
        let pose = Pose(spin: 0).shortestTurn(after: 180)

        // Assert: the spin move goes half a turn each half-beat, always the same way.
        #expect(pose.spin == 360)
    }

    @Test func test_shortestTurn_whenTargetIsJustBehind_turnsBackTheShortWay() {
        // Arrange / Act
        let pose = Pose(spin: 0).shortestTurn(after: 60)

        // Assert: a dancer turned to the side turns back to the front, not all the way round.
        #expect(pose.spin == 0)
    }

    @Test func test_shortestTurn_whenTargetIsJustAhead_turnsForwardTheShortWay() {
        // Arrange / Act
        let pose = Pose(spin: 60).shortestTurn(after: 360)

        // Assert
        #expect(pose.spin == 420)
    }

    @Test func test_shortestTurn_whenTargetIsSameAngle_doesNotTurn() {
        // Arrange / Act
        let pose = Pose(spin: 0).shortestTurn(after: 720)

        // Assert
        #expect(pose.spin == 720)
    }

    @Test func test_shortestTurn_whenTargetIsMoreThanAFullTurnAhead_turnsLessThanAFullTurn() {
        // Arrange / Act
        let pose = Pose(spin: 900).shortestTurn(after: 0)

        // Assert
        #expect(pose.spin == 180)
    }

    @Test func test_shortestTurn_whenSpinChanges_keepsTheRestOfThePose() {
        // Arrange / Act
        let pose = lopsided.shortestTurn(after: 300)

        // Assert
        #expect(pose.leftArm == lopsided.leftArm && pose.tilt == lopsided.tilt && pose.lift == lopsided.lift)
    }

    // MARK: - swirl

    @Test func test_mirrored_whenSwirling_keepsTheSwirl() {
        // Arrange / Act
        let mirrored = Pose(swirl: 0.7).mirrored()

        // Assert
        #expect(mirrored.swirl == 0.7)
    }

    @Test func test_scaled_whenHalfwayIntoASpin_swirlsHalfAsMuch() {
        // Arrange
        let start = Pose(swirl: 0)
        let end = Pose(swirl: 1)

        // Act
        let midpoint = start + (end - start).scaled(by: 0.5)

        // Assert
        #expect(abs(midpoint.swirl - 0.5) < 1e-9)
    }
}
