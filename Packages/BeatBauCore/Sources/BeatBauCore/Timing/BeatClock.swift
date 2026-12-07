import Foundation

/// Where the playhead is, in musical terms.
public struct PlayheadPosition: Equatable, Sendable {
    public enum Section: Sendable {
        case countIn
        case routine
    }

    public let section: Section
    /// Zero-based count within the 8-count. The count-in occupies the last four counts,
    /// so it reads "5-6-7-8".
    public let count: Int
    /// Which pass through the routine this is, starting at 0.
    public let repeatIndex: Int
    /// Beats since playback started, including the count-in.
    public let absoluteBeat: Int
    /// `true` during the second half of the beat.
    public let isOffBeat: Bool

    /// The number a dancer would say out loud (1...8).
    public var displayNumber: Int { count + 1 }
}

public enum Playhead: Equatable, Sendable {
    /// Playback was requested but the first sample has not been heard yet.
    case waiting
    case active(PlayheadPosition)
    case finished
}

/// Pure timing math: converts a frame position on the audio clock into a musical position.
/// The audio is rendered with the same `framesPerBeat`, so picture and sound cannot drift apart.
public struct BeatClock: Equatable, Sendable {
    public static let countInBeatCount = 4
    public static let countsPerBar = Routine.slotCount

    public let framesPerBeat: Int64
    public let countInBeats: Int
    public let repeats: Int

    public init(sampleRate: Double, tempoBPM: Double, hasCountIn: Bool, repeats: Int) {
        precondition(sampleRate > 0, "Sample rate must be positive")
        precondition(tempoBPM > 0, "Tempo must be positive")
        precondition(repeats >= 1, "A routine plays at least once")
        let secondsPerMinute = 60.0
        self.framesPerBeat = Int64((sampleRate * secondsPerMinute / tempoBPM).rounded())
        self.countInBeats = hasCountIn ? Self.countInBeatCount : 0
        self.repeats = repeats
    }

    public var totalBeats: Int {
        countInBeats + Self.countsPerBar * repeats
    }

    public var totalFrames: Int64 {
        Int64(totalBeats) * framesPerBeat
    }

    public func playhead(atFrame frame: Int64) -> Playhead {
        guard frame >= 0 else { return .waiting }
        let beat = Int(frame / framesPerBeat)
        let isOffBeat = frame % framesPerBeat >= framesPerBeat / 2
        guard let position = position(atBeat: beat, isOffBeat: isOffBeat) else { return .finished }
        return .active(position)
    }

    /// The position of a beat counted from the start of playback, or `nil` outside the performance.
    public func position(atBeat beat: Int, isOffBeat: Bool = false) -> PlayheadPosition? {
        guard (0..<totalBeats).contains(beat) else { return nil }
        if beat < countInBeats {
            return PlayheadPosition(
                section: .countIn,
                count: Self.countsPerBar - countInBeats + beat,
                repeatIndex: 0,
                absoluteBeat: beat,
                isOffBeat: isOffBeat
            )
        }
        let routineBeat = beat - countInBeats
        return PlayheadPosition(
            section: .routine,
            count: routineBeat % Self.countsPerBar,
            repeatIndex: routineBeat / Self.countsPerBar,
            absoluteBeat: beat,
            isOffBeat: isOffBeat
        )
    }
}
