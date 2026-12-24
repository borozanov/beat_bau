import AvatarKit
import Foundation

/// Which avatars the child can dance as (docs/ARCHITECTURE.md §5). It is app state, not
/// AvatarKit state: AvatarKit only describes what exists. Injected into `DancerStore`.
@MainActor
public protocol AvatarOwnership: AnyObject {
    func owns(_ avatar: AvatarID) -> Bool
}

/// The avatars the child owns from two sources: the starters, everyone's from the first launch,
/// and the avatars earned by beating a rival in Dance-Off Quest (F18). Reads the shared
/// `QuestBook`, so a win shows the moment it is recorded. Purchases, the third source, come later.
@MainActor
public final class OwnedAvatars: AvatarOwnership {
    /// Every child's avatars from the first launch. The dino and the penguin are not among them:
    /// they are the jungle's and Ice's champions, locked until beaten (D16). The gingerbread man is
    /// one only until Candy, his world, locks him (F25).
    nonisolated public static let starters: Set<AvatarID> = [.bau, .boy, .girl, .dog, .cat, .robot, .gingerbread]
    /// The rivals a child can beat, each giving its `reward` avatar: the worlds' champions (F21).
    nonisolated public static let rivals: [RivalScript] = WorldPath.alpha.champions

    private let book: QuestBook

    public init(book: QuestBook) {
        self.book = book
    }

    public func owns(_ avatar: AvatarID) -> Bool {
        Self.starters.contains(avatar)
            || Self.rivals.contains { $0.reward == avatar && book.hasBeaten($0.rival) }
    }
}
