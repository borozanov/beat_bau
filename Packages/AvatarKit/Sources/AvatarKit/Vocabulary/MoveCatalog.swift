import SwiftUI

/// How many counts a move lasts on the train (F20). A long move is one card over a pair of counts
/// (1–2, 3–4, 5–6, 7–8), danced over two beats.
public enum MoveLength: Int, Codable, CaseIterable, Sendable {
    case one = 1
    case two = 2

    /// The counts it covers.
    public var counts: Int { rawValue }
}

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
    /// How many counts the move lasts (F20).
    public let length: MoveLength

    init(
        id: MoveID,
        emoji: String,
        label: LocalizedStringResource,
        tint: Color,
        owner: AvatarID?,
        fallback: MoveID?,
        length: MoveLength = .one
    ) {
        self.id = id
        self.emoji = emoji
        self.label = label
        self.tint = tint
        self.owner = owner
        self.fallback = fallback
        self.length = length
    }

    public var isCore: Bool { owner == nil }

    /// The avatar whose small badge a card for this move shows while `dancer` dances it: the
    /// move's owner when it is a special move of another avatar, so the child sees whose move it
    /// is; `nil` for a core move or the dancer's own move (docs/ARCHITECTURE.md §4.7).
    public func badge(for dancer: AvatarID) -> AvatarID? {
        guard let owner, owner != dancer else { return nil }
        return owner
    }
}

/// A problem that makes a catalog inconsistent. The standard catalog must have none.
enum CatalogIssue: Equatable {
    case duplicateID(MoveID)
    case missingFallback(MoveID)
    case fallbackIsNotCore(MoveID)
    case coreMoveHasFallback(MoveID)
    /// Another avatar dances the fallback in the special move's place, so both must last as
    /// many counts (F20).
    case fallbackLengthDiffers(MoveID)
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
            case let (false, fallback?) where info(fallback)?.length != move.length:
                issues.append(.fallbackLengthDiffers(move.id))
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
        // Long (F20): a jump needs time to land, and a whole turn in one count was too fast to follow
        // (owner, 2026-12-15). Up on the first count, a "ta-da" landing on the second; the spin turns
        // once over both.
        core(.jump, "🐸", localized("move.jump"), Color(red: 0.62, green: 0.87, blue: 0.48), length: .two),
        core(.spin, "🌀", localized("move.spin"), Color(red: 0.52, green: 0.80, blue: 0.98), length: .two),
        core(.stomp, "🦶", localized("move.stomp"), Color(red: 1.00, green: 0.66, blue: 0.55)),
        // Long (F20): a wave over one count was too short for young children (owner, 2026-12-14).
        core(.wave, "👋", localized("move.wave"), Color(red: 0.99, green: 0.74, blue: 0.86), length: .two),
        core(.sway, "🌴", localized("move.sway"), Color(red: 0.56, green: 0.88, blue: 0.80)),
        core(.stepTouch, "👟", localized("move.stepTouch"), Color(red: 0.78, green: 0.72, blue: 0.98)),
        // Long (F20): a shake keeps going, and over one count it was over before a child joined in (owner, 2026-12-14).
        core(.shake, "🫨", localized("move.shake"), Color(red: 1.00, green: 0.88, blue: 0.45), length: .two),
        // Long because its stand-in, the shake, is: a card keeps its length whoever dances it.
        special(
            .robotDance, "🤖", localized("move.robotDance"), Color(red: 0.74, green: 0.82, blue: 0.92),
            owner: .robot, fallback: .shake, length: .two
        ),
        special(
            .roar, "🦖", localized("move.roar"), Color(red: 0.55, green: 0.83, blue: 0.58),
            owner: .dino, fallback: .stomp
        ),
        // One count, like its stand-in, the sway: each card rocks onto one foot (F15).
        special(
            .waddle, "🐧", localized("move.waddle"), Color(red: 0.80, green: 0.91, blue: 1.00),
            owner: .penguin, fallback: .sway
        ),
        // Two counts, like its stand-in, the jump: a hop over one foot, then over the other (F25).
        special(
            .cookieHop, "🍪", localized("move.cookieHop"), Color(red: 0.93, green: 0.77, blue: 0.58),
            owner: .gingerbread, fallback: .jump, length: .two
        ),
        // Two counts, like its stand-in, the jump: a skip with one knee high, then with the other (F16).
        special(
            .gallop, "🦄", localized("move.gallop"), Color(red: 0.90, green: 0.82, blue: 1.00),
            owner: .unicorn, fallback: .jump, length: .two
        ),
    ])

    private static func core(
        _ id: MoveID,
        _ emoji: String,
        _ label: LocalizedStringResource,
        _ tint: Color,
        length: MoveLength = .one
    ) -> MoveInfo {
        MoveInfo(id: id, emoji: emoji, label: label, tint: tint, owner: nil, fallback: nil, length: length)
    }

    /// A move of one avatar's own; every other avatar dances `fallback`, a core move, instead.
    private static func special(
        _ id: MoveID,
        _ emoji: String,
        _ label: LocalizedStringResource,
        _ tint: Color,
        owner: AvatarID,
        fallback: MoveID,
        length: MoveLength = .one
    ) -> MoveInfo {
        MoveInfo(id: id, emoji: emoji, label: label, tint: tint, owner: owner, fallback: fallback, length: length)
    }
}

/// A string from this package's own string catalog (not the app's).
func localized(_ key: String.LocalizationValue) -> LocalizedStringResource {
    LocalizedStringResource(key, bundle: .atURL(Bundle.module.bundleURL))
}
