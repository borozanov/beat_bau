/// What a performance should sound like: which world's sound, and how awake it is. The app hands
/// it to the transport with the clock; `WorldSound` turns it into samples.
public struct WorldMusic: Hashable, Sendable {
    public let world: WorldID
    public let layers: WorldLayers

    public init(world: WorldID, layers: WorldLayers) {
        self.world = world
        self.layers = layers
    }

    /// The studio's beat, as it has always sounded.
    public static let studio = WorldMusic(world: .studio, layers: .all)
}
