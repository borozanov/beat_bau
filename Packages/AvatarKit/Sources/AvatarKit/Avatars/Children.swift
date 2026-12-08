import SwiftUI

/// The boy and the girl: children on the shared humanoid skeleton, each with their own hair and
/// clothes. They dance the standard moves and offer the starter's colours in the same order,
/// so the chosen colour stays when the child switches dancer.
extension AvatarDefinition {
    static let boy = AvatarDefinition(
        id: .boy,
        label: localized("avatar.boy"),
        figure: .child(ChildLook(
            hair: .short,
            clothes: .shirtAndShorts,
            skinTone: Color(red: 0.76, green: 0.53, blue: 0.36),
            hairColor: Color(red: 0.19, green: 0.14, blue: 0.13),
            shoes: Color(red: 0.86, green: 0.24, blue: 0.22)
        )),
        motion: .standard,
        defaultSkin: Skin.sunny.with(secondary: Shorts.denim),
        otherSkins: [
            Skin.berry.with(secondary: Shorts.denim),
            Skin.ocean.with(secondary: Shorts.navy),
            Skin.leaf.with(secondary: Shorts.denim),
            Skin.grape.with(secondary: Shorts.denim),
            Skin.pebble.with(secondary: Shorts.denim),
        ]
    )

    static let girl = AvatarDefinition(
        id: .girl,
        label: localized("avatar.girl"),
        figure: .child(ChildLook(
            hair: .pigtails,
            clothes: .dress,
            skinTone: Color(red: 0.93, green: 0.72, blue: 0.56),
            hairColor: Color(red: 0.56, green: 0.30, blue: 0.14),
            shoes: Color(red: 0.36, green: 0.24, blue: 0.44)
        )),
        motion: .standard,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}

/// The boy's shorts. Navy with the blue T-shirt, where denim would blend in.
private enum Shorts {
    static let denim = Color(red: 0.26, green: 0.42, blue: 0.70)
    static let navy = Color(red: 0.17, green: 0.23, blue: 0.44)
}
