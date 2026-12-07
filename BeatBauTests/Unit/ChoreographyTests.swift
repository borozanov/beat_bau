import AvatarKit
import Testing
@testable import BeatBau

struct ChoreographyTests {
    private static let beatDuration = Duration.milliseconds(600)

    private func position(
        section: PlayheadPosition.Section = .routine,
        count: Int,
        absoluteBeat: Int? = nil,
        isOffBeat: Bool = false
    ) -> PlayheadPosition {
        PlayheadPosition(
            section: section,
            count: count,
            repeatIndex: 0,
            absoluteBeat: absoluteBeat ?? count,
            isOffBeat: isOffBeat
        )
    }

    private func routine(with move: MoveID, at index: Int, isMirrored: Bool = false) throws -> Routine {
        var routine = Routine(isMirrored: isMirrored)
        try routine.place(move, at: index)
        return routine
    }

    @Test func test_cue_whenStopped_isIdle() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 0)

        // Act
        let cue = routine.cue(at: nil, beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .idle)
    }

    @Test func test_cue_whenCountingIn_isCountInOnSameBeat() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 4)

        // Act
        let cue = routine.cue(at: position(section: .countIn, count: 5, absoluteBeat: 1), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .countIn(beat: 1, beatDuration: Self.beatDuration))
    }

    @Test func test_cue_whenOnPlacedMove_dancesItOnTheBeat() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let cue = routine.cue(at: position(count: 2, absoluteBeat: 6), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: .jump, beat: 6, isOffBeat: false, isMirrored: false, beatDuration: Self.beatDuration)))
    }

    @Test func test_cue_whenOnTheOffBeat_marksOffBeat() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let cue = routine.cue(at: position(count: 2, isOffBeat: true), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: .jump, beat: 2, isOffBeat: true, isMirrored: false, beatDuration: Self.beatDuration)))
    }

    @Test func test_cue_whenSlotIsEmpty_dancesNoMove() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let cue = routine.cue(at: position(count: 5), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: nil, beat: 5, isOffBeat: false, isMirrored: false, beatDuration: Self.beatDuration)))
    }

    @Test func test_cue_whenRoutineIsMirrored_marksMirrored() throws {
        // Arrange
        let routine = try routine(with: .wave, at: 0, isMirrored: true)

        // Act
        let cue = routine.cue(at: position(count: 0), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: .wave, beat: 0, isOffBeat: false, isMirrored: true, beatDuration: Self.beatDuration)))
    }

    @Test func test_cue_whenMoveIsUnknown_passesItThrough() throws {
        // Arrange
        let unknown = MoveID(rawValue: "moonwalk")
        let routine = try routine(with: unknown, at: 1)

        // Act
        let cue = routine.cue(at: position(count: 1), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: unknown, beat: 1, isOffBeat: false, isMirrored: false, beatDuration: Self.beatDuration)))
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
