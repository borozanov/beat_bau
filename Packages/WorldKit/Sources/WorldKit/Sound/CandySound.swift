import Foundation

/// Candy's sound (D16, F25): a kick on every count that never sleeps, so a child can always find
/// the beat, and four layers: a bouncy bass that hops up an octave where the tune rests, the crunch
/// of a biscuit on every second count with a light hi-hat between, a skipping tune of bubbly pops,
/// and a fizz of tiny bubbles. G major pentatonic, so nothing clashes, and a key of its own. Pops,
/// not struck bars, so it sounds like neither the jungle's marimba nor Ice's glockenspiel. Pure and
/// deterministic, like the studio's sound.
struct CandySound: Sendable {
    private let voices: Voices

    init(sampleRate: Double) {
        voices = Voices(sampleRate: sampleRate)
    }

    private enum Gain {
        static let pulse: Float = 0.8
        static let bass: Float = 0.4
        static let bassHop: Float = 0.24
        static let crunch: Float = 0.65
        static let hat: Float = 0.2
        static let pop: Float = 0.36
        static let fizz: Float = 0.18
    }

    private enum Note {
        static let g2 = 98.0
        static let d3 = 146.83
        static let e3 = 164.81
        static let d5 = 587.33
        static let e5 = 659.25
        static let g5 = 783.99
        static let a5 = 880.0
        static let b5 = 987.77
        static let d6 = 1_174.66
        static let d7 = 2_349.32
        static let e7 = 2_637.02
        static let g7 = 3_135.96
    }

    /// One bass note per count, two by two: home, a softer place, home, and a last one that leads
    /// back to the start.
    private static let bassLine = [Note.g2, Note.g2, Note.e3, Note.e3, Note.g2, Note.g2, Note.d3, Note.d3]
    /// The tune over one bar, skipping like the Cookie Hop: up on two quick pops and a longer one,
    /// and down again.
    private static let tune = [
        Hit(count: 0, isOffBeat: false, frequency: Note.d5),
        Hit(count: 0, isOffBeat: true, frequency: Note.g5),
        Hit(count: 1, isOffBeat: false, frequency: Note.b5),
        Hit(count: 2, isOffBeat: false, frequency: Note.a5),
        Hit(count: 2, isOffBeat: true, frequency: Note.g5),
        Hit(count: 3, isOffBeat: false, frequency: Note.e5),
        Hit(count: 4, isOffBeat: false, frequency: Note.d5),
        Hit(count: 4, isOffBeat: true, frequency: Note.g5),
        Hit(count: 5, isOffBeat: false, frequency: Note.b5),
        Hit(count: 6, isOffBeat: false, frequency: Note.d6),
        Hit(count: 6, isOffBeat: true, frequency: Note.b5),
        Hit(count: 7, isOffBeat: false, frequency: Note.a5),
    ]
    /// The counts whose off-beat fizzes, where the tune rests.
    private static let fizzes = [3, 7]
    /// The bubbles of one fizz, from the lowest to the highest, and the time from one to the next.
    private static let bubbles = [Note.d7, Note.e7, Note.g7]
    private static let bubbleGap = 0.07

    /// One bar of Candy, with the layers that play.
    func bar(framesPerBeat: Int, counts: Int, layers: WorldLayers) -> [Float] {
        var mix = Mix(frames: framesPerBeat * counts)
        let offBeat = framesPerBeat / 2
        let pulse = voices.kick(endFrequency: 48, sweep: 95, duration: 0.26)
        let crunch = voices.crunch()
        let hat = voices.hat()
        for count in 0..<counts {
            let beatStart = count * framesPerBeat
            let isSecondCount = !count.isMultiple(of: 2)
            mix.add(pulse, at: beatStart, gain: Gain.pulse)
            if layers.contains(.bass) {
                let note = Self.bassLine[count % Self.bassLine.count]
                mix.add(bass(frequency: note), at: beatStart, gain: Gain.bass)
                if isSecondCount {
                    mix.add(bass(frequency: note * 2), at: beatStart + offBeat, gain: Gain.bassHop)
                }
            }
            if layers.contains(.drums) {
                mix.add(hat, at: beatStart + offBeat, gain: Gain.hat)
                if isSecondCount {
                    mix.add(crunch, at: beatStart, gain: Gain.crunch)
                }
            }
            if layers.contains(.sparkle), Self.fizzes.contains(count % Bar.counts) {
                addFizz(to: &mix, at: beatStart + offBeat)
            }
        }
        if layers.contains(.melody) {
            mix.add(Self.tune, framesPerBeat: framesPerBeat, counts: counts, gain: Gain.pop) {
                voices.pop(frequency: $0)
            }
        }
        return mix.softClipped()
    }

    /// A bouncy bass, like a plucked rubber band: it starts a little high and drops into its note,
    /// short and round, with enough overtones for a phone's small speaker.
    private func bass(frequency: Double) -> [Float] {
        let attack = 0.005
        var phase = 0.0
        return voices.voice(duration: 0.34) { time in
            phase += 2 * .pi * frequency * (1 + 0.35 * exp(-time * 45)) / voices.sampleRate
            let tone = sin(phase) + 0.45 * sin(2 * phase) + 0.2 * sin(3 * phase)
            return tone * min(time / attack, 1) * exp(-time * 9)
        }
    }

    /// Tiny bubbles rising one after the other.
    private func addFizz(to mix: inout Mix, at start: Int) {
        for (index, bubble) in Self.bubbles.enumerated() {
            let offset = start + Int(Double(index) * Self.bubbleGap * voices.sampleRate)
            mix.add(voices.pop(frequency: bubble, fading: 40, duration: 0.12), at: offset, gain: Gain.fizz)
        }
    }
}
