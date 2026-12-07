import SwiftUI

/// What the app needs to show a move as a card. How an avatar dances it is internal.
public struct MoveInfo: Identifiable, Equatable, Sendable {
    public let id: MoveID
    /// The card picture. Emoji for now; artwork later.
    public let emoji: String
    public let label: LocalizedStringResource
    public let tint: Color
    /// The avatar this special move belongs to; `nil` for a core move every avatar dances.
    public let owner: AvatarID?
    /// For a special move: the core move other avatars dance instead.
    public let fallback: MoveID?

    public var isCore: Bool { owner == nil }
}

/// A problem that makes a catalog inconsistent. The standard catalog must have none.
enum CatalogIssue: Equatable {
    case duplicateID(MoveID)
    case missingFallback(MoveID)
    case fallbackIsNotCore(MoveID)
    case coreMoveHasFallback(MoveID)
}

/// All moves that exist, core and special.
public struct MoveCatalog: Sendable {
    public let moves: [MoveInfo]

    init(moves: [MoveInfo]) {
        self.moves = moves
    }

    /// The move, or `nil` if this app version doesn't know it.
    public func info(_ id: MoveID) -> MoveInfo? {
        moves.first { $0.id == id }
    }

    /// The card to show for a move; a "?" card for a move this app version doesn't know.
    public func card(for id: MoveID) -> MoveInfo {
        info(id) ?? Self.placeholder(for: id)
    }

    /// The moves the tray offers: every core move plus the dancer's own special moves.
    public func trayMoves(for dancer: AvatarID) -> [MoveInfo] {
        moves.filter { $0.isCore || $0.owner == dancer }
    }

    /// Consistency rules every catalog must follow (see docs/ARCHITECTURE.md §4.6).
    func issues() -> [CatalogIssue] {
        var issues: [CatalogIssue] = []
        var seen: Set<MoveID> = []
        for move in moves {
            if !seen.insert(move.id).inserted {
                issues.append(.duplicateID(move.id))
            }
            switch (move.isCore, move.fallback) {
            case (true, .some):
                issues.append(.coreMoveHasFallback(move.id))
            case (false, nil):
                issues.append(.missingFallback(move.id))
            case let (false, fallback?) where info(fallback)?.isCore != true:
                issues.append(.fallbackIsNotCore(move.id))
            default:
                break
            }
        }
        return issues
    }

    static func placeholder(for id: MoveID) -> MoveInfo {
        MoveInfo(
            id: id,
            emoji: "❓",
            label: localized("move.unknown"),
            tint: Color(red: 0.85, green: 0.85, blue: 0.88),
            owner: nil,
            fallback: nil
        )
    }
}

// MARK: - The standard catalog

extension MoveCatalog {
    public static let standard = MoveCatalog(moves: [
        core(.clap, "👏", localized("move.clap"), Color(red: 1.00, green: 0.80, blue: 0.36)),
        core(.jump, "🐸", localized("move.jump"), Color(red: 0.62, green: 0.87, blue: 0.48)),
        core(.spin, "🌀", localized("move.spin"), Color(red: 0.52, green: 0.80, blue: 0.98)),
        core(.stomp, "🦶", localized("move.stomp"), Color(red: 1.00, green: 0.66, blue: 0.55)),
        core(.wave, "👋", localized("move.wave"), Color(red: 0.99, green: 0.74, blue: 0.86)),
        core(.sway, "🌴", localized("move.sway"), Color(red: 0.56, green: 0.88, blue: 0.80)),
        core(.stepTouch, "👟", localized("move.stepTouch"), Color(red: 0.78, green: 0.72, blue: 0.98)),
        core(.shake, "🫨", localized("move.shake"), Color(red: 1.00, green: 0.88, blue: 0.45)),
    ])

    private static func core(_ id: MoveID, _ emoji: String, _ label: LocalizedStringResource, _ tint: Color) -> MoveInfo {
        MoveInfo(id: id, emoji: emoji, label: label, tint: tint, owner: nil, fallback: nil)
    }
}

/// A string from this package's own string catalog (not the app's).
func localized(_ key: String.LocalizationValue) -> LocalizedStringResource {
    LocalizedStringResource(key, bundle: .atURL(Bundle.module.bundleURL))
}
