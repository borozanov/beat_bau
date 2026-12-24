import Foundation

/// A world as a picker or a map shows it. Its look and sound are drawn and rendered from its ID.
public struct WorldInfo: Identifiable, Sendable {
    public let id: WorldID
    /// The world's name, for VoiceOver only: the app shows no text but move labels.
    public let label: LocalizedStringResource

    init(id: WorldID, label: LocalizedStringResource) {
        self.id = id
        self.label = label
    }
}

/// Every world this version knows, in order: the studio first, then the worlds in the order a
/// child walks them.
public enum WorldCatalog {
    public static let all: [WorldInfo] = [
        WorldInfo(id: .studio, label: localized("world.studio")),
        WorldInfo(id: .jungle, label: localized("world.jungle")),
        WorldInfo(id: .ice, label: localized("world.ice")),
        WorldInfo(id: .candy, label: localized("world.candy")),
        WorldInfo(id: .clouds, label: localized("world.clouds")),
    ]

    /// The world with this ID, or `nil` for one this version doesn't know.
    public static func info(for world: WorldID) -> WorldInfo? {
        all.first { $0.id == world }
    }
}

/// A string from this package's own string catalog (not the app's).
func localized(_ key: String.LocalizationValue) -> LocalizedStringResource {
    LocalizedStringResource(key, bundle: .atURL(Bundle.module.bundleURL))
}
