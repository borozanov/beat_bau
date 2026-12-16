import Foundation

/// The studio's sound: the backing beat every child knows, and the count-in clicks every world
/// uses. Pure and deterministic: the same input always yields the same samples.
struct SoundSynth: Sendable {
    let sampleRate: Double
    private let voices: Voices

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
        voices = Voices(sampleRate: sampleRate)
    }

    private enum Gain {
        static let kick: Float = 0.9
        static let bass: Float = 0.5
        static let clap: Float = 0.45
        static let hat: Float = 0.18
        static let click: Float = 0.7
    }

    /// Bass note per count (A minor: A, A, D, A, C, C, E, D), in hertz.
    private static let bassLine: [Double] = [110.0, 110.0, 146.83, 110.0, 130.81, 130.81, 164.81, 146.83]
    private static let clickFrequency = 1_320.0
    private static let accentClickFrequency = 1_760.0

    /// One pass through the routine: kick on every count, clap on the even counts,
    /// a hi-hat on every off-beat and a bass note per count.
    func bar(framesPerBeat: Int, counts: Int) -> [Float] {
        var mix = Mix(frames: framesPerBeat * counts)
        let kick = voices.kick()
        let clap = clap()
        let hat = voices.hat()
        for count in 0..<counts {
            let beatStart = count * framesPerBeat
            mix.add(kick, at: beatStart, gain: Gain.kick)
            mix.add(bass(frequency: Self.bassLine[count % Self.bassLine.count]), at: beatStart, gain: Gain.bass)
            mix.add(hat, at: beatStart + framesPerBeat / 2, gain: Gain.hat)
            if count % 2 == 1 {
                mix.add(clap, at: beatStart, gain: Gain.clap)
            }
        }
        return mix.softClipped()
    }

    /// One click per beat; the first click is higher so the start is easy to hear.
    func countIn(framesPerBeat: Int, beats: Int) -> [Float] {
        var mix = Mix(frames: framesPerBeat * beats)
        for beat in 0..<beats {
            let frequency = beat == 0 ? Self.accentClickFrequency : Self.clickFrequency
            mix.add(voices.click(frequency: frequency), at: beat * framesPerBeat, gain: Gain.click)
        }
        return mix.softClipped()
    }

    // MARK: - The studio's own voices

    private func bass(frequency: Double) -> [Float] {
        let attack = 0.005
        return voices.voice(duration: 0.32) { time in
            let angle = 2 * .pi * frequency * time
            let tone = sin(angle) + 0.4 * sin(2 * angle) + 0.2 * sin(3 * angle)
            return tone * min(time / attack, 1) * exp(-time * 7) * 0.6
        }
    }

    private func clap() -> [Float] {
        var noise = NoiseSource()
        var lowPassed = 0.0
        let burstOffsets = [0.0, 0.012, 0.024]
        return voices.voice(duration: 0.2) { time in
            let sample = noise.next()
            lowPassed += 0.25 * (sample - lowPassed)
            let bright = sample - lowPassed
            let bursts = burstOffsets.reduce(0.0) { sum, offset in
                time >= offset ? sum + exp(-(time - offset) * 90) : sum
            }
            return bright * (bursts + 0.5 * exp(-time * 25)) * 0.6
        }
    }
}
