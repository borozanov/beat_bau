import Testing
@testable import AvatarKit

struct PerformerTests {
    private static let dino = AvatarID(rawValue: "dino")
    private static let roar = MoveID(rawValue: "dinoRoar")

    private static let clapAnimation = MoveAnimation(offBeat: Pose(tilt: 1), onBeat: Pose(tilt: 2), style: .accent)
    private static let roarAnimation = MoveAnimation(offBeat: Pose(tilt: 3), onBeat: Pose(tilt: 4, spin: 90), style: .flowing)

    private static let catalog = MoveCatalog(moves: [
        MoveInfo(id: .clap, emoji: "x", label: "x", tint: .gray, owner: nil, fallback: nil),
        MoveInfo(id: roar, emoji: "x", label: "x", tint: .gray, owner: dino, fallback: .clap),
    ])
    private static let plainSkin = Skin(id: SkinID(rawValue: "plain"), label: "x", primary: .gray, secondary: .gray, ink: .black)
    private static let dinoDancer = AvatarDefinition(
        id: dino,
        label: "x",
        figure: .bau,
        motion: MotionSet(animations: [.clap: clapAnimation, roar: roarAnimation]),
        defaultSkin: plainSkin,
        otherSkins: []
    )
    private static let otherDancer = AvatarDefinition(
        id: AvatarID(rawValue: "otherDancer"),
        label: "x",
        figure: .bau,
        motion: MotionSet(animations: [.clap: clapAnimation]),
        defaultSkin: plainSkin,
        otherSkins: []
    )

    private let performer = Performer(catalog: Self.catalog)

    private static func dance(_ move: MoveID?, isOffBeat: Bool = false, beat: Int = 0) -> StageCue {
        .dance(DanceBeat(move: move, beat: beat, isOffBeat: isOffBeat, beatDuration: .milliseconds(600)))
    }

    @Test func test_pose_whenIdle_returnsNeutral() {
        // Arrange / Act
        let pose = performer.pose(for: .idle, by: Self.dinoDancer)

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenCountingIn_returnsNeutral() {
        // Arrange
        let cue = StageCue.countIn(beat: 2, beatDuration: .milliseconds(600))

        // Act
        let pose = performer.pose(for: cue, by: Self.dinoDancer)

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenOnTheBeat_returnsOnBeatPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(.clap), by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.onBeat)
    }

    @Test func test_pose_whenOnTheOffBeat_returnsOffBeatPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(.clap, isOffBeat: true), by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.offBeat)
    }

    @Test func test_pose_whenCountIsEmpty_returnsNeutral() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(nil), by: Self.dinoDancer)

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenMoveIsUnknown_returnsNeutral() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(MoveID(rawValue: "moonwalk")), by: Self.dinoDancer)

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenDancerOwnsSpecialMove_returnsSpecialPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(Self.roar), by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.roarAnimation.onBeat)
    }

    @Test func test_pose_whenSpecialMoveBelongsToOtherAvatar_returnsFallbackPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(Self.roar), by: Self.otherDancer)

        // Assert
        #expect(pose == Self.clapAnimation.onBeat)
    }

    // MARK: - Transition timing

    @Test func test_transition_whenDancing_lastsHalfABeat() {
        // Arrange / Act
        let transition = performer.transition(for: Self.dance(.clap), by: Self.dinoDancer)

        // Assert
        #expect(transition.duration == .milliseconds(300))
    }

    @Test func test_transition_whenAccentMoveOnTheBeat_easesOut() {
        // Arrange / Act
        let transition = performer.transition(for: Self.dance(.clap), by: Self.dinoDancer)

        // Assert
        #expect(transition.curve == .easeOut)
    }

    @Test func test_transition_whenAccentMoveOnTheOffBeat_easesInAndOut() {
        // Arrange / Act
        let transition = performer.transition(for: Self.dance(.clap, isOffBeat: true), by: Self.dinoDancer)

        // Assert
        #expect(transition.curve == .easeInOut)
    }

    @Test func test_transition_whenFlowingMoveOnTheBeat_easesInAndOut() {
        // Arrange / Act
        let transition = performer.transition(for: Self.dance(Self.roar), by: Self.dinoDancer)

        // Assert
        #expect(transition.curve == .easeInOut)
    }

    @Test func test_transition_whenCountingIn_lastsHalfABeat() {
        // Arrange
        let cue = StageCue.countIn(beat: 1, beatDuration: .milliseconds(500))

        // Act
        let transition = performer.transition(for: cue, by: Self.dinoDancer)

        // Assert
        #expect(transition.duration == .milliseconds(250))
    }

    @Test func test_transition_whenIdle_usesIdleDuration() {
        // Arrange / Act
        let transition = performer.transition(for: .idle, by: Self.dinoDancer)

        // Assert
        #expect(transition.duration == Performer.idleDuration)
    }

    // MARK: - The robot dance (the standard catalog and the shipped dancers)

    @Test func test_pose_whenRobotDancesRobotDance_returnsItsOwnPose() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let pose = standard.pose(for: Self.dance(.robotDance), by: .robot)

        // Assert
        #expect(pose == robotDance.onBeat)
    }

    @Test func test_pose_whenAnotherDancerHasRobotDance_returnsShakePose() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let shake = try #require(MotionSet.standard.animation(for: .shake))

        // Act
        let pose = standard.pose(for: Self.dance(.robotDance), by: .bau)

        // Assert
        #expect(pose == shake.onBeat)
    }

    @Test func test_transition_whenMechanicalMoveOnTheBeat_snapsLinearlyInHalfTheHalfBeat() {
        // Arrange
        let standard = Performer(catalog: .standard)

        // Act
        let transition = standard.transition(for: Self.dance(.robotDance), by: .robot)

        // Assert
        #expect(transition.curve == .linear && transition.duration == .milliseconds(150))
    }

    @Test func test_transition_whenMechanicalMoveOnTheOffBeat_snapsLinearlyToOffBeatPose() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let transition = standard.transition(for: Self.dance(.robotDance, isOffBeat: true), by: .robot)

        // Assert
        #expect(transition == PoseTransition(pose: robotDance.offBeat, curve: .linear, duration: .milliseconds(150)))
    }

    /// Another dancer dances the fallback in the fallback's own style, not the robot's.
    @Test func test_transition_whenAnotherDancerHasRobotDance_usesShakeStyle() {
        // Arrange
        let standard = Performer(catalog: .standard)

        // Act
        let transition = standard.transition(for: Self.dance(.robotDance), by: .girl)

        // Assert
        #expect(transition.curve == .easeOut && transition.duration == .milliseconds(300))
    }

    // MARK: - A stamp finishes in its own count (I-027)

    @Test func test_transition_whenStampOnTheBeat_liftsEasingOutOverTheHalfBeat() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))

        // Act
        let transition = standard.transition(for: Self.dance(.stomp), by: .girl)

        // Assert
        #expect(transition == PoseTransition(pose: stomp.onBeat, curve: .easeOut, duration: .milliseconds(300)))
    }

    /// The foot comes down fast in the first half of the off-beat and the body holds still for the
    /// rest, so the stomp has landed a quarter of a beat before the next count.
    @Test func test_transition_whenStampOnTheOffBeat_stampsEasingInInHalfTheHalfBeat() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))

        // Act
        let transition = standard.transition(for: Self.dance(.stomp, isOffBeat: true), by: .girl)

        // Assert
        #expect(transition == PoseTransition(pose: stomp.offBeat, curve: .easeIn, duration: .milliseconds(150)))
    }

    @Test func test_transition_whenStampOnTheOffBeatOfAnOddBeat_stampsTheOtherFoot() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let stomp = try #require(MotionSet.standard.animation(for: .stomp))

        // Act
        let transition = standard.transition(for: Self.dance(.stomp, isOffBeat: true, beat: 1), by: .girl)

        // Assert
        #expect(transition.pose == stomp.offBeat.mirrored())
    }

    /// Another dancer's roar is the stomp, danced as a stamp too.
    @Test func test_transition_whenAnotherDancerHasRoarOnTheOffBeat_stampsLikeTheStomp() throws {
        // Arrange
        let standard = Performer(catalog: .standard)

        // Act
        let transition = standard.transition(for: Self.dance(.roar, isOffBeat: true), by: .girl)

        // Assert
        #expect(transition.curve == .easeIn && transition.duration == .milliseconds(150))
    }

    // MARK: - Switching sides every beat (F1)

    @Test func test_pose_whenOnAnOddBeat_returnsMirroredOnBeatPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(.clap, beat: 1), by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.onBeat.mirrored())
    }

    @Test func test_pose_whenOnTheOffBeatOfAnOddBeat_returnsMirroredOffBeatPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(.clap, isOffBeat: true, beat: 1), by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.offBeat.mirrored())
    }

    @Test func test_pose_whenOnALaterEvenBeat_returnsPoseAsAuthored() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(.clap, beat: 6), by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.onBeat)
    }

    // MARK: - Long moves switch sides once per move (F20)

    private static func long(beat: Int, countInMove: Int, isOffBeat: Bool = false) -> StageCue {
        .dance(DanceBeat(
            move: .clap,
            beat: beat,
            isOffBeat: isOffBeat,
            beatDuration: .milliseconds(600),
            countInMove: countInMove,
            moveLength: .two
        ))
    }

    @Test func test_pose_whenSecondCountOfFirstLongMove_staysOnTheAuthoredSide() {
        // Arrange: counts 1–2, after the four-beat count-in.
        let secondCount = Self.long(beat: 5, countInMove: 1)

        // Act
        let pose = performer.pose(for: secondCount, by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.onBeat)
    }

    @Test func test_pose_whenFirstCountOfTheNextLongMove_switchesSides() {
        // Arrange: counts 3–4, right after a long move on 1–2.
        let firstCount = Self.long(beat: 6, countInMove: 0)

        // Act
        let pose = performer.pose(for: firstCount, by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.onBeat.mirrored())
    }

    @Test func test_pose_whenSecondCountOfTheNextLongMove_staysOnItsOtherSide() {
        // Arrange
        let secondCount = Self.long(beat: 7, countInMove: 1, isOffBeat: true)

        // Act
        let pose = performer.pose(for: secondCount, by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.clapAnimation.offBeat.mirrored())
    }

    @Test func test_moveNumber_whenOneCountMove_isTheBeat() {
        // Arrange
        let beat = DanceBeat(move: .clap, beat: 7, isOffBeat: false, beatDuration: .milliseconds(600))

        // Act / Assert
        #expect(beat.moveNumber == 7)
    }

    @Test func test_moveNumber_whenSecondCountOfLongMove_countsPairs() {
        // Arrange
        let beat = DanceBeat(
            move: .clap, beat: 7, isOffBeat: false, beatDuration: .milliseconds(600), countInMove: 1, moveLength: .two
        )

        // Act / Assert
        #expect(beat.moveNumber == 3)
    }

    @Test func test_pose_whenCountIsEmptyOnAnOddBeat_returnsNeutral() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(nil, beat: 3), by: Self.dinoDancer)

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenFallbackOnAnOddBeat_returnsMirroredFallbackPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(Self.roar, beat: 1), by: Self.otherDancer)

        // Assert
        #expect(pose == Self.clapAnimation.onBeat.mirrored())
    }

    @Test func test_transition_whenMechanicalMoveOnAnOddBeat_snapsToMirroredPose() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let transition = standard.transition(for: Self.dance(.robotDance, beat: 1), by: .robot)

        // Assert
        #expect(transition == PoseTransition(pose: robotDance.onBeat.mirrored(), curve: .linear, duration: .milliseconds(150)))
    }

    /// The robot dances its own move turned to the side; the other side swaps its arms but it
    /// keeps facing the same way, so it doesn't swing round every beat (F13).
    @Test func test_pose_whenRobotDanceOnAnOddBeat_keepsFacingTheSameWay() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let robotDance = try #require(MotionSet.robot.animation(for: .robotDance))

        // Act
        let pose = standard.pose(for: Self.dance(.robotDance, beat: 1), by: .robot)

        // Assert
        #expect(pose.spin == robotDance.onBeat.spin)
    }

    /// A move that is the same on both sides looks the same on every beat.
    @Test(arguments: [MoveID.clap, .jump])
    func test_pose_whenSymmetricStandardMoveOnAnOddBeat_returnsPoseAsAuthored(move: MoveID) throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let animation = try #require(MotionSet.standard.animation(for: move))

        // Act
        let pose = standard.pose(for: Self.dance(move, beat: 1), by: .bau)

        // Assert
        #expect(pose == animation.onBeat)
    }

    /// A long card's cue (F20): `move` on its `countInMove`, from the beat the card started on.
    private static func longCard(_ move: MoveID, beat: Int, countInMove: Int, isOffBeat: Bool = false) -> StageCue {
        .dance(DanceBeat(
            move: move,
            beat: beat,
            isOffBeat: isOffBeat,
            beatDuration: .milliseconds(600),
            countInMove: countInMove,
            moveLength: .two
        ))
    }

    /// Two long spins in a row, on both sides, still turn forward: a quarter turn every half-beat,
    /// one full turn per card (`shortestTurn` sends a quarter turn forward).
    @Test func test_transition_whenTwoLongSpinsAreDanced_keepsTurningForwardAQuarterTurn() {
        // Arrange
        let standard = Performer(catalog: .standard)
        let cues = (0..<4).flatMap { beat in
            [false, true].map { isOffBeat in
                Self.longCard(.spin, beat: beat, countInMove: beat % 2, isOffBeat: isOffBeat)
            }
        }

        // Act
        var spin = 0.0
        var turns: [Double] = []
        for cue in cues {
            let next = standard.pose(for: cue, by: .bau).shortestTurn(after: spin).spin
            turns.append(next - spin)
            spin = next
        }

        // Assert
        #expect(turns == Array(repeating: 90, count: 8))
    }

    /// The jump's second count is its landing, not a second jump (F20).
    @Test func test_pose_whenSecondCountOfLongJump_landsOnTheGround() throws {
        // Arrange
        let standard = Performer(catalog: .standard)
        let landing = try #require(MotionSet.standard.animation(for: .jump, countInMove: 1))

        // Act
        let pose = standard.pose(for: Self.longCard(.jump, beat: 1, countInMove: 1), by: .bau)

        // Assert
        #expect(pose == landing.onBeat && pose.lift == 0)
    }

    /// A long move without a second count of its own dances its first one again (the wave).
    @Test func test_pose_whenLongMoveHasNoSecondCount_dancesTheFirstCountAgain() {
        // Arrange: the test dancer's motion set has no second counts.
        let first = performer.pose(for: Self.long(beat: 0, countInMove: 0), by: Self.dinoDancer)

        // Act
        let second = performer.pose(for: Self.long(beat: 1, countInMove: 1), by: Self.dinoDancer)

        // Assert
        #expect(second == first)
    }

    /// The robot, the dino and the penguin add their own moves to the standard set and keep its
    /// second counts.
    @Test(arguments: [MotionSet.robot, MotionSet.dino, MotionSet.penguin].map(\.secondCounts.keys).map(Set.init))
    func test_adding_whenAvatarAddsItsOwnMove_keepsTheStandardSecondCounts(keys: Set<MoveID>) {
        // Arrange / Act
        let standardKeys = Set(MotionSet.standard.secondCounts.keys)

        // Assert
        #expect(keys == standardKeys)
    }
}
