import SwiftUI

/// The gingerbread man (F25), Candy's champion, on the shared humanoid skeleton like everyone else,
/// so he dances every move, plus his own Cookie Hop. The biscuit and its icing stay; the colours
/// the child picks are his bow tie and buttons, the same colours as everyone's in the same order,
/// so the colour stays when the child switches dancer.
extension AvatarDefinition {
    static let gingerbread = AvatarDefinition(
        id: .gingerbread,
        label: localized("avatar.gingerbread"),
        figure: .gingerbread(GingerbreadLook(
            biscuit: Color(red: 0.81, green: 0.54, blue: 0.29),
            crust: [
                Color(red: 0.64, green: 0.37, blue: 0.16),
                Color(red: 0.71, green: 0.43, blue: 0.20),
                Color(red: 0.77, green: 0.49, blue: 0.25)
            ],
            edge: Color(red: 0.48, green: 0.26, blue: 0.11),
            spice: Color(red: 0.55, green: 0.31, blue: 0.13),
            crumb: Color(red: 0.92, green: 0.70, blue: 0.44),
            icing: Color(red: 1.00, green: 0.98, blue: 0.94),
            cheeks: Color(red: 0.95, green: 0.55, blue: 0.50)
        )),
        motion: .gingerbread,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
