/// What Candy's backdrop shows when: which part belongs to which layer of the music, and how the
/// parts move on the beat (D16, F25). Pure, so the rules are unit-tested; `CandyBackdrop` only
/// draws them. Every part answers something a child hears: the lollipops nod to the kick, the
/// gumdrops hop one after the other like the pops of the tune, and the sprinkles pop like its fizz.
enum CandyScene {
    /// The parts of the backdrop, each in colour with one layer of the music.
    enum Part: CaseIterable {
        /// The striped candy hills, the clouds of candy floss and the icing on the ground: the bass.
        case hills
        /// The lollipops: the drums.
        case lollipops
        /// The gumdrops on the icing: the tune.
        case gumdrops
        /// The sprinkles in the air: the fizz.
        case sprinkles

        var layer: WorldLayers {
            switch self {
            case .hills: .bass
            case .lollipops: .drums
            case .gumdrops: .melody
            case .sprinkles: .sparkle
            }
        }
    }

    static let gumdropCount = 4
    static let sprinkleCount = 12
    /// How many groups the sprinkles pop in, one group on each beat.
    static let sprinkleGroups = 3

    /// Whether a part shows its colours: when its layer plays.
    static func isAwake(_ part: Part, in layers: WorldLayers) -> Bool {
        layers.contains(part.layer)
    }

    /// How much of the world is in colour, from 0 (asleep, grey) to 1 (every layer): the sky's colour.
    static func awakeness(of layers: WorldLayers) -> Double {
        let awake = Part.allCases.filter { isAwake($0, in: layers) }.count
        return Double(awake) / Double(Part.allCases.count)
    }

    /// Whether the lollipops dip: as each beat lands, like a head nodding to the music; they rise
    /// again on the off-beat.
    static func dips(at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue else { return false }
        return !beat.isOffBeat
    }

    /// Which way the lollipops lean: upright while the music stops, then to one side on one beat
    /// and to the other on the next, held through the off-beat.
    static func lean(at cue: SceneCue) -> Double {
        guard case let .beat(beat) = cue else { return 0 }
        return beat.number.isMultiple(of: 2) ? 1 : -1
    }

    /// Whether a gumdrop hops: one after the other, one as each beat lands, down again on the
    /// off-beat; none while the music stops.
    static func hops(gumdrop index: Int, at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue, !beat.isOffBeat else { return false }
        return beat.number % gumdropCount == index
    }

    /// Whether a sprinkle pops: one group of them as each beat lands, in turn; none while the
    /// music stops.
    static func pops(sprinkle index: Int, at cue: SceneCue) -> Bool {
        guard case let .beat(beat) = cue, !beat.isOffBeat else { return false }
        return (index + beat.number).isMultiple(of: sprinkleGroups)
    }
}
