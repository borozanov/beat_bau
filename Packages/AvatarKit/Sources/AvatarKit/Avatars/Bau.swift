import Foundation

/// The starter avatar every child owns from the first launch. Its skin IDs are the PoC's colour
/// names, so old saves migrate 1:1.
extension AvatarDefinition {
    static let bau = AvatarDefinition(
        id: .bau,
        label: localized("avatar.bau"),
        figure: .bau,
        motion: .standard,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
