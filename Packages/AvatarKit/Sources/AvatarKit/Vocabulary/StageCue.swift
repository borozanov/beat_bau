import Foundation

/// What is happening musically right now. This is the whole app → avatar contract:
/// the app derives it from the audio playhead, and the avatar decides how it looks.
public enum StageCue: Equatable, Sendable {
    /// Not playing.
    case idle
    /// Counting in; `beat` counts from the start of playback.
    case countIn(beat: Int, beatDuration: Duration)
    /// Dancing one beat of the routine.
    case dance(DanceBeat)
}

/// One beat of the routine as the avatar needs it.
public struct DanceBeat: Equatable, Sendable {
    /// The move on this count, or `nil` for an empty count.
    public let move: MoveID?
    /// Beats since playback started, including the count-in.
    public let beat: Int
    /// `true` during the second half of the beat.
    public let isOffBeat: Bool
    /// How long one beat lasts, so an avatar can scale its motion to the tempo.
    public let beatDuration: Duration
    /// Which count of the move this beat is, from 0: always 0 for a one-count move, 0 then 1 for
    /// a long move (F20). A long move is danced on the side of the count it started on.
    public let countInMove: Int

    public init(move: MoveID?, beat: Int, isOffBeat: Bool, beatDuration: Duration, countInMove: Int = 0) {
        self.move = move
        self.beat = beat
        self.isOffBeat = isOffBeat
        self.beatDuration = beatDuration
        self.countInMove = countInMove
    }

    /// The beat the move started on, counted like `beat`.
    public var moveStartBeat: Int {
        beat - countInMove
    }
}
