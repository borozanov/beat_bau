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
    /// Dance everything to the other side.
    public let isMirrored: Bool
    /// How long one beat lasts, so an avatar can scale its motion to the tempo.
    public let beatDuration: Duration

    public init(move: MoveID?, beat: Int, isOffBeat: Bool, isMirrored: Bool, beatDuration: Duration) {
        self.move = move
        self.beat = beat
        self.isOffBeat = isOffBeat
        self.isMirrored = isMirrored
        self.beatDuration = beatDuration
    }
}
