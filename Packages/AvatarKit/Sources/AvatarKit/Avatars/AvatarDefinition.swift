import Foundation

/// Everything that makes one avatar: who it is, how it dances and how it can be painted.
struct AvatarDefinition: Sendable {
    let id: AvatarID
    let motion: MotionSet
    /// The skin used when none is chosen, or the chosen one doesn't exist. Always first in a picker.
    let defaultSkin: Skin
    /// The other skins, in picker order.
    let otherSkins: [Skin]

    var skins: [Skin] { [defaultSkin] + otherSkins }

    /// The skin to paint; the default skin if this avatar has no skin with that ID.
    func skin(_ id: SkinID) -> Skin {
        skins.first { $0.id == id } ?? defaultSkin
    }

    var info: AvatarInfo {
        AvatarInfo(
            id: id,
            skins: skins.map { SkinInfo(id: $0.id, label: $0.label, swatch: $0.body) },
            defaultSkin: defaultSkin.id
        )
    }
}

/// All avatars that ship with the app. Owning one is app state; this only says what exists.
public enum AvatarCatalog {
    static let definitions: [AvatarDefinition] = [.bau]

    /// The avatar, or `nil` if this app version doesn't know it.
    public static func info(for id: AvatarID) -> AvatarInfo? {
        definition(for: id)?.info
    }

    static func definition(for id: AvatarID) -> AvatarDefinition? {
        definitions.first { $0.id == id }
    }
}
