import AvatarKit
import Foundation
import WorldKit

/// The child's dancer: which avatar dances every routine, in which skin, and where: the place
/// the studio dances in (F22), a backdrop with its world's sound. It belongs to the whole app,
/// not to a routine (docs/ARCHITECTURE.md §5).
public struct DancerSelection: Equatable, Sendable {
    public var avatar: AvatarID
    public var skin: SkinID
    public var place: WorldID

    public init(avatar: AvatarID, skin: SkinID, place: WorldID = .studio) {
        self.avatar = avatar
        self.skin = skin
        self.place = place
    }

    /// The dancer every child starts with: the starter avatar in its default skin, in the studio.
    public static let starter = DancerSelection(avatar: .bau, skin: .sunny)

    /// A selection this app version can show: an unknown avatar becomes the starter, a skin the
    /// avatar doesn't have becomes that avatar's default skin, and an unknown place the studio.
    public func resolved() -> DancerSelection {
        let place = WorldCatalog.info(for: place) == nil ? WorldID.studio : place
        guard let info = AvatarCatalog.info(for: avatar) else {
            return DancerSelection(avatar: Self.starter.avatar, skin: Self.starter.skin, place: place)
        }
        guard info.skins.contains(where: { $0.id == skin }) else {
            return DancerSelection(avatar: avatar, skin: info.defaultSkin, place: place)
        }
        return DancerSelection(avatar: avatar, skin: skin, place: place)
    }
}
