import Testing
@testable import AvatarKit

/// The calm-for-children rules of the standard dance style (I-016).
struct StandardMotionTests {
    /// The most any joint may swing between the off-beat and the beat: one clear action per
    /// beat, not a full swing every half-beat. The clap's forearm needs the most (120°: hands
    /// open, then together); the old clap swung 170°.
    private static let maxJointTravel = 120.0

    private static let coreMoves: [MoveID] = [.clap, .jump, .spin, .stomp, .wave, .sway, .stepTouch, .shake]

    private static func largestJointTravel(_ animation: MoveAnimation) -> Double {
        let limbs = [
            (animation.offBeat.leftArm, animation.onBeat.leftArm),
            (animation.offBeat.rightArm, animation.onBeat.rightArm),
            (animation.offBeat.leftLeg, animation.onBeat.leftLeg),
            (animation.offBeat.rightLeg, animation.onBeat.rightLeg),
        ]
        return limbs.flatMap { from, to in [abs(to.upper - from.upper), abs(to.lower - from.lower)] }.max() ?? 0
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
