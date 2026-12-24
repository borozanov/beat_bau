import Testing
@testable import AvatarKit

/// The gingerbread man's motion set (F25): the standard moves as everyone dances them, plus his
/// Cookie Hop, a long card that must pass F1's checks for a move (docs/ROADMAP.md §3.3): stiff as a
/// biscuit, the whole of him tips over one straight leg with a little hop, then over the other.
struct GingerbreadMotionTests {
    /// How far he tips on the beat, at least, in degrees: enough to read from across the room.
    private static let minimumTip = 12.0
    /// How high the hop goes, at most, as a fraction of the figure height: a little hop, well
    /// under the jump's.
    private static let maximumHop = 0.08
    private static let angleTolerance = 1e-9

    /// Both counts of the card, in order.
    private static let counts = [0, 1]
    /// Every keyframe of the card: its count, and whether it is the off-beat.
    private static let keyframes = [(0, false), (0, true), (1, false), (1, true)]

    private static func cookieHop(count: Int = 0) throws -> MoveAnimation {
        try #require(MotionSet.gingerbread.animation(for: .cookieHop, countInMove: count))
    }

    private static func pose(count: Int, isOffBeat: Bool) throws -> Pose {
        let hop = try cookieHop(count: count)
        return isOffBeat ? hop.offBeat : hop.onBeat
    }

    private static func cue(count: Int) -> StageCue {
        .dance(DanceBeat(
            move: .cookieHop, beat: count, isOffBeat: false, beatDuration: .milliseconds(600),
            countInMove: count, moveLength: .two
        ))
    }

    @Test func test_gingerbreadMotion_whenStandardMove_matchesStandardMotion() {
        // Arrange
        let standard = MotionSet.standard.animations

        // Act
        let own = MotionSet.gingerbread.animations.filter { standard[$0.key] != nil }

        // Assert
        #expect(own == standard)
    }

    /// The jump still lands and the spin still turns all the way round (F20).
    @Test func test_gingerbreadMotion_whenStandardLongMove_keepsItsSecondCount() {
        // Arrange
        let standard = MotionSet.standard.secondCounts

        // Act
        let own = MotionSet.gingerbread.secondCounts.filter { standard[$0.key] != nil }

        // Assert
        #expect(own == standard)
    }

    // MARK: - Stiff as a biscuit

    @Test(arguments: keyframes)
    func test_cookieHop_onEveryKeyframe_keepsElbowsAndKneesStraight(count: Int, isOffBeat: Bool) throws {
        // Arrange
        let pose = try Self.pose(count: count, isOffBeat: isOffBeat)

        // Act
        let bends = [pose.leftArm, pose.rightArm, pose.leftLeg, pose.rightLeg].map(\.lower)

        // Assert
        #expect(bends.allSatisfy { $0 == 0 })
    }

    /// The arms stick straight out from the body, a shape no other card has on the beat.
    @Test(arguments: keyframes)
    func test_cookieHop_onEveryKeyframe_holdsTheArmsStraightOut(count: Int, isOffBeat: Bool) throws {
        // Arrange / Act
        let pose = try Self.pose(count: count, isOffBeat: isOffBeat)

        // Assert
        #expect(pose.leftArm.upper == 90 && pose.rightArm.upper == 90)
    }

    /// He tips in one piece, like a biscuit cut from a tin: the legs turn with the body, so their
    /// middle line stays in line with it and they stay as far apart as when he stands.
    @Test(arguments: counts)
    func test_cookieHop_whenTipping_turnsLegsAndBodyAsOnePiece(count: Int) throws {
        // Arrange
        let standing = try Self.pose(count: count, isOffBeat: true)

        // Act
        let tipped = try Self.pose(count: count, isOffBeat: false)
        let legsTurn = (tipped.rightLeg.upper - tipped.leftLeg.upper) / 2
        let spread = tipped.rightLeg.upper + tipped.leftLeg.upper
        let standingSpread = standing.rightLeg.upper + standing.leftLeg.upper

        // Assert
        #expect(abs(legsTurn - tipped.tilt) < Self.angleTolerance && abs(spread - standingSpread) < Self.angleTolerance)
    }

    // MARK: - The hop

    @Test(arguments: counts)
    func test_cookieHop_whenOnTheBeat_tipsFarEnoughToRead(count: Int) throws {
        // Arrange / Act
        let tipped = try Self.pose(count: count, isOffBeat: false)

        // Assert
        #expect(abs(tipped.tilt) >= Self.minimumTip)
    }

    @Test(arguments: counts)
    func test_cookieHop_whenOnTheBeat_hopsALittle(count: Int) throws {
        // Arrange / Act
        let tipped = try Self.pose(count: count, isOffBeat: false)

        // Assert
        #expect(tipped.lift > 0 && tipped.lift <= Self.maximumHop)
    }

    /// The lifted foot stays lower than a stomp's, so the two cards look different on the beat.
    @Test func test_cookieHop_whenOnTheBeat_liftsTheFootLowerThanAStomp() throws {
        // Arrange
        let legs = HumanoidSkeleton(pose: try Self.pose(count: 0, isOffBeat: false))

        // Act
        let lift = abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y)

        // Assert
        #expect(lift < StandardMotionTests.minimumStompFootLift)
    }

    /// The card's second count tips the other way: over one foot, then over the other.
    @Test func test_cookieHop_whenSecondCount_tipsTheOtherWay() throws {
        // Arrange
        let first = try Self.pose(count: 0, isOffBeat: false)

        // Act
        let second = try Self.pose(count: 1, isOffBeat: false)

        // Assert
        #expect(second == first.mirrored())
    }

    /// Between two hops he stands upright with both feet down, so the next card starts from the ground.
    @Test(arguments: counts)
    func test_cookieHop_whenOnTheOffBeat_standsUprightOnBothFeet(count: Int) throws {
        // Arrange
        let standing = try Self.pose(count: count, isOffBeat: true)
        let legs = HumanoidSkeleton(pose: standing)

        // Act
        let footLift = abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y)

        // Assert
        #expect(footLift < StandardMotionTests.groundedFootTolerance
            && standing.lift == 0 && standing.tilt == 0 && standing.sway == 0)
    }

    // MARK: - Calm and in view

    /// The same calm-for-children rule as the standard moves (I-016), from every keyframe into the
    /// next: through the card's two counts, and into another Cookie Hop danced on the other side (F1).
    @Test func test_cookieHop_whenDancedTwiceInARow_noJointSwingsMoreThanMax() throws {
        // Arrange
        let card = try Self.keyframesInDanceOrder()
        let twoCards = card + card.map { $0.mirrored() }

        // Act
        let travel = zip(twoCards, twoCards.dropFirst()).map(StandardMotionTests.largestJointTravel(from:to:)).max() ?? 0

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    /// It reads from the front (ROADMAP §3.3): he faces the viewer throughout, without a swirl.
    @Test(arguments: keyframes)
    func test_cookieHop_onEveryKeyframe_facesTheViewerWithoutASwirl(count: Int, isOffBeat: Bool) throws {
        // Arrange / Act
        let pose = try Self.pose(count: count, isOffBeat: isOffBeat)

        // Assert
        #expect(pose.spin == 0 && pose.swirl == 0)
    }

    // MARK: - Who dances it

    @Test(arguments: counts)
    func test_pose_whenGingerbreadManDancesCookieHop_dancesHisOwn(count: Int) throws {
        // Arrange
        let performer = Performer(catalog: .standard)
        let own = try Self.pose(count: count, isOffBeat: false)

        // Act
        let pose = performer.pose(for: Self.cue(count: count), by: .gingerbread)

        // Assert
        #expect(pose == own)
    }

    /// Every other dancer jumps instead, and lands on the second count (F20).
    @Test(arguments: AvatarCatalog.definitions.map(\.id).filter { $0 != .gingerbread }, counts)
    func test_pose_whenAnotherAvatarDancesCookieHop_dancesTheJump(avatar: AvatarID, count: Int) throws {
        // Arrange
        let performer = Performer(catalog: .standard)
        let dancer = try #require(AvatarCatalog.definition(for: avatar))
        let jump = try #require(MotionSet.standard.animation(for: .jump, countInMove: count))

        // Act
        let pose = performer.pose(for: Self.cue(count: count), by: dancer)

        // Assert
        #expect(pose == jump.onBeat)
    }

    // MARK: - Helpers

    private static func keyframesInDanceOrder() throws -> [Pose] {
        try keyframes.map { try pose(count: $0.0, isOffBeat: $0.1) }
    }
}
