import SwiftUI

/// The penguin (F15), Ice's champion, standing on the shared humanoid skeleton like everyone else,
/// so it dances every move, plus its own waddle. Its coat, belly, beak and feet stay black, white
/// and orange; the colours the child picks are its knitted bobble hat and scarf, the same colours as
/// everyone's in the same order, so the colour stays when the child switches dancer. A penguin in
/// the skin's colours would read as a chick in yellow.
extension AvatarDefinition {
    static let penguin = AvatarDefinition(
        id: .penguin,
        label: localized("avatar.penguin"),
        figure: .penguin(PenguinLook(
            coat: Color(red: 0.20, green: 0.24, blue: 0.34),
            outline: Color(red: 0.09, green: 0.10, blue: 0.16),
            belly: Color(red: 0.98, green: 0.98, blue: 0.99),
            beak: Color(red: 0.98, green: 0.52, blue: 0.12),
            cheeks: Color(red: 0.96, green: 0.65, blue: 0.71)
        )),
        motion: .penguin,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
