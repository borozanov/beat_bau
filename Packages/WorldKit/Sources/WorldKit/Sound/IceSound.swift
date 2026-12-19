import Foundation

/// The ice world's sound (D16, F21): a soft kick on every count that never sleeps, so a child can
/// always find the beat, and four layers that come back as the world wakes up: a round bass, crisp
/// hi-hats with a brush, a glockenspiel tune, and high chimes. D major pentatonic, so nothing
/// clashes, and a different key from the jungle's. Pure and deterministic, like the studio's sound.
struct IceSound: Sendable {
    private let voices: Voices

    init(sampleRate: Double) {
        voices = Voices(sampleRate: sampleRate)
    }

    private enum Gain {
        static let pulse: Float = 0.8
        static let bass: Float = 0.45
        static let hat: Float = 0.3
        static let brush: Float = 0.14
        static let bell: Float = 0.26
        static let chime: Float = 0.1
    }

    private enum Note {
        static let a2 = 110.0
        static let b2 = 123.47
        static let d3 = 146.83
        static let e3 = 164.81
        static let a5 = 880.0
        static let b5 = 987.77
        static let d6 = 1_174.66
        static let e6 = 1_318.51
        static let fSharp6 = 1_479.98
        static let a6 = 1_760.0
        static let d7 = 2_349.32
    }

    /// A note at a place in the bar: a count, and whether it falls on the off-beat.
    private struct Hit {
        let count: Int
        let isOffBeat: Bool
        let frequency: Double
    }

    /// One bass note per count.
    private static let bassLine = [Note.d3, Note.d3, Note.a2, Note.b2, Note.d3, Note.d3, Note.e3, Note.a2]
    /// The glockenspiel's tune over one bar: slow, with room between the notes to ring.
    private static let tune = [
        Hit(count: 0, isOffBeat: false, frequency: Note.fSharp6),
        Hit(count: 1, isOffBeat: false, frequency: Note.e6),
        Hit(count: 2, isOffBeat: false, frequency: Note.d6),
        Hit(count: 3, isOffBeat: true, frequency: Note.a5),
        Hit(count: 4, isOffBeat: false, frequency: Note.b5),
        Hit(count: 5, isOffBeat: false, frequency: Note.d6),
        Hit(count: 6, isOffBeat: false, frequency: Note.e6),
    ]
    /// High chimes, like icicles knocking in the wind, on these counts' off-beats.
    private static let chimes = [
        Hit(count: 2, isOffBeat: true, frequency: Note.d7),
        Hit(count: 6, isOffBeat: true, frequency: Note.a6),
        Hit(count: 7, isOffBeat: true, frequency: Note.d7),
    ]

    /// One bar of the ice world, as awake as `layers` says.
    func bar(framesPerBeat: Int, counts: Int, layers: WorldLayers) -> [Float] {
        var mix = Mix(frames: framesPerBeat * counts)
        let offBeat = framesPerBeat / 2
        let pulse = voices.kick(endFrequency: 50, sweep: 60, duration: 0.3)
        let hat = voices.hat()
        let brush = voices.shaker()
        for count in 0..<counts {
            let beatStart = count * framesPerBeat
            mix.add(pulse, at: beatStart, gain: Gain.pulse)
            if layers.contains(.bass) {
                mix.add(bass(frequency: Self.bassLine[count % Self.bassLine.count]), at: beatStart, gain: Gain.bass)
            }
            if layers.contains(.drums) {
                mix.add(hat, at: beatStart + offBeat, gain: Gain.hat)
                if !count.isMultiple(of: 2) {
                    mix.add(brush, at: beatStart, gain: Gain.brush)
                }
            }
        }
        if layers.contains(.melody) {
            add(Self.tune, to: &mix, framesPerBeat: framesPerBeat, counts: counts, gain: Gain.bell) {
                voices.bell(frequency: $0)
            }
        }
        if layers.contains(.sparkle) {
            add(Self.chimes, to: &mix, framesPerBeat: framesPerBeat, counts: counts, gain: Gain.chime) {
                voices.bell(frequency: $0, ringing: 6, duration: 0.5)
            }
        }
        return mix.softClipped()
    }

    /// A round, soft bass: a sine with a little warmth, fading over most of a beat.
    private func bass(frequency: Double) -> [Float] {
        let attack = 0.01
        return voices.voice(duration: 0.5) { time in
            let angle = 2 * .pi * frequency * time
            let tone = sin(angle) + 0.25 * sin(2 * angle)
            return tone * min(time / attack, 1) * exp(-time * 4)
        }
    }

    /// Adds a pattern of notes to the bar, once per bar of eight counts.
    private func add(
        _ hits: [Hit],
        to mix: inout Mix,
        framesPerBeat: Int,
        counts: Int,
        gain: Float,
        voice: (Double) -> [Float]
    ) {
        for barStart in stride(from: 0, to: counts, by: Bar.counts) {
            for hit in hits where barStart + hit.count < counts {
                let offset = (barStart + hit.count) * framesPerBeat + (hit.isOffBeat ? framesPerBeat / 2 : 0)
                mix.add(voice(hit.frequency), at: offset, gain: gain)
            }
        }
    }
}

/// A bar has eight counts, as the beat train does.
private enum Bar {
    static let counts = 8
}
