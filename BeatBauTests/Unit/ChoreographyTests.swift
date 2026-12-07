import AvatarKit
import Testing
@testable import BeatBau

struct ChoreographyTests {
    private func position(
        section: PlayheadPosition.Section = .routine,
        count: Int,
        isOffBeat: Bool = false
    ) -> PlayheadPosition {
        PlayheadPosition(section: section, count: count, repeatIndex: 0, absoluteBeat: count, isOffBeat: isOffBeat)
    }

    private func routine(with move: MoveID, at index: Int, isMirrored: Bool = false) throws -> Routine {
        var routine = Routine(isMirrored: isMirrored)
        try routine.place(move, at: index)
        return routine
    }

    @Test func test_pose_whenStopped_returnsNeutral() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 0)

        // Act
        let pose = routine.pose(at: nil)

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenOnTheBeat_returnsPoseB() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let pose = routine.pose(at: position(count: 2))

        // Assert
        #expect(pose == MoveLibrary.move(for: .jump)?.poseB)
    }

    @Test func test_pose_whenOnTheOffBeat_returnsPoseA() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let pose = routine.pose(at: position(count: 2, isOffBeat: true))

        // Assert
        #expect(pose == MoveLibrary.move(for: .jump)?.poseA)
    }

    @Test func test_pose_whenSlotIsEmpty_returnsNeutral() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let pose = routine.pose(at: position(count: 5))

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenCountingIn_returnsNeutral() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 4)

        // Act
        let pose = routine.pose(at: position(section: .countIn, count: 4))

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_pose_whenRoutineIsMirrored_returnsMirroredPose() throws {
        // Arrange
        let routine = try routine(with: .wave, at: 0, isMirrored: true)

        // Act
        let pose = routine.pose(at: position(count: 0))

        // Assert
        #expect(pose == MoveLibrary.move(for: .wave)?.poseB.mirrored())
    }

    @Test func test_pose_whenMoveIsUnknown_returnsNeutral() throws {
        // Arrange
        let routine = try routine(with: MoveID(rawValue: "moonwalk"), at: 1)

        // Act
        let pose = routine.pose(at: position(count: 1))

        // Assert
        #expect(pose == .neutral)
    }

    @Test func test_moveAtPosition_whenCountingIn_returnsNil() throws {
        // Arrange
        let routine = try routine(with: .clap, at: 4)

        // Act
        let move = routine.move(at: position(section: .countIn, count: 4))

        // Assert
        #expect(move == nil)
    }
}
