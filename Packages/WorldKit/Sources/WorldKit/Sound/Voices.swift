import Foundation

/// The building blocks every world's sound is made of: short voices rendered as samples. Pure and
/// deterministic: the same call always gives the same samples. The studio's sound and each
/// world's sound pick and mix them (`Mix`).
struct Voices: Sendable {
    let sampleRate: Double

    /// Renders `duration` seconds of a voice; `sample` gets the time in seconds from its start.
    func voice(duration: Double, sample: (Double) -> Double) -> [Float] {
        let frameCount = Int(duration * sampleRate)
        return (0..<frameCount).map { frame in
            Float(sample(Double(frame) / sampleRate))
        }
    }

    /// A kick drum: a sine that sweeps down to `endFrequency`. The defaults are the studio's.
    func kick(endFrequency: Double = 45.0, sweep: Double = 110.0, duration: Double = 0.28) -> [Float] {
        var phase = 0.0
        return voice(duration: duration) { time in
            let frequency = endFrequency + sweep * exp(-time * 30)
            phase += 2 * .pi * frequency / sampleRate
            return sin(phase) * exp(-time * 12)
        }
    }

    /// A short, bright hi-hat tick.
    func hat() -> [Float] {
        var noise = NoiseSource()
        var previous = 0.0
        return voice(duration: 0.05) { time in
            let sample = noise.next()
            defer { previous = sample }
            return (sample - previous) * 0.5 * exp(-time * 120)
        }
    }

    /// A count-in click.
    func click(frequency: Double) -> [Float] {
        voice(duration: 0.08) { time in
            sin(2 * .pi * frequency * time) * exp(-time * 60)
        }
    }

    /// A struck wooden bar, like a marimba or a log drum: a round tone with a bright knock that
    /// dies away fast. A longer `decay` time makes it ring.
    func pluck(frequency: Double, ringing decay: Double = 9, duration: Double = 0.45) -> [Float] {
        let attack = 0.003
        return voice(duration: duration) { time in
            let angle = 2 * .pi * frequency * time
            let tone = sin(angle) * exp(-time * decay) + 0.3 * sin(4 * angle) * exp(-time * decay * 4)
            return tone * min(time / attack, 1)
        }
    }

    /// A hand drum: a tone that drops a little in pitch as it is struck, with a soft slap.
    func tom(frequency: Double) -> [Float] {
        var phase = 0.0
        var noise = NoiseSource()
        return voice(duration: 0.3) { time in
            let pitch = frequency * (1 + 0.5 * exp(-time * 40))
            phase += 2 * .pi * pitch / sampleRate
            let slap = noise.next() * exp(-time * 200) * 0.3
            return (sin(phase) + slap) * exp(-time * 10)
        }
    }

    /// A shaker: a quick hiss of seeds.
    func shaker() -> [Float] {
        var noise = NoiseSource()
        var lowPassed = 0.0
        let attack = 0.006
        return voice(duration: 0.07) { time in
            let sample = noise.next()
            lowPassed += 0.4 * (sample - lowPassed)
            return (sample - lowPassed) * min(time / attack, 1) * exp(-time * 55)
        }
    }

    /// A struck metal bar, like a glockenspiel: a pure tone that rings on, with the bar's two
    /// higher, out-of-tune partials giving a bright strike that dies away fast.
    func bell(frequency: Double, ringing decay: Double = 3, duration: Double = 0.9) -> [Float] {
        let attack = 0.002
        return voice(duration: duration) { time in
            let angle = 2 * .pi * frequency * time
            let tone = sin(angle) * exp(-time * decay)
                + 0.35 * sin(2.76 * angle) * exp(-time * decay * 5)
                + 0.15 * sin(5.40 * angle) * exp(-time * decay * 10)
            return tone * min(time / attack, 1)
        }
    }

    /// A bubble popping: a round tone that springs up into its note from well below it, and is gone
    /// again at once. A higher `fading` makes it shorter.
    func pop(frequency: Double, fading decay: Double = 14, duration: Double = 0.32) -> [Float] {
        let attack = 0.003
        var phase = 0.0
        return voice(duration: duration) { time in
            phase += 2 * .pi * frequency * (1 - 0.45 * exp(-time * 70)) / sampleRate
            return sin(phase) * min(time / attack, 1) * exp(-time * decay)
        }
    }

    /// A bite into a biscuit: a few quick grains of noise, each softer than the one before.
    func crunch() -> [Float] {
        let grainLength = 0.022
        var noise = NoiseSource()
        var previous = 0.0
        return voice(duration: 0.14) { time in
            let sample = noise.next()
            defer { previous = sample }
            let grain = time.truncatingRemainder(dividingBy: grainLength)
            return (sample - previous) * 0.5 * exp(-grain * 160) * exp(-time * 22)
        }
    }

    /// A plucked harp string: soft fingers, a warm tone whose high overtones die away first, and a
    /// long ring. A lower `fading` makes it ring longer.
    func harp(frequency: Double, fading decay: Double = 4.2, duration: Double = 0.9) -> [Float] {
        let attack = 0.004
        let release = 0.05
        return voice(duration: duration) { time in
            let angle = 2 * .pi * frequency * time
            let fade = exp(-time * decay)
            // Each overtone fades by one `fade` more than the one below it.
            let overtones = 0.5 * sin(2 * angle) + fade * (0.28 * sin(3 * angle) + fade * 0.14 * sin(4 * angle))
            // The string is let go before the voice ends, so it never stops with a click.
            return fade * (sin(angle) + fade * overtones) * min(time / attack, 1) * min((duration - time) / release, 1)
        }
    }

    /// A soft swish of air, like a hand through a cloud: noise that swells and fades.
    func swish() -> [Float] {
        let duration = 0.22
        var noise = NoiseSource()
        var lowPassed = 0.0
        return voice(duration: duration) { time in
            lowPassed += 0.35 * (noise.next() - lowPassed)
            let swell = min(time / 0.025, 1) * exp(-time * 16)
            return lowPassed * swell * min((duration - time) / 0.03, 1)
        }
    }

    /// A bird's chirp: a whistle gliding from `low` to `high`, with a little trill.
    func chirp(from low: Double, to high: Double, duration: Double = 0.14) -> [Float] {
        var phase = 0.0
        return voice(duration: duration) { time in
            let progress = time / duration
            let trill = 60 * sin(2 * .pi * 28 * time)
            phase += 2 * .pi * (low + (high - low) * progress + trill) / sampleRate
            return sin(phase) * sin(.pi * progress)
        }
    }
}

/// A bar or a count-in being mixed: voices added at sample offsets, then softly limited.
struct Mix {
    private(set) var samples: [Float]

    init(frames: Int) {
        samples = [Float](repeating: 0, count: frames)
    }

    /// Mixes a voice in at `offset`. Anything that would run past the end is dropped.
    mutating func add(_ voice: [Float], at offset: Int, gain: Float) {
        let available = min(voice.count, samples.count - offset)
        guard available > 0 else { return }
        for index in 0..<available {
            samples[offset + index] += voice[index] * gain
        }
    }

    /// The mix, softly limited to full scale.
    func softClipped() -> [Float] {
        samples.map { tanh($0) }
    }
}

/// Small deterministic white-noise generator (linear congruential), values in -1...1.
struct NoiseSource {
    private var state: UInt64 = 0x2545_F491_4F6C_DD1D

    mutating func next() -> Double {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        let top = Double(state >> 11) / Double(1 << 53)
        return top * 2 - 1
    }
}
