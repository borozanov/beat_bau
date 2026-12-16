import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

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

    private func routine(with move: MoveID, at index: Int) throws -> Routine {
        var routine = Routine()
        try routine.place(move, at: index)
        return routine
    }

    // MARK: - The backdrop's cue (D16)

    @Test func test_sceneCue_whenStopped_isStill() {
        // Arrange / Act
        let cue = SceneCue(at: nil, beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .still)
    }

    @Test func test_sceneCue_whenCountingIn_isACountInBeat() {
        // Arrange
        let countIn = position(section: .countIn, count: 5, absoluteBeat: 1)

        // Act
        let cue = SceneCue(at: countIn, beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .beat(SceneBeat(number: 1, isOffBeat: false, isCountIn: true, beatDuration: Self.beatDuration)))
    }

    @Test func test_sceneCue_onARoutinesOffBeat_numbersTheBeatFromTheStart() {
        // Arrange
        let offBeat = position(count: 2, absoluteBeat: 6, isOffBeat: true)

        // Act
        let cue = SceneCue(at: offBeat, beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .beat(SceneBeat(number: 6, isOffBeat: true, isCountIn: false, beatDuration: Self.beatDuration)))
    }

    // MARK: - The dancer's cue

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
        #expect(cue == .dance(DanceBeat(move: .jump, beat: 6, isOffBeat: false, beatDuration: Self.beatDuration)))
    }

    @Test func test_cue_whenOnTheOffBeat_marksOffBeat() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let cue = routine.cue(at: position(count: 2, isOffBeat: true), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: .jump, beat: 2, isOffBeat: true, beatDuration: Self.beatDuration)))
    }

    @Test func test_cue_whenSlotIsEmpty_dancesNoMove() throws {
        // Arrange
        let routine = try routine(with: .jump, at: 2)

        // Act
        let cue = routine.cue(at: position(count: 5), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: nil, beat: 5, isOffBeat: false, beatDuration: Self.beatDuration)))
    }

    @Test func test_cue_whenMoveIsUnknown_passesItThrough() throws {
        // Arrange
        let unknown = MoveID(rawValue: "moonwalk")
        let routine = try routine(with: unknown, at: 1)

        // Act
        let cue = routine.cue(at: position(count: 1), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: unknown, beat: 1, isOffBeat: false, beatDuration: Self.beatDuration)))
    }

    @Test func test_moveAtPosition_whenCountingIn_returnsNil() throws {
        // Arrange
        let routine = try routine(with: .clap, at: 4)

        // Act
        let move = routine.move(at: position(section: .countIn, count: 4))

        // Assert
        #expect(move == nil)
    }

    // MARK: - Long cards (F20)

    @Test func test_cue_whenOnFirstCountOfLongCard_isCountZeroOfTheMove() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.wave, length: .two, at: 2)

        // Act
        let cue = routine.cue(at: position(count: 2, absoluteBeat: 6), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: .wave, beat: 6, isOffBeat: false, beatDuration: Self.beatDuration, countInMove: 0, moveLength: .two)))
    }

    @Test func test_cue_whenOnSecondCountOfLongCard_isCountOneOfTheMove() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.wave, length: .two, at: 2)

        // Act
        let cue = routine.cue(at: position(count: 3, absoluteBeat: 7), beatDuration: Self.beatDuration)

        // Assert
        #expect(cue == .dance(DanceBeat(move: .wave, beat: 7, isOffBeat: false, beatDuration: Self.beatDuration, countInMove: 1, moveLength: .two)))
    }
}
