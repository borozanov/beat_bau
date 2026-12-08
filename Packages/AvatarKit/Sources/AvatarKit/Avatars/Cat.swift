import SwiftUI

/// The cat, standing up to dance on the shared humanoid skeleton, so it dances every move.
/// Its black and white fur stays as it is; the colours the child picks are its dress and the bow
/// on its head, the same colours as everyone's in the same order, so the colour stays when the
/// child switches dancer.
extension AvatarDefinition {
    static let cat = AvatarDefinition(
        id: .cat,
        label: localized("avatar.cat"),
        figure: .cat(CatLook(
            fur: Color(red: 0.16, green: 0.15, blue: 0.18),
            white: Color(red: 0.97, green: 0.96, blue: 0.94),
            nose: Color(red: 0.96, green: 0.62, blue: 0.68)
        )),
        motion: .standard,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
