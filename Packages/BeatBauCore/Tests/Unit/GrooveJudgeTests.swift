import Testing
@testable import BeatBauCore

struct GrooveJudgeTests {
    private static let sampleRate = 44_100.0
    private static let clock = BeatClock(
        sampleRate: sampleRate,
        tempoBPM: PerformancePlayer.tempoBPM,
        hasCountIn: true,
        repeats: 1
    )
    private static let framesPerBeat = clock.framesPerBeat
    /// Count 1 of the bar, after the 5-6-7-8 count-in.
    private static let firstCount = Int64(clock.countInBeats) * framesPerBeat

    private static func frames(milliseconds: Int64) -> Int64 {
        Int64((Double(milliseconds) / 1_000 * sampleRate).rounded())
    }

    /// The frame of a count in the bar (0-based), plus an offset in milliseconds.
    private static func tap(onCount count: Int, offsetMilliseconds: Int64 = 0) -> Int64 {
        firstCount + Int64(count) * framesPerBeat + frames(milliseconds: offsetMilliseconds)
    }

    private static func judge(tapLatency: Duration = .zero) -> GrooveJudge {
        GrooveJudge(clock: clock, sampleRate: sampleRate, window: .milliseconds(180), tapLatency: tapLatency)
    }

    // MARK: - One tap

    @Test func test_beat_whenTapLandsOnTheBeat_hitsThatCount() {
        // Act
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 3))

        // Assert
        #expect(beat == 3)
    }

    @Test func test_beat_whenTapIsJustInsideTheWindowLate_hits() {
        // Act
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 2, offsetMilliseconds: 179))

        // Assert
        #expect(beat == 2)
    }

    @Test func test_beat_whenTapIsJustInsideTheWindowEarly_hitsTheComingCount() {
        // Act
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 2, offsetMilliseconds: -179))

        // Assert
        #expect(beat == 2)
    }

    @Test func test_beat_whenTapIsJustOutsideTheWindow_misses() {
        // Act
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 2, offsetMilliseconds: 181))

        // Assert
        #expect(beat == nil)
    }

    @Test func test_beat_whenTapIsBetweenTwoBeats_misses() {
        // Act
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 2) + Self.framesPerBeat / 2)

        // Assert
        #expect(beat == nil)
    }

    @Test func test_beat_whenTapIsInTheCountIn_isIgnored() {
        // Act: on "7" of the count-in.
        let beat = Self.judge().beat(hitByTapAt: Self.firstCount - 2 * Self.framesPerBeat)

        // Assert
        #expect(beat == nil)
    }

    @Test func test_beat_whenTapIsJustBeforeCountOne_hitsCountOne() {
        // Act
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 0, offsetMilliseconds: -100))

        // Assert
        #expect(beat == 0)
    }

    @Test func test_beat_whenTapIsOnTheLastCount_hitsIt() {
        // Act
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 7, offsetMilliseconds: 100))

        // Assert
        #expect(beat == 7)
    }

    @Test func test_beat_whenTapIsAfterThePerformance_misses() {
        // Act: where a ninth count would be.
        let beat = Self.judge().beat(hitByTapAt: Self.tap(onCount: 8))

        // Assert
        #expect(beat == nil)
    }

    @Test func test_beat_whenFrameIsNegative_misses() {
        // Act: the first frames are still on their way to the speaker.
        let beat = Self.judge().beat(hitByTapAt: -1_000)

        // Assert
        #expect(beat == nil)
    }

    @Test func test_beat_whenTouchesArriveLate_takesTheLatencyOff() {
        // Arrange: 250 ms after the beat is a miss, unless 100 ms of it is the touch's own delay.
        let judge = Self.judge(tapLatency: .milliseconds(100))

        // Act
        let beat = judge.beat(hitByTapAt: Self.tap(onCount: 4, offsetMilliseconds: 250))

        // Assert
        #expect(beat == 4)
    }

    @Test func test_init_whenNoWindowIsGiven_judgesWithTheNamedWindow() {
        // Arrange: the window is tuned on devices through one constant (docs/quest_plan.md §3.4).
        let judge = GrooveJudge(clock: Self.clock, sampleRate: Self.sampleRate)
        let window = GrooveJudge.window.components
        let windowMilliseconds = window.seconds * 1_000 + window.attoseconds / 1_000_000_000_000_000

        // Act
        let beat = judge.beat(hitByTapAt: Self.tap(onCount: 1, offsetMilliseconds: windowMilliseconds - 1))

        // Assert
        #expect(beat == 1)
    }

    // MARK: - All the taps of a performance

    @Test func test_hitBeats_whenTappedOnEveryCount_hitsAllEight() {
        // Arrange
        let taps = (0..<8).map { Self.tap(onCount: $0, offsetMilliseconds: 40) }

        // Act
        let hits = Self.judge().hitBeats(tapFrames: taps)

        // Assert
        #expect(hits == Set(0..<8))
    }

    @Test func test_hitBeats_whenTappedTwiceOnOneBeat_countsItOnce() {
        // Arrange
        let taps = [Self.tap(onCount: 5, offsetMilliseconds: -60), Self.tap(onCount: 5, offsetMilliseconds: 60)]

        // Act
        let hits = Self.judge().hitBeats(tapFrames: taps)

        // Assert
        #expect(hits == [5])
    }

    @Test func test_hitBeats_whenNoTaps_hitsNothing() {
        // Act
        let hits = Self.judge().hitBeats(tapFrames: [])

        // Assert
        #expect(hits.isEmpty)
    }

    @Test func test_hitBeats_whenSomeTapsMiss_keepsOnlyTheHits() {
        // Arrange
        let taps = [
            Self.tap(onCount: 0),
            Self.tap(onCount: 1, offsetMilliseconds: 300),
            Self.firstCount - Self.framesPerBeat,
            Self.tap(onCount: 6),
        ]

        // Act
        let hits = Self.judge().hitBeats(tapFrames: taps)

        // Assert
        #expect(hits == [0, 6])
    }
}
