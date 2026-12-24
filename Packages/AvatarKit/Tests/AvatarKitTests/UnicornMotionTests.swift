import Testing
@testable import AvatarKit

/// The unicorn's motion set (F16): the standard moves as everyone dances them, plus its gallop, a
/// long card that must pass F1's checks for a move (docs/ROADMAP.md §3.3): a pony prancing, one knee
/// high and its front hooves hanging down, then the other knee.
struct UnicornMotionTests {
    /// How high the skip goes, at least and at most, as a fraction of the figure height: clearly off
    /// the ground, but under the jump's.
    private static let minimumSkip = 0.05
    private static let maximumSkip = 0.12
    /// How far below its elbow a hanging hoof is, at least, in figure units: most of the forearm.
    private static let minimumDrop = 0.1

    /// Both counts of the card, in order.
    private static let counts = [0, 1]
    /// Every keyframe of the card: its count, and whether it is the off-beat.
    private static let keyframes = [(0, false), (0, true), (1, false), (1, true)]

    private static func pose(count: Int, isOffBeat: Bool) throws -> Pose {
        let gallop = try #require(MotionSet.unicorn.animation(for: .gallop, countInMove: count))
        return isOffBeat ? gallop.offBeat : gallop.onBeat
    }

    private static func cue(count: Int) -> StageCue {
        .dance(DanceBeat(
            move: .gallop, beat: count, isOffBeat: false, beatDuration: .milliseconds(600),
            countInMove: count, moveLength: .two
        ))
    }

    @Test func test_unicornMotion_whenStandardMove_matchesStandardMotion() {
        // Arrange
        let standard = MotionSet.standard.animations

        // Act
        let own = MotionSet.unicorn.animations.filter { standard[$0.key] != nil }

        // Assert
        #expect(own == standard)
    }

    /// The jump still lands and the spin still turns all the way round (F20).
    @Test func test_unicornMotion_whenStandardLongMove_keepsItsSecondCount() {
        // Arrange
        let standard = MotionSet.standard.secondCounts

        // Act
        let own = MotionSet.unicorn.secondCounts.filter { standard[$0.key] != nil }

        // Assert
        #expect(own == standard)
    }

    // MARK: - A pony prancing

    /// No other card lets its hands hang from raised elbows on the beat.
    @Test(arguments: counts)
    func test_gallop_whenOnTheBeat_letsBothFrontHoovesHang(count: Int) throws {
        // Arrange
        let skeleton = HumanoidSkeleton(pose: try Self.pose(count: count, isOffBeat: false))

        // Act
        let drops = [skeleton.leftArm, skeleton.rightArm].map { $0.tip.y - $0.joint.y }

        // Assert
        #expect(drops.allSatisfy { $0 >= Self.minimumDrop })
    }

    /// The stomp lifts a knee too, but on the other foot and with its fists up: its hands are above
    /// its elbows, the gallop's below them.
    @Test func test_gallop_whenOnTheBeat_holdsItsHandsUnlikeTheStomps() throws {
        // Arrange
        let stomp = HumanoidSkeleton(pose: try #require(MotionSet.standard.animation(for: .stomp)).onBeat)

        // Act
        let gallop = HumanoidSkeleton(pose: try Self.pose(count: 0, isOffBeat: false))

        // Assert
        #expect(stomp.leftArm.tip.y < stomp.leftArm.joint.y && gallop.leftArm.tip.y > gallop.leftArm.joint.y)
    }

    @Test(arguments: counts)
    func test_gallop_whenOnTheBeat_skipsOffTheGroundLowerThanTheJump(count: Int) throws {
        // Arrange / Act
        let skip = try Self.pose(count: count, isOffBeat: false)

        // Assert
        #expect(skip.lift >= Self.minimumSkip && skip.lift <= Self.maximumSkip)
    }

    /// One knee comes up at least as high as a stomp's, so the skip reads from across the room.
    @Test(arguments: counts)
    func test_gallop_whenOnTheBeat_liftsOneFootAsHighAsAStomp(count: Int) throws {
        // Arrange
        let legs = HumanoidSkeleton(pose: try Self.pose(count: count, isOffBeat: false))

        // Act
        let lift = abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y)

        // Assert
        #expect(lift >= StandardMotionTests.minimumStompFootLift)
    }

    /// The card's second count is the same skip with the other knee.
    @Test func test_gallop_whenSecondCount_liftsTheOtherKnee() throws {
        // Arrange
        let first = try Self.pose(count: 0, isOffBeat: false)

        // Act
        let second = try Self.pose(count: 1, isOffBeat: false)

        // Assert
        #expect(second == first.mirrored())
    }

    /// Between two skips it lands with both feet down, so the next card starts from the ground.
    @Test(arguments: counts)
    func test_gallop_whenOnTheOffBeat_landsOnBothFeet(count: Int) throws {
        // Arrange
        let landing = try Self.pose(count: count, isOffBeat: true)
        let legs = HumanoidSkeleton(pose: landing)

        // Act
        let footLift = abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y)

        // Assert
        #expect(footLift < StandardMotionTests.groundedFootTolerance && landing.lift == 0)
    }

    // MARK: - Calm and in view

    /// The same calm-for-children rule as the standard moves (I-016), from every keyframe into the
    /// next: through the card's two counts, and into another gallop danced on the other side (F1).
    @Test func test_gallop_whenDancedTwiceInARow_noJointSwingsMoreThanMax() throws {
        // Arrange
        let card = try Self.keyframes.map { try Self.pose(count: $0.0, isOffBeat: $0.1) }
        let twoCards = card + card.map { $0.mirrored() }

        // Act
        let travel = zip(twoCards, twoCards.dropFirst()).map(StandardMotionTests.largestJointTravel(from:to:)).max() ?? 0

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    /// It reads from the front (ROADMAP §3.3): it faces the viewer throughout, without a swirl.
    @Test(arguments: keyframes)
    func test_gallop_onEveryKeyframe_facesTheViewerWithoutASwirl(count: Int, isOffBeat: Bool) throws {
        // Arrange / Act
        let pose = try Self.pose(count: count, isOffBeat: isOffBeat)

        // Assert
        #expect(pose.spin == 0 && pose.swirl == 0)
    }

    // MARK: - Who dances it

    @Test(arguments: counts)
    func test_pose_whenUnicornDancesGallop_dancesItsOwn(count: Int) throws {
        // Arrange
        let performer = Performer(catalog: .standard)
        let own = try Self.pose(count: count, isOffBeat: false)

        // Act
        let pose = performer.pose(for: Self.cue(count: count), by: .unicorn)

        // Assert
        #expect(pose == own)
    }

    /// Every other dancer jumps instead, and lands on the second count (F20).
    @Test(arguments: AvatarCatalog.definitions.map(\.id).filter { $0 != .unicorn }, counts)
    func test_pose_whenAnotherAvatarDancesGallop_dancesTheJump(avatar: AvatarID, count: Int) throws {
        // Arrange
        let performer = Performer(catalog: .standard)
        let dancer = try #require(AvatarCatalog.definition(for: avatar))
        let jump = try #require(MotionSet.standard.animation(for: .jump, countInMove: count))

        // Act
        let pose = performer.pose(for: Self.cue(count: count), by: dancer)

        // Assert
        #expect(pose == jump.onBeat)
    }
}
