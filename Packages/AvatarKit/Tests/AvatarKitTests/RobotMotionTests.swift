import Testing
@testable import AvatarKit

/// The robot's motion set: the standard moves as everyone dances them, plus its robot dance.
struct RobotMotionTests {
    @Test func test_robotMotion_whenStandardMove_matchesStandardMotion() {
        // Arrange
        let standard = MotionSet.standard.animations

        // Act
        let robotStandard = MotionSet.robot.animations.filter { standard[$0.key] != nil }

        // Assert
        #expect(robotStandard == standard)
    }

    @Test func test_robotDance_whenDanced_isMechanical() throws {
        // Arrange / Act
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Assert
        #expect(robotDance.style == .mechanical)
    }

    /// The same calm-for-children rule as the standard moves (I-016): one clear action per beat.
    @Test func test_robotDance_whenGoingFromOffBeatToBeat_noJointSwingsMoreThanMax() throws {
        // Arrange
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let travel = StandardMotionTests.largestJointTravel(robotDance)

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    /// The next count is danced on the other side (F1): the arms swap, still calmly.
    @Test func test_robotDance_whenSwitchingSidesIntoTheNextBeat_noJointSwingsMoreThanMax() throws {
        // Arrange
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let travel = StandardMotionTests.largestJointTravel(from: robotDance.offBeat, to: robotDance.onBeat.mirrored())

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    @Test func test_robotDance_whenDanced_hasNoSwirl() throws {
        // Arrange / Act
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Assert
        #expect(robotDance.onBeat.swirl == 0 && robotDance.offBeat.swirl == 0)
    }
}
