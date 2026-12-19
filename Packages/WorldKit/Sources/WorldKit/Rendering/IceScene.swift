/// What the ice world's backdrop shows when: which part wakes with which layer, and how the parts
/// move on the beat (D16, F21). Pure, so the rules are unit-tested; `IceBackdrop` only draws them.
/// The story: the northern lights went dark, and the child's dancing brings them back.
enum IceScene {
    /// The parts of the backdrop that wake up, each with one layer of the music.
    enum Part: CaseIterable {
        /// The icy mountains, the sea and its icebergs: the bass.
        case ice
        /// The northern lights: the drums.
        case aurora
        /// The stars: the tune.
        case stars
        /// The snowflakes: the chimes.
        case snow

        var layer: WorldLayers {
            switch self {
            case .ice: .bass
            case .aurora: .drums
            case .stars: .melody
            case .snow: .sparkle
            }
        }
    }

    static let starCount = 9
    static let snowflakeCount = 8
    /// How many groups the stars twinkle in, one group on each beat.
    static let starGroups = 3

    /// Whether a part shows its colours: when its layer plays.
    static func isAwake(_ part: Part, in layers: WorldLayers) -> Bool {
        layers.contains(part.layer)
    }

    /// How much of the world is awake, from 0 (asleep, grey) to 1 (every layer): the sky's colour.
    static func awakeness(of layers: WorldLayers) -> Double {
        let awake = Part.allCases.filter { isAwake($0, in: layers) }.count
        return Double(awake) / Double(Part.allCases.count)
    }

    /// Whether the icebergs rise in the water: on the off-beat, answering the kick.
    static func bobs(at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return false }
        return beat.isOffBeat
    }

    /// Whether the northern lights flare: as each beat lands, not on the off-beat or while still.
    static func flares(at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return false }
        return !beat.isOffBeat
    }

    /// Whether a star twinkles: none while the music stops, then one group of them on each beat, in
    /// turn, held through the off-beat.
    static func twinkles(star index: Int, at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return false }
        return (index + beat.number).isMultiple(of: starGroups)
    }

    /// Which way the snow drifts: straight down while the music stops, then to one side on one
    /// beat and to the other on the next, held through the off-beat.
    static func drift(at cue: SceneCue) -> Double {
        guard case let .beat(beat) = cue else { return 0 }
        return beat.number.isMultiple(of: 2) ? 1 : -1
    }
}
