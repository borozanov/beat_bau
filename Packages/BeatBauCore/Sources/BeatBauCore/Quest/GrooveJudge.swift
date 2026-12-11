import Foundation

/// Judges drum taps against the beat, on the audio clock (Groove, F18). A tap is the frame being
/// heard when the touch arrived (`PerformancePlayer.heardBeatFrame()`, output latency already
/// taken off); it hits the nearest beat if it lands within the window around it. Checks keeping
/// the beat, never how the child moves.
public struct GrooveJudge: Sendable {
    /// How far before or after the beat a tap still counts: generous, for 5-year-olds
    /// (docs/quest_plan.md §3.4; at 90 BPM a beat is about 667 ms). Tuned on devices.
    public static let window = Duration.milliseconds(180)
    /// How long a touch takes to reach the app after the finger lands; taken off every tap before
    /// it is judged. Zero until it is measured on devices.
    public static let tapLatency = Duration.zero

    private let clock: BeatClock
    private let windowFrames: Int64
    private let latencyFrames: Int64

    /// - Parameters:
    ///   - clock: the clock of the performance the child drums to.
    ///   - sampleRate: the sample rate the tap frames are measured on.
    public init(
        clock: BeatClock,
        sampleRate: Double,
        window: Duration = Self.window,
        tapLatency: Duration = Self.tapLatency
    ) {
        self.clock = clock
        self.windowFrames = Self.frames(window, sampleRate: sampleRate)
        self.latencyFrames = Self.frames(tapLatency, sampleRate: sampleRate)
    }

    /// The beat a tap hits, counted from count 1 of the first bar (0-based), or `nil` when it
    /// misses: outside the window, during the count-in or after the performance.
    public func beat(hitByTapAt frame: Int64) -> Int? {
        let tapped = frame - latencyFrames
        let nearestBeat = Int((Double(tapped) / Double(clock.framesPerBeat)).rounded())
        let distance = abs(tapped - Int64(nearestBeat) * clock.framesPerBeat)
        guard distance <= windowFrames else { return nil }
        guard (clock.countInBeats..<clock.totalBeats).contains(nearestBeat) else { return nil }
        return nearestBeat - clock.countInBeats
    }

    /// Every beat hit by these taps; a beat hit twice counts once.
    public func hitBeats(tapFrames: [Int64]) -> Set<Int> {
        Set(tapFrames.compactMap(beat(hitByTapAt:)))
    }

    private static func frames(_ duration: Duration, sampleRate: Double) -> Int64 {
        let attosecondsPerSecond = 1e18
        let (seconds, attoseconds) = duration.components
        let totalSeconds = Double(seconds) + Double(attoseconds) / attosecondsPerSecond
        return Int64((totalSeconds * sampleRate).rounded())
    }
}
