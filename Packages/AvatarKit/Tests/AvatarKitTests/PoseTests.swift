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

    // MARK: - continuingSpin

    @Test func test_continuingSpin_whenTargetIsAhead_turnsForwardToIt() {
        // Arrange / Act
        let pose = Pose(spin: 180).continuingSpin(after: 0)

        // Assert
        #expect(pose.spin == 180)
    }

    @Test func test_continuingSpin_whenTargetIsBehind_wrapsForwardInsteadOfUnwinding() {
        // Arrange / Act
        let pose = Pose(spin: 0).continuingSpin(after: 180)

        // Assert
        #expect(pose.spin == 360)
    }

    @Test func test_continuingSpin_whenTargetIsSameAngle_doesNotTurn() {
        // Arrange / Act
        let pose = Pose(spin: 0).continuingSpin(after: 720)

        // Assert
        #expect(pose.spin == 720)
    }

    @Test func test_continuingSpin_whenTargetIsMoreThanAFullTurnAhead_turnsLessThanAFullTurn() {
        // Arrange / Act
        let pose = Pose(spin: 900).continuingSpin(after: 0)

        // Assert
        #expect(pose.spin == 180)
    }

    @Test func test_continuingSpin_whenSpinChanges_keepsTheRestOfThePose() {
        // Arrange / Act
        let pose = lopsided.continuingSpin(after: 300)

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
