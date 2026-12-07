import AvatarKit
import Foundation

/// The child's dancer: which avatar dances every routine, and in which skin.
/// It belongs to the whole app, not to a routine (docs/ARCHITECTURE.md §5).
struct DancerSelection: Equatable, Sendable {
    var avatar: AvatarID
    var skin: SkinID

    /// The dancer every child starts with: the starter avatar in its default skin.
    static let starter = DancerSelection(avatar: .bau, skin: .sunny)

    /// A selection this app version can show: an unknown avatar becomes the starter,
    /// and a skin the avatar doesn't have becomes that avatar's default skin.
    func resolved() -> DancerSelection {
        guard let info = AvatarCatalog.info(for: avatar) else { return .starter }
        guard info.skins.contains(where: { $0.id == skin }) else {
            return DancerSelection(avatar: avatar, skin: info.defaultSkin)
        }
        return self
    }
}
