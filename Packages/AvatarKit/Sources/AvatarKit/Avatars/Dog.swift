import SwiftUI

/// The dog, standing up to dance on the shared humanoid skeleton, so it dances every move.
/// Its fur stays as it is; the colours the child picks are its T-shirt and neckerchief, the same
/// colours as everyone's in the same order, so the colour stays when the child switches dancer.
extension AvatarDefinition {
    static let dog = AvatarDefinition(
        id: .dog,
        label: localized("avatar.dog"),
        figure: .dog(DogLook(
            fur: Color(red: 0.86, green: 0.64, blue: 0.38),
            markings: Color(red: 0.48, green: 0.30, blue: 0.17),
            muzzle: Color(red: 0.99, green: 0.94, blue: 0.84)
        )),
        motion: .standard,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
