/// The jungle's sound (D16): a log-drum pulse on every count that never sleeps, so a child can
/// always find the beat, and four layers that come back as the jungle wakes up: a marimba bass,
/// hand drums with a shaker, a marimba tune, and birds. C major pentatonic, so nothing clashes.
/// Pure and deterministic, like the studio's sound.
struct JungleSound: Sendable {
    private let voices: Voices

    init(sampleRate: Double) {
        voices = Voices(sampleRate: sampleRate)
    }

    private enum Gain {
        static let pulse: Float = 0.85
        static let bass: Float = 0.5
        static let tom: Float = 0.32
        static let shaker: Float = 0.16
        static let melody: Float = 0.3
        static let chirp: Float = 0.15
    }

    private enum Note {
        static let g2 = 98.0
        static let a2 = 110.0
        static let c3 = 130.81
        static let d3 = 146.83
        static let a4 = 440.0
        static let c5 = 523.25
        static let d5 = 587.33
        static let e5 = 659.25
        static let g5 = 783.99
    }

    /// A note at a place in the bar: a count, and whether it falls on the off-beat.
    private struct Hit {
        let count: Int
        let isOffBeat: Bool
        let frequency: Double
    }

    /// One bass note per count.
    private static let bassLine = [Note.c3, Note.c3, Note.g2, Note.a2, Note.c3, Note.c3, Note.d3, Note.g2]
    /// The marimba tune over one bar.
    private static let tune = [
        Hit(count: 0, isOffBeat: false, frequency: Note.e5),
        Hit(count: 1, isOffBeat: true, frequency: Note.d5),
        Hit(count: 2, isOffBeat: false, frequency: Note.c5),
        Hit(count: 3, isOffBeat: false, frequency: Note.a4),
        Hit(count: 4, isOffBeat: false, frequency: Note.e5),
        Hit(count: 5, isOffBeat: true, frequency: Note.g5),
        Hit(count: 6, isOffBeat: false, frequency: Note.e5),
        Hit(count: 7, isOffBeat: false, frequency: Note.d5),
    ]
    /// Hand drums answering the pulse on the off-beats, with a little fill at the end of the bar.
    private static let drums = [
        Hit(count: 1, isOffBeat: true, frequency: 220),
        Hit(count: 3, isOffBeat: true, frequency: 220),
        Hit(count: 5, isOffBeat: true, frequency: 220),
        Hit(count: 7, isOffBeat: false, frequency: 196),
        Hit(count: 7, isOffBeat: true, frequency: 165),
    ]
    /// Counts whose off-beat a bird calls on.
    private static let birdCalls = [2, 6]

    /// One bar of the jungle, as awake as `layers` says.
    func bar(framesPerBeat: Int, counts: Int, layers: WorldLayers) -> [Float] {
        var mix = Mix(frames: framesPerBeat * counts)
        let offBeat = framesPerBeat / 2
        let pulse = voices.kick(endFrequency: 55, sweep: 80, duration: 0.3)
        let shaker = voices.shaker()
        let chirp = voices.chirp(from: 1_900, to: 2_700)
        for count in 0..<counts {
            let beatStart = count * framesPerBeat
            mix.add(pulse, at: beatStart, gain: Gain.pulse)
            if layers.contains(.bass) {
                let note = Self.bassLine[count % Self.bassLine.count]
                mix.add(voices.pluck(frequency: note, ringing: 5), at: beatStart, gain: Gain.bass)
            }
            if layers.contains(.drums) {
                mix.add(shaker, at: beatStart, gain: Gain.shaker)
                mix.add(shaker, at: beatStart + offBeat, gain: Gain.shaker)
            }
            if layers.contains(.sparkle), Self.birdCalls.contains(count % Bar.counts) {
                mix.add(chirp, at: beatStart + offBeat, gain: Gain.chirp)
            }
        }
        if layers.contains(.drums) {
            add(Self.drums, to: &mix, framesPerBeat: framesPerBeat, counts: counts, gain: Gain.tom, voice: voices.tom)
        }
        if layers.contains(.melody) {
            add(Self.tune, to: &mix, framesPerBeat: framesPerBeat, counts: counts, gain: Gain.melody) {
                voices.pluck(frequency: $0)
            }
        }
        return mix.softClipped()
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
