import Testing
@testable import BeatBauCore

struct SoundSynthTests {
    private static let framesPerBeat = 26_460
    private let synth = SoundSynth(sampleRate: 44_100)

    @Test func test_bar_whenEightCounts_isExactlyEightBeatsLong() {
        // Arrange / Act
        let bar = synth.bar(framesPerBeat: Self.framesPerBeat, counts: 8)

        // Assert
        #expect(bar.count == 8 * Self.framesPerBeat)
    }

    @Test func test_bar_whenRendered_staysWithinFullScale() {
        // Arrange / Act
        let bar = synth.bar(framesPerBeat: Self.framesPerBeat, counts: 8)

        // Assert
        #expect(bar.allSatisfy { abs($0) <= 1 })
    }

    @Test func test_bar_whenRenderedTwice_isIdentical() {
        // Arrange
        let first = synth.bar(framesPerBeat: Self.framesPerBeat, counts: 8)

        // Act
        let second = synth.bar(framesPerBeat: Self.framesPerBeat, counts: 8)

        // Assert
        #expect(first == second)
    }

    @Test func test_bar_whenRendered_hasSoundRightAfterEveryBeat() {
        // Arrange
        let audibleLevel: Float = 0.05
        let window = 2_000

        // Act
        let bar = synth.bar(framesPerBeat: Self.framesPerBeat, counts: 8)

        // Assert
        let silentBeats = (0..<8).filter { beat in
            let start = beat * Self.framesPerBeat
            return !bar[start..<start + window].contains { abs($0) > audibleLevel }
        }
        #expect(silentBeats.isEmpty)
    }

    @Test func test_countIn_whenFourBeats_isExactlyFourBeatsLong() {
        // Arrange / Act
        let countIn = synth.countIn(framesPerBeat: Self.framesPerBeat, beats: 4)

        // Assert
        #expect(countIn.count == 4 * Self.framesPerBeat)
    }

    @Test func test_countIn_whenZeroBeats_isEmpty() {
        // Arrange / Act
        let countIn = synth.countIn(framesPerBeat: Self.framesPerBeat, beats: 0)

        // Assert
        #expect(countIn.isEmpty)
    }
}
