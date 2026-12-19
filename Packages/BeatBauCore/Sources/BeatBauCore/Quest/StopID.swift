import Foundation

/// Stable identifier of a stop on a world's path (F21). It is persisted (the stops a child has
/// passed, `quest.json`), so an existing value must never be renamed. A string struct like
/// `RivalID`, so a stop from a newer app version survives a load and a save.
public struct StopID: RawRepresentable, Hashable, Sendable, Codable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// Rebuild the champion's phrase on the answer train.
    public static let copy = StopID(rawValue: "copy")
    /// Drum along while the champion dances.
    public static let groove = StopID(rawValue: "groove")

    public init(from decoder: any Decoder) throws {
        rawValue = try decoder.singleValueContainer().decode(String.self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}
