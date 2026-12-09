import SwiftUI

/// The robot, on the shared humanoid skeleton like everyone else, so it dances every move.
/// Its silver metal and its screen face stay as they are; the colours the child picks are its
/// body and its lights (the heart on its chest and the bulb on its antenna), the same colours as
/// everyone's in the same order, so the colour stays when the child switches dancer.
extension AvatarDefinition {
    static let robot = AvatarDefinition(
        id: .robot,
        label: localized("avatar.robot"),
        figure: .robot(RobotLook(
            metal: Color(red: 0.75, green: 0.79, blue: 0.84),
            bolts: Color(red: 0.44, green: 0.48, blue: 0.56),
            screen: Color(red: 0.14, green: 0.17, blue: 0.27),
            glow: Color(red: 0.47, green: 0.91, blue: 1.00)
        )),
        motion: .standard,
        defaultSkin: .sunny,
        otherSkins: Skin.sharedOthers
    )
}
