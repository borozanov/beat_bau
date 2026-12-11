import Testing
@testable import AvatarKit

/// The dino's motion set (F14): the standard moves as everyone dances them, plus its roar.
struct DinoMotionTests {
    private static func roar() throws -> MoveAnimation {
        try #require(MotionSet.dino.animation(for: .roar))
    }

    @Test func test_dinoMotion_whenStandardMove_matchesStandardMotion() {
        // Arrange
        let standard = MotionSet.standard.animations

        // Act
        let dinoStandard = MotionSet.dino.animations.filter { standard[$0.key] != nil }

        // Assert
        #expect(dinoStandard == standard)
    }

    /// A roar is a stamp, like the stomp it falls back to: it finishes in its own count (I-027).
    @Test func test_roar_whenDanced_isAStamp() throws {
        // Arrange / Act
        let roar = try Self.roar()

        // Assert
        #expect(roar.style == .stamp)
    }

    /// The same calm-for-children rule as the standard moves (I-016): one clear action per beat.
    @Test func test_roar_whenGoingFromOffBeatToBeat_noJointSwingsMoreThanMax() throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let travel = StandardMotionTests.largestJointTravel(roar)

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    /// The next count is danced on the other side (F1): the other foot stamps, still calmly.
    @Test func test_roar_whenSwitchingSidesIntoTheNextBeat_noJointSwingsMoreThanMax() throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let travel = StandardMotionTests.largestJointTravel(from: roar.offBeat, to: roar.onBeat.mirrored())

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    /// Ready to stamp: one foot comes up on the beat, as high as a stomp's.
    @Test func test_roar_whenOnTheBeat_liftsOneFootClearOfTheGround() throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let legs = HumanoidSkeleton(pose: roar.onBeat)
        let footLift = abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y)

        // Assert
        #expect(footLift >= StandardMotionTests.minimumStompFootLift)
    }

    /// The stamp: on the off-beat both feet are down, one stepped forward and one behind, before
    /// the next count starts.
    @Test func test_roar_whenOnTheOffBeat_bothFeetAreOnTheGround() throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let legs = HumanoidSkeleton(pose: roar.offBeat)

        // Assert: neither foot is lifted (a hair's difference from the stride is fine).
        #expect(abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y) < StandardMotionTests.groundedFootTolerance && roar.offBeat.lift == 0)
    }

    /// Seen from the side, the roar is a stomping stride: the foot lifted on the beat stamps down
    /// a step ahead, and the other is behind.
    @Test func test_roar_whenOnTheOffBeat_stampsTheLiftedFootAhead() throws {
        // Arrange
        let roar = try Self.roar()
        let lifted = HumanoidSkeleton(pose: roar.onBeat)
        let liftsRightFoot = lifted.rightLeg.tip.y < lifted.leftLeg.tip.y

        // Act
        let legs = HumanoidSkeleton(pose: roar.offBeat)
        let front = liftsRightFoot ? legs.rightLeg : legs.leftLeg
        let back = liftsRightFoot ? legs.leftLeg : legs.rightLeg

        // Assert: depth is how far in front of the body's plane a point is.
        #expect(front.tipDepth > 0 && back.tipDepth < 0)
    }

    /// Dino hands: on the beat the arms are tucked up in front of the chest, T-rex style, the
    /// hands above the elbows, ready for the "rawr".
    @Test func test_roar_whenOnTheBeat_tucksItsDinoHandsUpInFront() throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let arms = HumanoidSkeleton(pose: roar.onBeat)

        // Assert: y grows downwards; depth is in front of the body.
        for arm in [arms.leftArm, arms.rightArm] {
            #expect(arm.tip.y < arm.joint.y && arm.tipDepth > 0)
        }
    }

    /// "Rawr!" with the stamp: both clawed hands thrust forward, about level with the shoulders.
    @Test func test_roar_whenOnTheOffBeat_thrustsItsClawsForward() throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let arms = HumanoidSkeleton(pose: roar.offBeat)

        // Assert
        for arm in [arms.leftArm, arms.rightArm] {
            #expect(arm.tipDepth > arm.jointDepth && arm.jointDepth > 0)
            #expect(abs(arm.tip.y - arm.root.y) < HumanoidSkeleton.Proportion.armSegment / 2)
        }
    }

    /// Turned to the side like the robot dance, but not all the way, so its face stays in view.
    @Test(arguments: [true, false])
    func test_roar_onEitherKeyframe_turnsToTheSideAndKeepsItsFaceInView(isOffBeat: Bool) throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let turn = Turn(spin: (isOffBeat ? roar.offBeat : roar.onBeat).spin)

        // Assert
        #expect(turn.faceWidth < 1 && turn.faceWidth > 0)
    }

    @Test(arguments: [true, false])
    func test_roar_onEitherKeyframe_armsReachForward(isOffBeat: Bool) throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let pose = isOffBeat ? roar.offBeat : roar.onBeat

        // Assert: more forward than out to the side.
        #expect(pose.leftArm.forward > 45 && pose.rightArm.forward > 45)
    }

    /// Switching sides every count (F1) swaps the stride but keeps the way the dino faces.
    @Test func test_roar_whenMirrored_keepsFacingTheSameWay() throws {
        // Arrange
        let roar = try Self.roar()

        // Act
        let mirrored = roar.onBeat.mirrored()

        // Assert
        #expect(mirrored.spin == roar.onBeat.spin)
    }

    @Test func test_roar_whenDanced_hasNoSwirl() throws {
        // Arrange / Act
        let roar = try Self.roar()

        // Assert
        #expect(roar.offBeat.swirl == 0 && roar.onBeat.swirl == 0)
    }

    /// Any other dancer stamps instead: the roar's fallback is the stomp.
    @Test func test_pose_whenAnotherAvatarDancesRoar_dancesTheStomp() throws {
        // Arrange
        let performer = Performer(catalog: .standard)
        let dog = try #require(AvatarCatalog.definition(for: .dog))
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))
        let cue = StageCue.dance(DanceBeat(move: .roar, beat: 0, isOffBeat: false, beatDuration: .milliseconds(600)))

        // Act
        let pose = performer.pose(for: cue, by: dog)

        // Assert
        #expect(pose == stomp.onBeat)
    }
}
