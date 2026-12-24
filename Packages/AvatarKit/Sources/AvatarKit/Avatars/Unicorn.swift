import SwiftUI

/// The unicorn (F16), the champion of Clouds, standing on the shared humanoid skeleton like everyone
/// else, so it dances every move, plus its own gallop. Its white coat, golden horn and rainbow mane
/// and tail always stay: Clouds is the world of the rainbow, and a mane in one colour would read as a
/// pony's. The colours the child picks are the star round its neck and its hooves, the same colours
/// as everyone's in the same order, so the colour stays when the child switches dancer.
extension AvatarDefinition {
    static let unicorn = AvatarDefinition(
        id: .unicorn,
        label: localized("avatar.unicorn"),
        figure: .unicorn(UnicornLook(
            coat: Color(red: 1.00, green: 0.99, blue: 1.00),
            outline: Color(red: 0.72, green: 0.68, blue: 0.84),
            belly: Color(red: 0.97, green: 0.94, blue: 1.00),
            muzzle: Color(red: 1.00, green: 0.91, blue: 0.93),
            nostrils: Color(red: 0.86, green: 0.58, blue: 0.70),
            innerEar: Color(red: 1.00, green: 0.80, blue: 0.86),
            cheeks: Color(red: 1.00, green: 0.69, blue: 0.77),
            horn: Color(red: 1.00, green: 0.80, blue: 0.30),
            hornGroove: Color(red: 0.90, green: 0.60, blue: 0.14),
            rainbow: [
                Color(red: 0.98, green: 0.45, blue: 0.58),
                Color(red: 1.00, green: 0.70, blue: 0.36),
                Color(red: 1.00, green: 0.87, blue: 0.42),
                Color(red: 0.50, green: 0.83, blue: 0.62),
                Color(red: 0.46, green: 0.72, blue: 0.97),
                Color(red: 0.72, green: 0.56, blue: 0.95),
            ],
            hairOutline: Color(red: 0.62, green: 0.47, blue: 0.82)
        )),
        motion: .unicorn,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
