import Foundation

/// Renders the backing beat and the count-in clicks as plain sample arrays.
/// Pure and deterministic: the same input always yields the same samples.
public struct SoundSynth: Sendable {
    public let sampleRate: Double

    public init(sampleRate: Double) {
        self.sampleRate = sampleRate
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
    public func bar(framesPerBeat: Int, counts: Int) -> [Float] {
        var mix = [Float](repeating: 0, count: framesPerBeat * counts)
        let kick = kick()
        let clap = clap()
        let hat = hat()
        for count in 0..<counts {
            let beatStart = count * framesPerBeat
            add(kick, to: &mix, at: beatStart, gain: Gain.kick)
            add(bass(frequency: Self.bassLine[count % Self.bassLine.count]), to: &mix, at: beatStart, gain: Gain.bass)
            add(hat, to: &mix, at: beatStart + framesPerBeat / 2, gain: Gain.hat)
            if count % 2 == 1 {
                add(clap, to: &mix, at: beatStart, gain: Gain.clap)
            }
        }
        return mix.map(softClip)
    }

    /// One click per beat; the first click is higher so the start is easy to hear.
    public func countIn(framesPerBeat: Int, beats: Int) -> [Float] {
        var mix = [Float](repeating: 0, count: framesPerBeat * beats)
        for beat in 0..<beats {
            let frequency = beat == 0 ? Self.accentClickFrequency : Self.clickFrequency
            add(click(frequency: frequency), to: &mix, at: beat * framesPerBeat, gain: Gain.click)
        }
        return mix.map(softClip)
    }

    // MARK: - Voices

    private func kick() -> [Float] {
        let endFrequency = 45.0
        let sweep = 110.0
        var phase = 0.0
        return voice(duration: 0.28) { time in
            let frequency = endFrequency + sweep * exp(-time * 30)
            phase += 2 * .pi * frequency / sampleRate
            return sin(phase) * exp(-time * 12)
        }
    }

    private func bass(frequency: Double) -> [Float] {
        let attack = 0.005
        return voice(duration: 0.32) { time in
            let angle = 2 * .pi * frequency * time
            let tone = sin(angle) + 0.4 * sin(2 * angle) + 0.2 * sin(3 * angle)
            return tone * min(time / attack, 1) * exp(-time * 7) * 0.6
        }
    }

    private func clap() -> [Float] {
        var noise = NoiseSource()
        var lowPassed = 0.0
        let burstOffsets = [0.0, 0.012, 0.024]
        return voice(duration: 0.2) { time in
            let sample = noise.next()
            lowPassed += 0.25 * (sample - lowPassed)
            let bright = sample - lowPassed
            let bursts = burstOffsets.reduce(0.0) { sum, offset in
                time >= offset ? sum + exp(-(time - offset) * 90) : sum
            }
            return bright * (bursts + 0.5 * exp(-time * 25)) * 0.6
        }
    }

    private func hat() -> [Float] {
        var noise = NoiseSource()
        var previous = 0.0
        return voice(duration: 0.05) { time in
            let sample = noise.next()
            defer { previous = sample }
            return (sample - previous) * 0.5 * exp(-time * 120)
        }
    }

    private func click(frequency: Double) -> [Float] {
        voice(duration: 0.08) { time in
            sin(2 * .pi * frequency * time) * exp(-time * 60)
        }
    }

    // MARK: - Helpers

    private func voice(duration: Double, sample: (Double) -> Double) -> [Float] {
        let frameCount = Int(duration * sampleRate)
        return (0..<frameCount).map { frame in
            Float(sample(Double(frame) / sampleRate))
        }
    }

    /// Mixes a voice into the bar. Anything that would run past the end is dropped.
    private func add(_ voice: [Float], to mix: inout [Float], at offset: Int, gain: Float) {
        let available = min(voice.count, mix.count - offset)
        guard available > 0 else { return }
        for index in 0..<available {
            mix[offset + index] += voice[index] * gain
        }
    }

    private func softClip(_ sample: Float) -> Float {
        tanh(sample)
    }
}

/// Small deterministic white-noise generator (linear congruential), values in -1...1.
private struct NoiseSource {
    private var state: UInt64 = 0x2545_F491_4F6C_DD1D

    mutating func next() -> Double {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        let top = Double(state >> 11) / Double(1 << 53)
        return top * 2 - 1
    }
}
