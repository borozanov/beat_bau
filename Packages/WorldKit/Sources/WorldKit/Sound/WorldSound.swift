/// Turns a world's music into plain sample arrays: one bar of the beat and the count-in clicks.
/// Pure and deterministic: the same input always gives the same samples, so the transport can
/// render once and queue the bar back to back on the audio clock.
public enum WorldSound {
    /// One bar of the world's beat, `framesPerBeat × counts` samples long. A world this version
    /// doesn't know sounds like the studio.
    public static func bar(for music: WorldMusic, sampleRate: Double, framesPerBeat: Int, counts: Int) -> [Float] {
        switch music.world {
        case .jungle:
            JungleSound(sampleRate: sampleRate).bar(framesPerBeat: framesPerBeat, counts: counts, layers: music.layers)
        case .ice:
            IceSound(sampleRate: sampleRate).bar(framesPerBeat: framesPerBeat, counts: counts, layers: music.layers)
        case .candy:
            CandySound(sampleRate: sampleRate).bar(framesPerBeat: framesPerBeat, counts: counts, layers: music.layers)
        case .clouds:
            CloudsSound(sampleRate: sampleRate).bar(framesPerBeat: framesPerBeat, counts: counts, layers: music.layers)
        default:
            // The studio is always fully awake: it is the toy, never a world to wake up.
            SoundSynth(sampleRate: sampleRate).bar(framesPerBeat: framesPerBeat, counts: counts)
        }
    }

    /// The 5-6-7-8 clicks before a performance, `framesPerBeat × beats` samples long; the first
    /// click is higher so the start is easy to hear. The same in every world, so a child always
    /// knows the count-in.
    public static func countIn(sampleRate: Double, framesPerBeat: Int, beats: Int) -> [Float] {
        SoundSynth(sampleRate: sampleRate).countIn(framesPerBeat: framesPerBeat, beats: beats)
    }
}
