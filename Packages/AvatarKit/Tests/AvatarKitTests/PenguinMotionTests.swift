import Testing
@testable import AvatarKit

/// The penguin's motion set (F15): the standard moves as everyone dances them, plus its waddle,
/// which must pass F1's checks for a move (docs/ROADMAP.md §3.3) and flicks a flipper out on
/// every step (I-039).
struct PenguinMotionTests {
    /// How high the waddle lifts a foot on the beat, at least, in figure units: enough to see it
    /// rock onto the other foot.
    static let minimumWaddleFootLift = 0.03

    private static func waddle() throws -> MoveAnimation {
        try #require(MotionSet.penguin.animation(for: .waddle))
    }

    private static func cue(_ move: MoveID) -> StageCue {
        .dance(DanceBeat(move: move, beat: 0, isOffBeat: false, beatDuration: .milliseconds(600)))
    }

    /// How far one foot is above the other, in figure units.
    private static func footLift(_ pose: Pose) -> Double {
        let legs = HumanoidSkeleton(pose: pose)
        return abs(legs.leftLeg.tip.y - legs.rightLeg.tip.y)
    }

    @Test func test_penguinMotion_whenStandardMove_matchesStandardMotion() {
        // Arrange
        let standard = MotionSet.standard.animations

        // Act
        let penguinStandard = MotionSet.penguin.animations.filter { standard[$0.key] != nil }

        // Assert
        #expect(penguinStandard == standard)
    }

    /// A continuous rock, like the sway it falls back to.
    @Test func test_waddle_whenDanced_isFlowing() throws {
        // Arrange / Act
        let waddle = try Self.waddle()

        // Assert
        #expect(waddle.style == .flowing)
    }

    /// The same calm-for-children rule as the standard moves (I-016): one clear action per beat.
    @Test func test_waddle_whenGoingFromOffBeatToBeat_noJointSwingsMoreThanMax() throws {
        // Arrange
        let waddle = try Self.waddle()

        // Act
        let travel = StandardMotionTests.largestJointTravel(waddle)

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    /// The next count is danced on the other side (F1): it rocks onto the other foot, still calmly.
    @Test func test_waddle_whenSwitchingSidesIntoTheNextBeat_noJointSwingsMoreThanMax() throws {
        // Arrange
        let waddle = try Self.waddle()

        // Act
        let travel = StandardMotionTests.largestJointTravel(from: waddle.offBeat, to: waddle.onBeat.mirrored())

        // Assert
        #expect(travel <= StandardMotionTests.maxJointTravel)
    }

    @Test func test_waddle_whenOnTheBeat_liftsOneFootClearOfTheGround() throws {
        // Arrange
        let waddle = try Self.waddle()

        // Act
        let lift = Self.footLift(waddle.onBeat)

        // Assert
        #expect(lift >= Self.minimumWaddleFootLift)
    }

    /// A little rock, not a stamp: the foot stays lower than a stomp lifts it, so the two cards
    /// look different on the beat.
    @Test func test_waddle_whenOnTheBeat_liftsTheFootLowerThanAStomp() throws {
        // Arrange
        let waddle = try Self.waddle()

        // Act
        let lift = Self.footLift(waddle.onBeat)

        // Assert
        #expect(lift < StandardMotionTests.minimumStompFootLift)
    }

    /// It rocks over the foot it stands on: the lean and the shift go towards the lower foot.
    @Test func test_waddle_whenOnTheBeat_leansOverTheStandingFoot() throws {
        // Arrange
        let waddle = try Self.waddle()
        let legs = HumanoidSkeleton(pose: waddle.onBeat)

        // Act: the standing foot is the lower one (y grows downwards); its side of the middle.
        let standing = legs.leftLeg.tip.y > legs.rightLeg.tip.y ? legs.leftLeg : legs.rightLeg
        let standingSide = standing.tip.x - legs.hip.x

        // Assert: positive tilt and sway lean towards the screen's right, like a positive x.
        #expect(standingSide * waddle.onBeat.tilt > 0 && standingSide * waddle.onBeat.sway > 0)
    }

    /// Between two rocks both feet are down, so the next card starts from the ground.
    @Test func test_waddle_whenOnTheOffBeat_standsOnBothFeet() throws {
        // Arrange
        let waddle = try Self.waddle()

        // Act
        let lift = Self.footLift(waddle.offBeat)

        // Assert
        #expect(lift < StandardMotionTests.groundedFootTolerance && waddle.offBeat.lift == 0)
    }

    @Test func test_waddle_whenOnTheOffBeat_standsUpright() throws {
        // Arrange / Act
        let waddle = try Self.waddle()

        // Assert
        #expect(waddle.offBeat.tilt == 0 && waddle.offBeat.sway == 0)
    }

    /// Stiff flippers: straight on and off the beat; they turn at the shoulder only.
    @Test func test_waddle_whenDanced_keepsItsFlippersStraight() throws {
        // Arrange
        let waddle = try Self.waddle()

        // Act
        let arms = [waddle.onBeat.leftArm, waddle.onBeat.rightArm, waddle.offBeat.leftArm, waddle.offBeat.rightArm]

        // Assert
        #expect(arms.allSatisfy { $0.lower == 0 })
    }

    /// On the beat the flipper on the lifted foot's side flicks out, as if balancing (I-039): its
    /// tip is higher than the other flipper's.
    @Test func test_waddle_whenOnTheBeat_flicksTheFlipperOnTheLiftedFootsSide() throws {
        // Arrange
        let waddle = try Self.waddle()
        let body = HumanoidSkeleton(pose: waddle.onBeat)

        // Act: the lifted foot is the higher one (y grows downwards); the arms on its side and the other.
        let liftedOnLeft = body.leftLeg.tip.y < body.rightLeg.tip.y
        let flicked = liftedOnLeft ? body.leftArm : body.rightArm
        let other = liftedOnLeft ? body.rightArm : body.leftArm

        // Assert
        #expect(flicked.tip.y < other.tip.y)
    }

    /// Between two steps both flippers are tucked the same at its sides, so each step's flick
    /// starts from the same place, on either side.
    @Test func test_waddle_whenOnTheOffBeat_tucksBothFlippersTheSame() throws {
        // Arrange / Act
        let waddle = try Self.waddle()

        // Assert
        #expect(waddle.offBeat.leftArm == waddle.offBeat.rightArm)
    }

    /// The flippers point down and out from the body, the flicked one too, short of level even with
    /// the lean: unlike the sway it stands in for, whose arms go up, and F1's planned Airplane,
    /// whose arms are level.
    @Test(arguments: [true, false])
    func test_waddle_onEitherKeyframe_holdsItsFlippersDownAndOut(isOffBeat: Bool) throws {
        // Arrange
        let waddle = try Self.waddle()
        let pose = isOffBeat ? waddle.offBeat : waddle.onBeat

        // Act
        let arms = HumanoidSkeleton(pose: pose)

        // Assert: y grows downwards; away from the body is further from the middle.
        for arm in [arms.leftArm, arms.rightArm] {
            #expect(arm.tip.y > arm.root.y && abs(arm.tip.x) > abs(arm.root.x))
        }
    }

    /// It reads from the front (ROADMAP §3.3): the penguin faces the viewer, so the lean, the
    /// shift and the lifted foot are all in the picture.
    @Test(arguments: [true, false])
    func test_waddle_onEitherKeyframe_facesTheViewer(isOffBeat: Bool) throws {
        // Arrange
        let waddle = try Self.waddle()

        // Act
        let pose = isOffBeat ? waddle.offBeat : waddle.onBeat

        // Assert
        #expect(pose.spin == 0)
    }

    @Test func test_waddle_whenDanced_hasNoSwirl() throws {
        // Arrange / Act
        let waddle = try Self.waddle()

        // Assert
        #expect(waddle.offBeat.swirl == 0 && waddle.onBeat.swirl == 0)
    }

    @Test func test_pose_whenPenguinDancesWaddle_dancesItsOwnWaddle() throws {
        // Arrange
        let performer = Performer(catalog: .standard)
        let waddle = try Self.waddle()

        // Act
        let pose = performer.pose(for: Self.cue(.waddle), by: .penguin)

        // Assert
        #expect(pose == waddle.onBeat)
    }

    /// Every other dancer, the robot and the dino too, sways instead: the waddle's fallback.
    @Test(arguments: AvatarCatalog.definitions.map(\.id).filter { $0 != .penguin })
    func test_pose_whenAnotherAvatarDancesWaddle_dancesTheSway(avatar: AvatarID) throws {
        // Arrange
        let performer = Performer(catalog: .standard)
        let dancer = try #require(AvatarCatalog.definition(for: avatar))
        let sway = try #require(MotionSet.standard.animation(for: .sway))

        // Act
        let pose = performer.pose(for: Self.cue(.waddle), by: dancer)

        // Assert
        #expect(pose == sway.onBeat)
    }
}
