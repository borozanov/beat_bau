/// What the backdrop of Clouds shows when: which part belongs to which layer of the music, and how
/// the parts move on the beat (D16, F16). Pure, so the rules are unit-tested; `CloudsBackdrop` only
/// draws them. Every part answers something a child hears: the clouds sink with the kick, the
/// rainbow lights one colour a beat, the sun turns with the tune, and the raindrops glint like the
/// bells.
enum CloudsScene {
    /// The parts of the backdrop, each in colour with one layer of the music.
    enum Part: CaseIterable {
        /// The clouds, in the sky and under the dancer's feet: the bass.
        case clouds
        /// The rainbow: the drums.
        case rainbow
        /// The sun: the tune.
        case sun
        /// The raindrops in the air: the bells.
        case raindrops

        var layer: WorldLayers {
            switch self {
            case .clouds: .bass
            case .rainbow: .drums
            case .sun: .melody
            case .raindrops: .sparkle
            }
        }
    }

    /// The colours of the rainbow, from the outside in.
    static let bandCount = 6
    static let raindropCount = 10
    /// How many groups the raindrops glint in, one group on each beat.
    static let raindropGroups = 3

    /// Whether a part shows its colours: when its layer plays.
    static func isAwake(_ part: Part, in layers: WorldLayers) -> Bool {
        layers.contains(part.layer)
    }

    /// How much of the world is in colour, from 0 (asleep, grey) to 1 (every layer): the sky's colour.
    static func awakeness(of layers: WorldLayers) -> Double {
        let awake = Part.allCases.filter { isAwake($0, in: layers) }.count
        return Double(awake) / Double(Part.allCases.count)
    }

    /// Whether the clouds sink a little: as each beat lands, like a pillow under a foot; they float
    /// up again on the off-beat.
    static func sinks(at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return false }
        return !beat.isOffBeat
    }

    /// Whether a colour of the rainbow lights up: one as each beat lands, from the outside in, and
    /// from the outside again; none while the music stops.
    static func lights(band index: Int, at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue, !beat.isOffBeat else { return false }
        return beat.number % bandCount == index
    }

    /// How many steps the sun has turned: one more with each beat, held through the off-beat.
    static func turns(at cue: SceneCue) -> Int {
        guard case let .beat(beat) = cue else { return 0 }
        return beat.number
    }

    /// Whether a raindrop glints: one group of them as each beat lands, in turn; none while the
    /// music stops.
    static func glints(raindrop index: Int, at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue, !beat.isOffBeat else { return false }
        return (index + beat.number).isMultiple(of: raindropGroups)
    }
}
