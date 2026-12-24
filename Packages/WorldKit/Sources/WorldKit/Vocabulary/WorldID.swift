import Foundation

/// Stable identifier of a world, and of the place it gives the studio (D16). It is persisted (the
/// studio's place, a world's progress), so an existing value must never be renamed. A string
/// struct like `AvatarID`, so a world from a newer app version survives a load and a save.
public struct WorldID: RawRepresentable, Hashable, Sendable, Codable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// The studio: today's stage and today's beat. Not a world to battle in, the place every
    /// child starts in.
    public static let studio = WorldID(rawValue: "studio")
    /// The jungle, the first world: Rex the dino's (F21).
    public static let jungle = WorldID(rawValue: "jungle")
    /// Ice, the second world: the penguin's (F21).
    public static let ice = WorldID(rawValue: "ice")
    /// Candy, the third world: the gingerbread man's (F25).
    public static let candy = WorldID(rawValue: "candy")
    /// Clouds, the fourth world: the unicorn's (F16).
    public static let clouds = WorldID(rawValue: "clouds")

    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}
