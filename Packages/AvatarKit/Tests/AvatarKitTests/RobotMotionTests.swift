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

    /// Turned most of the way to the side (F13), but not all the way: its screen face stays in view.
    @Test(arguments: [true, false])
    func test_robotDance_onEitherKeyframe_turnsToTheSideAndKeepsItsFaceInView(isOffBeat: Bool) throws {
        // Arrange
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let turn = Turn(spin: (isOffBeat ? robotDance.offBeat : robotDance.onBeat).spin)

        // Assert
        #expect(turn.faceWidth < 1 && turn.faceWidth > 0)
    }

    /// Turned to the side, the screen face slides to the front of the head, the screen's left (I-020).
    /// The near arm is drawn in front of the head, so when its forearm is raised the hand must
    /// rise on the other side of the head's middle, beside the face, not over it.
    @Test func test_robotDance_whenTheNearForearmIsRaised_theHandRisesBesideTheFace() throws {
        // Arrange
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))
        let turn = Turn(spin: robotDance.onBeat.spin)
        let skeleton = HumanoidSkeleton(pose: robotDance.onBeat).turned(by: turn)
        let nearArm = skeleton.leftArm
        try #require(turn.isArmInFront(side: 1) && nearArm.tip.y < nearArm.joint.y)

        // Act
        let handFromHeadMiddle = (nearArm.tip.x - skeleton.head.x) * turn.bodyScale

        // Assert
        #expect(handFromHeadMiddle >= 0)
    }

    @Test(arguments: [true, false])
    func test_robotDance_onEitherKeyframe_armsReachForward(isOffBeat: Bool) throws {
        // Arrange
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let pose = isOffBeat ? robotDance.offBeat : robotDance.onBeat

        // Assert: more forward than out to the side.
        #expect(pose.leftArm.forward > 45 && pose.rightArm.forward > 45)
    }

    @Test func test_robotDance_whenDanced_hasNoSwirl() throws {
        // Arrange / Act
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Assert
        #expect(robotDance.onBeat.swirl == 0 && robotDance.offBeat.swirl == 0)
    }
}
