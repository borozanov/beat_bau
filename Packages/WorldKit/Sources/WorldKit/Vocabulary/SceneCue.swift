/// What is happening musically right now, as a backdrop needs it. The app derives it from the
/// audio playhead, like the dancer's `StageCue`, so the backdrop and the dancer follow one clock;
/// the backdrop decides how it looks.
public enum SceneCue: Equatable, Sendable {
    /// Not playing: the backdrop stands still.
    case still
    /// One half of a beat: the count-in or the routine.
    case beat(SceneBeat)

    /// The cue a backdrop follows: with Reduce Motion it stands still, whatever plays (I-042).
    func calmed(byReduceMotion reduceMotion: Bool) -> SceneCue {
        reduceMotion ? .still : self
    }
}

/// One half of a beat, as a backdrop needs it.
public struct SceneBeat: Equatable, Sendable {
    /// Beats since playback started, the count-in included.
    public let number: Int
    /// `true` during the second half of the beat.
    public let isOffBeat: Bool
    /// `true` during the 5-6-7-8 before the dance.
    public let isCountIn: Bool
    /// How long one beat lasts, so an animation can last exactly a beat.
    public let beatDuration: Duration

    public init(number: Int, isOffBeat: Bool, isCountIn: Bool, beatDuration: Duration) {
        self.number = number
        self.isOffBeat = isOffBeat
        self.isCountIn = isCountIn
        self.beatDuration = beatDuration
    }
}
