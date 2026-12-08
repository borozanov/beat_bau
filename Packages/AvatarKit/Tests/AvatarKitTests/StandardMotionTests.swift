import Testing
@testable import AvatarKit

/// The calm-for-children rules of the standard dance style (I-016).
struct StandardMotionTests {
    /// The most any joint may swing between the off-beat and the beat: one clear action per
    /// beat, not a full swing every half-beat.
    private static let maxJointTravel = 90.0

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
}
