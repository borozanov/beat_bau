import Testing
@testable import BeatBauCore

struct BeatClockTests {
    private static let sampleRate = 44_100.0
    private static let tempo = 100.0
    private static let framesPerBeat: Int64 = 26_460

    private func clock(hasCountIn: Bool = true, repeats: Int = 1) -> BeatClock {
        BeatClock(sampleRate: Self.sampleRate, tempoBPM: Self.tempo, hasCountIn: hasCountIn, repeats: repeats)
    }

    private func position(_ playhead: Playhead) -> PlayheadPosition? {
        if case let .active(position) = playhead { return position }
        return nil
    }

    @Test func test_framesPerBeat_whenTempoIs100At44100_isWholeNumberOfFrames() {
        // Arrange / Act
        let clock = clock()

        // Assert
        #expect(clock.framesPerBeat == Self.framesPerBeat)
    }

    @Test func test_totalBeats_whenCountInAndFourRepeats_includesCountIn() {
        // Arrange / Act
        let clock = clock(hasCountIn: true, repeats: 4)

        // Assert
        #expect(clock.totalBeats == 36)
    }

    @Test func test_playhead_whenFrameIsNegative_returnsWaiting() {
        // Arrange
        let clock = clock()

        // Act
        let playhead = clock.playhead(atFrame: -1)

        // Assert
        #expect(playhead == .waiting)
    }

    @Test func test_playhead_whenAtStartWithCountIn_saysFive() {
        // Arrange
        let clock = clock(hasCountIn: true)

        // Act
        let position = position(clock.playhead(atFrame: 0))

        // Assert
        #expect(position?.displayNumber == 5)
    }

    @Test func test_playhead_whenAtStartWithCountIn_isInCountInSection() {
        // Arrange
        let clock = clock(hasCountIn: true)

        // Act
        let position = position(clock.playhead(atFrame: 0))

        // Assert
        #expect(position?.section == .countIn)
    }

    @Test func test_playhead_whenCountInJustEnded_startsRoutineOnCountOne() {
        // Arrange
        let clock = clock(hasCountIn: true)

        // Act
        let playhead = clock.playhead(atFrame: 4 * Self.framesPerBeat)

        // Assert
        let expected = PlayheadPosition(section: .routine, count: 0, repeatIndex: 0, absoluteBeat: 4, isOffBeat: false)
        #expect(playhead == .active(expected))
    }

    @Test func test_playhead_whenOneFrameBeforeCountInEnds_isStillCountingIn() {
        // Arrange
        let clock = clock(hasCountIn: true)

        // Act
        let position = position(clock.playhead(atFrame: 4 * Self.framesPerBeat - 1))

        // Assert
        #expect(position?.section == .countIn)
    }

    @Test func test_playhead_whenNoCountIn_startsRoutineImmediately() {
        // Arrange
        let clock = clock(hasCountIn: false)

        // Act
        let position = position(clock.playhead(atFrame: 0))

        // Assert
        #expect(position?.section == .routine)
    }

    @Test func test_playhead_whenPastHalfTheBeat_isOffBeat() {
        // Arrange
        let clock = clock(hasCountIn: false)

        // Act
        let position = position(clock.playhead(atFrame: Self.framesPerBeat / 2))

        // Assert
        #expect(position?.isOffBeat == true)
    }

    @Test func test_playhead_whenJustBeforeHalfTheBeat_isOnBeat() {
        // Arrange
        let clock = clock(hasCountIn: false)

        // Act
        let position = position(clock.playhead(atFrame: Self.framesPerBeat / 2 - 1))

        // Assert
        #expect(position?.isOffBeat == false)
    }

    @Test func test_playhead_whenInSecondRepeat_reportsRepeatIndexOne() {
        // Arrange
        let clock = clock(hasCountIn: false, repeats: 2)

        // Act
        let position = position(clock.playhead(atFrame: 10 * Self.framesPerBeat))

        // Assert
        #expect(position?.repeatIndex == 1)
    }

    @Test func test_playhead_whenInSecondRepeat_wrapsCountBackToStart() {
        // Arrange
        let clock = clock(hasCountIn: false, repeats: 2)

        // Act
        let position = position(clock.playhead(atFrame: 10 * Self.framesPerBeat))

        // Assert
        #expect(position?.count == 2)
    }

    @Test func test_playhead_whenAtTotalFrames_returnsFinished() {
        // Arrange
        let clock = clock(hasCountIn: true, repeats: 4)

        // Act
        let playhead = clock.playhead(atFrame: clock.totalFrames)

        // Assert
        #expect(playhead == .finished)
    }

    @Test func test_playhead_whenOnLastFrame_isStillOnCountEight() {
        // Arrange
        let clock = clock(hasCountIn: true, repeats: 4)

        // Act
        let position = position(clock.playhead(atFrame: clock.totalFrames - 1))

        // Assert
        #expect(position?.displayNumber == 8)
    }

    /// Two minutes at 100 BPM is 200 beats; this checks a full hour of looping stays frame-exact.
    @Test func test_playhead_whenLoopingForAnHour_neverDriftsFromTheBeatGrid() {
        // Arrange
        let beatsPerHour = 6_000
        let clock = clock(hasCountIn: false, repeats: beatsPerHour / BeatClock.countsPerBar)

        // Act
        let driftedBeats = (0..<beatsPerHour).filter { beat in
            let first = position(clock.playhead(atFrame: Int64(beat) * Self.framesPerBeat))
            let last = position(clock.playhead(atFrame: Int64(beat + 1) * Self.framesPerBeat - 1))
            return first?.absoluteBeat != beat || last?.absoluteBeat != beat
        }

        // Assert
        #expect(driftedBeats.isEmpty)
    }

    @Test func test_positionAtBeat_whenBeatIsPastTheEnd_returnsNil() {
        // Arrange
        let clock = clock(hasCountIn: true, repeats: 1)

        // Act
        let position = clock.position(atBeat: 12)

        // Assert
        #expect(position == nil)
    }

    @Test func test_positionAtBeat_whenLastCountInBeat_saysEight() {
        // Arrange
        let clock = clock(hasCountIn: true, repeats: 1)

        // Act
        let position = clock.position(atBeat: 3)

        // Assert
        #expect(position?.displayNumber == 8)
    }
}
