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
    /// a long move (F20). A long move keeps one side for all its counts.
    public let countInMove: Int
    /// How many counts the move on the train lasts (F20): `.two` for a long card. Moves switch
    /// sides once per move, so two long waves in a row wave one hand, then the other.
    public let moveLength: MoveLength

    public init(
        move: MoveID?,
        beat: Int,
        isOffBeat: Bool,
        beatDuration: Duration,
        countInMove: Int = 0,
        moveLength: MoveLength = .one
    ) {
        self.move = move
        self.beat = beat
        self.isOffBeat = isOffBeat
        self.beatDuration = beatDuration
        self.countInMove = countInMove
        self.moveLength = moveLength
    }

    /// The beat the move started on, counted like `beat`.
    public var moveStartBeat: Int {
        beat - countInMove
    }

    /// The move's place in a run of moves as long as it, counted like `beat` but in moves: the beat
    /// itself for a one-count move, every other beat for a long one. Its parity picks the side.
    public var moveNumber: Int {
        moveStartBeat / moveLength.counts
    }
}
