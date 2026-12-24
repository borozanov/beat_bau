import Foundation

/// Stable identifier of an avatar. It is persisted (the child's dancer, shared dances),
/// so an existing value must never be renamed; retire it with a migration instead.
public struct AvatarID: RawRepresentable, Hashable, Sendable, Codable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// The starter avatar every child owns from the first launch.
    public static let bau = AvatarID(rawValue: "bau")
    public static let boy = AvatarID(rawValue: "boy")
    public static let girl = AvatarID(rawValue: "girl")
    public static let dog = AvatarID(rawValue: "dog")
    public static let cat = AvatarID(rawValue: "cat")
    public static let robot = AvatarID(rawValue: "robot")
    public static let dino = AvatarID(rawValue: "dino")
    public static let penguin = AvatarID(rawValue: "penguin")
    public static let gingerbread = AvatarID(rawValue: "gingerbread")
    public static let unicorn = AvatarID(rawValue: "unicorn")

    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

/// Stable identifier of a skin. Persisted like `AvatarID`, with the same renaming rule.
public struct SkinID: RawRepresentable, Hashable, Sendable, Codable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}
