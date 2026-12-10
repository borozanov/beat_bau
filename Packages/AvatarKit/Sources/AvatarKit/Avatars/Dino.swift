import SwiftUI

/// The dino (F14), standing up to dance on the shared humanoid skeleton, so it dances every move,
/// plus its own roar. A cute baby dino, not a scary one. The colours the child picks are the dino
/// itself and its fins, bumps and tail plates, the same colours as everyone's in the same order, so
/// the colour stays when the child switches dancer. Its cream belly and pink cheeks stay.
extension AvatarDefinition {
    static let dino = AvatarDefinition(
        id: .dino,
        label: localized("avatar.dino"),
        figure: .dino(DinoLook(
            belly: Color(red: 1.00, green: 0.96, blue: 0.84),
            cheeks: Color(red: 0.96, green: 0.65, blue: 0.71)
        )),
        motion: .dino,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
