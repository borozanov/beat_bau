/// What the jungle's backdrop shows when: which part wakes with which layer, and how the parts
/// move on the beat (D16). Pure, so the rules are unit-tested; `JungleBackdrop` only draws them.
enum JungleScene {
    /// The parts of the backdrop that wake up, each with one layer of the music.
    enum Part: CaseIterable {
        /// The big leaves and the hills: the bass.
        case leaves
        /// The volcano's glow and smoke: the drums.
        case volcano
        /// The flowers on the ground: the tune.
        case flowers
        /// The fireflies: the birds.
        case fireflies

        var layer: WorldLayers {
            switch self {
            case .leaves: .bass
            case .volcano: .drums
            case .flowers: .melody
            case .fireflies: .sparkle
            }
        }
    }

    static let fireflyCount = 7

    /// Whether a part shows its colours: when its layer plays.
    static func isAwake(_ part: Part, in layers: WorldLayers) -> Bool {
        layers.contains(part.layer)
    }

    /// How much of the jungle is awake, from 0 (asleep, grey) to 1 (every layer): the sky's colour.
    static func awakeness(of layers: WorldLayers) -> Double {
        let awake = Part.allCases.filter { isAwake($0, in: layers) }.count
        return Double(awake) / Double(Part.allCases.count)
    }

    /// Which way the leaves lean: still while the music stops, then to one side on one beat and to
    /// the other on the next, held through the off-beat.
    static func sway(at cue: SceneCue) -> Double {
        guard case let .beat(beat) = cue else { return 0 }
        return beat.number.isMultiple(of: 2) ? 1 : -1
    }

    /// Whether the volcano puffs: as each beat lands, not on the off-beat.
    static func puffs(at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return false }
        return !beat.isOffBeat
    }

    /// Whether the flowers bob up: on the off-beat, answering the volcano.
    static func bobs(at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return false }
        return beat.isOffBeat
    }

    /// Whether a firefly glows: all of them while the music stops, every other one in turn on
    /// each beat while it plays.
    static func isLit(firefly index: Int, at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return true }
        return (index + beat.number).isMultiple(of: 2)
    }
}
