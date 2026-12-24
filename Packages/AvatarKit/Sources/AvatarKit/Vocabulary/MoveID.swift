import Foundation

/// Stable identifier of a dance move, as stored in every routine.
///
/// A struct rather than an enum on purpose: a move this app version doesn't know
/// (for example from a newer version) still decodes, survives a save and plays as idle,
/// instead of making the whole routine unreadable. Existing values must never be renamed.
public struct MoveID: RawRepresentable, Hashable, Sendable, Codable {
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

// MARK: - Core moves (every avatar dances these)

extension MoveID {
    public static let clap = MoveID(rawValue: "clap")
    public static let jump = MoveID(rawValue: "jump")
    public static let spin = MoveID(rawValue: "spin")
    public static let stomp = MoveID(rawValue: "stomp")
    public static let wave = MoveID(rawValue: "wave")
    public static let sway = MoveID(rawValue: "sway")
    public static let stepTouch = MoveID(rawValue: "stepTouch")
    public static let shake = MoveID(rawValue: "shake")
}

// MARK: - Special moves (each belongs to one avatar; the others dance its core fallback)

extension MoveID {
    /// The robot's own move: stiff arms at right angles, in sharp steps.
    public static let robotDance = MoveID(rawValue: "robotDance")
    /// The dino's own move: paws up beside its head, then a little stamp with the paws pushed out.
    public static let roar = MoveID(rawValue: "roar")
    /// The penguin's own move: flippers stiff at its sides, rocking from foot to foot.
    public static let waddle = MoveID(rawValue: "waddle")
    /// The gingerbread man's own move: stiff as a biscuit, tipping over one foot, then the other.
    public static let cookieHop = MoveID(rawValue: "cookieHop")
    /// The unicorn's own move: skipping with one knee high, then the other, its front hooves hanging down.
    public static let gallop = MoveID(rawValue: "gallop")
}
