import Testing
@testable import AvatarKit

struct PerformerTests {
    private static let dino = AvatarID(rawValue: "dino")
    private static let roar = MoveID(rawValue: "dinoRoar")

    private static let clapAnimation = MoveAnimation(offBeat: Pose(tilt: 1), onBeat: Pose(tilt: 2))
    private static let roarAnimation = MoveAnimation(offBeat: Pose(tilt: 3), onBeat: Pose(tilt: 4, spin: 90))

    private static let catalog = MoveCatalog(moves: [
        MoveInfo(id: .clap, emoji: "x", label: "x", tint: .gray, owner: nil, fallback: nil),
        MoveInfo(id: roar, emoji: "x", label: "x", tint: .gray, owner: dino, fallback: .clap),
    ])
    private static let plainSkin = Skin(id: SkinID(rawValue: "plain"), label: "x", body: .gray, limb: .gray, ink: .black)
    private static let dinoDancer = AvatarDefinition(
        id: dino,
        motion: MotionSet(animations: [.clap: clapAnimation, roar: roarAnimation]),
        defaultSkin: plainSkin,
        otherSkins: []
    )
    private static let otherDancer = AvatarDefinition(
        id: AvatarID(rawValue: "robot"),
        motion: MotionSet(animations: [.clap: clapAnimation]),
        defaultSkin: plainSkin,
        otherSkins: []
    )

    private let performer = Performer(catalog: Self.catalog)

    private static func dance(_ move: MoveID?, isOffBeat: Bool = false, isMirrored: Bool = false) -> StageCue {
        .dance(DanceBeat(move: move, beat: 0, isOffBeat: isOffBeat, isMirrored: isMirrored, beatDuration: .milliseconds(600)))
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

    @Test func test_pose_whenMirrored_returnsMirroredPose() {
        // Arrange / Act
        let pose = performer.pose(for: Self.dance(Self.roar, isMirrored: true), by: Self.dinoDancer)

        // Assert
        #expect(pose == Self.roarAnimation.onBeat.mirrored())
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
}
