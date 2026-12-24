import Foundation

/// Stable identifier of a Quest rival (F18). It will be persisted (the rivals a child has beaten,
/// `quest.json`), so an existing value must never be renamed. A string struct like `AvatarID`, so
/// a rival from a newer app version survives a load and a save.
public struct RivalID: RawRepresentable, Hashable, Sendable, Codable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// Rex, the dino: the first rival.
    public static let dino = RivalID(rawValue: "dino")
    /// The penguin: Ice's champion, the second rival (F21).
    public static let penguin = RivalID(rawValue: "penguin")
    /// The gingerbread man: Candy's champion, the third rival (F25).
    public static let gingerbread = RivalID(rawValue: "gingerbread")
    /// The unicorn: Clouds' champion, the fourth rival (F16).
    public static let unicorn = RivalID(rawValue: "unicorn")

    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}
