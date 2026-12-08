import AvatarKit
import Foundation

/// The child's dancer: which avatar dances every routine, and in which skin.
/// It belongs to the whole app, not to a routine (docs/ARCHITECTURE.md §5).
public struct DancerSelection: Equatable, Sendable {
    public var avatar: AvatarID
    public var skin: SkinID

    public init(avatar: AvatarID, skin: SkinID) {
        self.avatar = avatar
        self.skin = skin
    }

    /// The dancer every child starts with: the starter avatar in its default skin.
    public static let starter = DancerSelection(avatar: .bau, skin: .sunny)

    /// A selection this app version can show: an unknown avatar becomes the starter,
    /// and a skin the avatar doesn't have becomes that avatar's default skin.
    public func resolved() -> DancerSelection {
        guard let info = AvatarCatalog.info(for: avatar) else { return .starter }
        guard info.skins.contains(where: { $0.id == skin }) else {
            return DancerSelection(avatar: avatar, skin: info.defaultSkin)
        }
        return self
    }
}
