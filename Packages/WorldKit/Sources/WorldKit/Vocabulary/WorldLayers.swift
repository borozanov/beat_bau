/// The parts of a world that wake up as a child plays through it (D16): each is a layer of the
/// world's music and a part of its backdrop at once. A world starts asleep, with only its kick
/// drum; the studio always plays all of them.
public struct WorldLayers: OptionSet, Hashable, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let bass = WorldLayers(rawValue: 1 << 0)
    public static let drums = WorldLayers(rawValue: 1 << 1)
    public static let melody = WorldLayers(rawValue: 1 << 2)
    public static let sparkle = WorldLayers(rawValue: 1 << 3)

    /// A world fully awake: every layer.
    public static let all: WorldLayers = [.bass, .drums, .melody, .sparkle]
    /// A world asleep: no layer, only its kick drum.
    public static let asleep: WorldLayers = []
}
