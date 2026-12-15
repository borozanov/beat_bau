import Testing
@testable import AvatarKit

/// The calm-for-children rules of the standard dance style (I-016).
struct StandardMotionTests {
    /// The most any joint may swing between the off-beat and the beat: one clear action per
    /// beat, not a full swing every half-beat. The clap's forearm needs the most (120°: hands
    /// open, then together); the old clap swung 170°.
    static let maxJointTravel = 120.0

    private static let coreMoves: [MoveID] = [.clap, .jump, .spin, .stomp, .wave, .sway, .stepTouch, .shake]

    /// How high a stomp lifts its foot on the beat, in figure units (the figure is 1 tall):
    /// high enough to read as a stomp from across the room.

    /// Both feet down: a hair's difference between them is fine.
    static let groundedFootTolerance = 0.005
    static let minimumStompFootLift = 0.07

    /// How far a sway leans its upper body on the beat, in degrees (I-033).
    static let minimumSwayLean = 18.0

    static func largestJointTravel(_ animation: MoveAnimation) -> Double {
        largestJointTravel(from: animation.offBeat, to: animation.onBeat)
    }

    static func largestJointTravel(from: Pose, to: Pose) -> Double {
        let limbs = [
            (from.leftArm, to.leftArm),
            (from.rightArm, to.rightArm),
            (from.leftLeg, to.leftLeg),
            (from.rightLeg, to.rightLeg),
        ]
        return limbs.flatMap { from, to in
            [abs(to.upper - from.upper), abs(to.lower - from.lower), abs(to.forward - from.forward)]
        }.max() ?? 0
    }

    @Test(arguments: coreMoves)
    func test_standardMove_whenGoingFromOffBeatToBeat_noJointSwingsMoreThanMax(move: MoveID) throws {
        // Arrange
        let animation = try #require(MotionSet.standard.animation(for: move))

        // Act
        let travel = Self.largestJointTravel(animation)

        // Assert
        #expect(travel <= Self.maxJointTravel)
    }

    /// The same move on the next count is danced on the other side (F1): from one beat's off-beat
    /// into the next beat's mirrored pose is as calm as the move itself.
    @Test(arguments: coreMoves)
    func test_standardMove_whenSwitchingSidesIntoTheNextBeat_noJointSwingsMoreThanMax(move: MoveID) throws {
        // Arrange
        let animation = try #require(MotionSet.standard.animation(for: move))

        // Act
        let travel = Self.largestJointTravel(from: animation.offBeat, to: animation.onBeat.mirrored())

        // Assert
        #expect(travel <= Self.maxJointTravel)
    }

    /// The long moves with a second count of their own (F20).
    private static let secondCountMoves: [MoveID] = [.jump, .spin]

    /// A long move's second count is as calm as any move, inside the count and coming from the
    /// first count, which is danced on the same side (F20).
    @Test(arguments: secondCountMoves)
    func test_standardSecondCount_whenComingFromTheFirstCount_noJointSwingsMoreThanMax(move: MoveID) throws {
        // Arrange
        let first = try #require(MotionSet.standard.animation(for: move, countInMove: 0))
        let second = try #require(MotionSet.standard.animation(for: move, countInMove: 1))

        // Act
        let travel = max(
            Self.largestJointTravel(from: first.offBeat, to: second.onBeat),
            Self.largestJointTravel(second)
        )

        // Assert
        #expect(travel <= Self.maxJointTravel)
    }

    /// The long spin turns once over its two counts, a quarter turn per keyframe (F20).
    @Test func test_standardSpin_overItsTwoCounts_turnsAQuarterTurnPerKeyframe() throws {
        // Arrange
        let first = try #require(MotionSet.standard.animation(for: .spin, countInMove: 0))
        let second = try #require(MotionSet.standard.animation(for: .spin, countInMove: 1))

        // Act
        let turns = [first.onBeat, first.offBeat, second.onBeat, second.offBeat].map(\.spin)

        // Assert
        #expect(turns == [90, 180, 270, 360])
    }

    /// The long jump lands on its second count and stands on both feet before the next card.
    @Test func test_standardJumpLanding_whenOnTheOffBeat_standsOnBothFeet() throws {
        // Arrange
        let landing = try #require(MotionSet.standard.animation(for: .jump, countInMove: 1))

        // Act
        let legs = HumanoidSkeleton(pose: landing.offBeat)

        // Assert
        #expect(abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y) < Self.groundedFootTolerance && landing.onBeat.lift == 0)
    }

    /// The wave and the shake repeat their animation on their second count: no second count.
    @Test(arguments: [MoveID.wave, .shake])
    func test_standardSecondCount_whenMoveRepeats_isTheFirstCount(move: MoveID) throws {
        // Arrange / Act
        let first = MotionSet.standard.animation(for: move, countInMove: 0)
        let second = MotionSet.standard.animation(for: move, countInMove: 1)

        // Assert
        #expect(second == first)
    }

    /// A stomp finishes in its own count (I-027): the foot comes up on the beat and stamps down
    /// on the off-beat, so it reads next to any move, not only next to another stomp.
    @Test func test_standardStomp_whenDanced_isAStamp() throws {
        // Arrange / Act
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))

        // Assert
        #expect(stomp.style == .stamp)
    }

    @Test func test_standardStomp_whenOnTheBeat_liftsOneFootClearOfTheGround() throws {
        // Arrange
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))

        // Act
        let legs = HumanoidSkeleton(pose: stomp.onBeat)
        let footLift = abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y)

        // Assert
        #expect(footLift >= Self.minimumStompFootLift)
    }

    /// The stamp has landed before the next count starts, whatever that count is.
    @Test func test_standardStomp_whenOnTheOffBeat_bothFeetAreDown() throws {
        // Arrange
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))

        // Act
        let legs = HumanoidSkeleton(pose: stomp.offBeat)

        // Assert
        #expect(abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y) < Self.groundedFootTolerance && stomp.offBeat.lift == 0)
    }

    /// The body leans over the foot that was lifted on the beat as it stamps down.
    @Test func test_standardStomp_whenOnTheOffBeat_leansOverTheFootThatStamped() throws {
        // Arrange
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))
        let legs = HumanoidSkeleton(pose: stomp.onBeat)
        let liftsLeftFoot = legs.leftLeg.tip.y < legs.rightLeg.tip.y

        // Act
        let stampTilt = stomp.offBeat.tilt

        // Assert: a positive tilt leans towards the character's left.
        #expect((stampTilt > 0) == liftsLeftFoot)
    }

    /// The sway reads as a lean to the side from across the room (I-033: 10° hardly showed).
    @Test func test_standardSway_whenOnTheBeat_leansClearlyToTheSide() throws {
        // Arrange
        let sway = try #require(MotionSet.standard.animation(for: .sway))

        // Act
        let lean = abs(sway.onBeat.tilt)

        // Assert
        #expect(lean >= Self.minimumSwayLean)
    }

    /// The hips follow the lean: the body shifts the same way the upper body leans.
    @Test func test_standardSway_whenOnTheBeat_shiftsTowardsTheLean() throws {
        // Arrange
        let sway = try #require(MotionSet.standard.animation(for: .sway))

        // Act
        let pose = sway.onBeat

        // Assert
        #expect(pose.sway != 0 && (pose.sway > 0) == (pose.tilt > 0))
    }

    @Test func test_standardJump_whenOnTheOffBeat_isOnTheGround() throws {
        // Arrange / Act
        let jump = try #require(MotionSet.standard.animation(for: .jump))

        // Assert
        #expect(jump.offBeat.lift == 0)
    }

    @Test func test_standardClap_whenOnTheOffBeat_handsAreApartAndAboveTheElbows() throws {
        // Arrange
        let clap = try #require(MotionSet.standard.animation(for: .clap))

        // Act
        let arm = HumanoidSkeleton(pose: clap.offBeat).leftArm

        // Assert: open hands sit out past the elbow, not folded back over the shoulder.
        #expect(arm.tip.x > arm.joint.x && arm.tip.y < arm.joint.y)
    }

    @Test func test_standardSpin_onBothKeyframes_swirlsFully() throws {
        // Arrange / Act
        let spin = try #require(MotionSet.standard.animation(for: .spin))

        // Assert
        #expect(spin.onBeat.swirl == 1 && spin.offBeat.swirl == 1)
    }

    @Test(arguments: coreMoves.filter { $0 != .spin })
    func test_standardMove_whenNotASpin_hasNoSwirl(move: MoveID) throws {
        // Arrange / Act
        let animation = try #require(MotionSet.standard.animation(for: move))

        // Assert
        #expect(animation.onBeat.swirl == 0 && animation.offBeat.swirl == 0)
    }
}
