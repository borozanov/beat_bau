import Foundation

/// The sound of Clouds (D16, F16): a kick on every count that never sleeps, so a child can always
/// find the beat, and four layers: an airy pad with a round bass under it, a soft swish of air on
/// every second count with a light shaker between, a harp that runs up and floats down again, and
/// bells falling like raindrops where the harp rests. F major pentatonic, so nothing clashes, and a
/// key of its own. The lightest of the worlds, but the beat stays as clear as everywhere. Pure and
/// deterministic, like the studio's sound.
struct CloudsSound: Sendable {
    private let voices: Voices

    init(sampleRate: Double) {
        voices = Voices(sampleRate: sampleRate)
    }

    private enum Gain {
        static let pulse: Float = 0.75
        static let bass: Float = 0.31
        static let pad: Float = 0.065
        static let swish: Float = 0.9
        static let shaker: Float = 0.16
        static let harp: Float = 0.2
        static let raindrop: Float = 0.12
    }

    private enum Note {
        static let f2 = 87.31
        static let c3 = 130.81
        static let d3 = 146.83
        static let c4 = 261.63
        static let d4 = 293.66
        static let f4 = 349.23
        static let g4 = 392.0
        static let a4 = 440.0
        static let c5 = 523.25
        static let d5 = 587.33
        static let f5 = 698.46
        static let g5 = 783.99
        static let a5 = 880.0
        static let a6 = 1_760.0
        static let c7 = 2_093.0
        static let f6 = 1_396.91
    }

    /// Where the music is for two counts: the bass note and the pad's chord over it.
    private struct Harmony {
        let bass: Double
        let chord: [Double]
    }

    /// Home for half the bar, a softer place, and one that leads back to the start.
    private static let harmonies = [
        Harmony(bass: Note.f2, chord: [Note.f4, Note.a4, Note.c5]),
        Harmony(bass: Note.f2, chord: [Note.f4, Note.a4, Note.c5]),
        Harmony(bass: Note.d3, chord: [Note.d4, Note.f4, Note.a4]),
        Harmony(bass: Note.c3, chord: [Note.c4, Note.g4, Note.d5]),
    ]
    private static let countsPerHarmony = 2

    /// The harp over one bar: twice up a rainbow and down its other side, the second one higher.
    private static let tune = [
        Hit(count: 0, isOffBeat: false, frequency: Note.f4),
        Hit(count: 0, isOffBeat: true, frequency: Note.a4),
        Hit(count: 1, isOffBeat: false, frequency: Note.c5),
        Hit(count: 1, isOffBeat: true, frequency: Note.d5),
        Hit(count: 2, isOffBeat: false, frequency: Note.f5),
        Hit(count: 3, isOffBeat: false, frequency: Note.c5),
        Hit(count: 4, isOffBeat: false, frequency: Note.d5),
        Hit(count: 4, isOffBeat: true, frequency: Note.f5),
        Hit(count: 5, isOffBeat: false, frequency: Note.a5),
        Hit(count: 5, isOffBeat: true, frequency: Note.g5),
        Hit(count: 6, isOffBeat: false, frequency: Note.d5),
        Hit(count: 7, isOffBeat: false, frequency: Note.c5),
    ]
    /// The counts whose off-beat brings the raindrops, where the harp rests.
    private static let showers = [3, 7]
    /// The raindrops of one shower, from the highest to the lowest, and the time between two.
    private static let raindrops = [Note.c7, Note.a6, Note.f6]
    private static let raindropGap = 0.08

    /// One bar of Clouds, with the layers that play.
    func bar(framesPerBeat: Int, counts: Int, layers: WorldLayers) -> [Float] {
        var mix = Mix(frames: framesPerBeat * counts)
        let offBeat = framesPerBeat / 2
        let pulse = voices.kick(endFrequency: 44, sweep: 80, duration: 0.28)
        let swish = voices.swish()
        let shaker = voices.shaker()
        for count in 0..<counts {
            let beatStart = count * framesPerBeat
            mix.add(pulse, at: beatStart, gain: Gain.pulse)
            if layers.contains(.bass) {
                addHarmony(to: &mix, count: count, framesPerBeat: framesPerBeat, counts: counts)
            }
            if layers.contains(.drums) {
                mix.add(shaker, at: beatStart + offBeat, gain: Gain.shaker)
                if !count.isMultiple(of: 2) {
                    mix.add(swish, at: beatStart, gain: Gain.swish)
                }
            }
            if layers.contains(.sparkle), Self.showers.contains(count % Bar.counts) {
                addShower(to: &mix, at: beatStart + offBeat)
            }
        }
        if layers.contains(.melody) {
            mix.add(Self.tune, framesPerBeat: framesPerBeat, counts: counts, gain: Gain.harp) {
                voices.harp(frequency: $0)
            }
        }
        return mix.softClipped()
    }

    /// A bass note on every count, and with each new harmony its chord, for as long as it lasts.
    private func addHarmony(to mix: inout Mix, count: Int, framesPerBeat: Int, counts: Int) {
        let start = count * framesPerBeat
        let harmony = Self.harmonies[count / Self.countsPerHarmony % Self.harmonies.count]
        mix.add(bass(frequency: harmony.bass), at: start, gain: Gain.bass)
        guard count.isMultiple(of: Self.countsPerHarmony) else { return }
        let held = min(Self.countsPerHarmony, counts - count)
        let duration = Double(held * framesPerBeat) / voices.sampleRate
        for note in harmony.chord {
            mix.add(pad(frequency: note, duration: duration), at: start, gain: Gain.pad)
        }
    }

    /// A round, soft bass, with enough overtones for a phone's small speaker.
    private func bass(frequency: Double) -> [Float] {
        let attack = 0.012
        return voices.voice(duration: 0.5) { time in
            let angle = 2 * .pi * frequency * time
            let tone = sin(angle) + 0.5 * sin(2 * angle) + 0.2 * sin(3 * angle)
            return tone * min(time / attack, 1) * exp(-time * 6)
        }
    }

    /// A held note of air: two voices a little apart, so it shimmers, swelling in and fading out, so
    /// one chord melts into the next.
    private func pad(frequency: Double, duration: Double) -> [Float] {
        let swell = 0.18
        let detune = 1.004
        return voices.voice(duration: duration) { time in
            let angle = 2 * .pi * frequency * time
            let tone = sin(angle) + sin(angle * detune) + 0.25 * sin(2 * angle)
            return tone * min(time / swell, 1) * min((duration - time) / swell, 1)
        }
    }

    /// Raindrops falling one after the other.
    private func addShower(to mix: inout Mix, at start: Int) {
        for (index, raindrop) in Self.raindrops.enumerated() {
            let offset = start + Int(Double(index) * Self.raindropGap * voices.sampleRate)
            mix.add(voices.bell(frequency: raindrop, ringing: 14, duration: 0.17), at: offset, gain: Gain.raindrop)
        }
    }
}
