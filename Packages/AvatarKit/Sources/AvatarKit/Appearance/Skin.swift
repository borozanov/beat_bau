import SwiftUI

/// How an avatar is painted: the colours a picker can change. Where each colour goes is the
/// figure's business (see `Figure`); part artwork and accessories come later.
struct Skin: Equatable, Sendable {
    let id: SkinID
    let label: LocalizedStringResource
    /// The main colour, also the picker swatch: Bau's body, the boy's T-shirt, the girl's dress.
    let primary: Color
    /// The second colour: Bau's arms and legs, the boy's shorts, the girl's sash and hair ties.
    let secondary: Color
    /// Eyes and smile.
    let ink: Color
    /// A darker shade of the main colour, for the thin edge round clothes (I-034). It is
    /// the second colour unless a skin swaps that for something else (the boy's shorts), which
    /// keeps the shade.
    let shade: Color

    init(id: SkinID, label: LocalizedStringResource, primary: Color, secondary: Color, ink: Color, shade: Color? = nil) {
        self.id = id
        self.label = label
        self.primary = primary
        self.secondary = secondary
        self.ink = ink
        self.shade = shade ?? secondary
    }

    /// The same skin with another second colour, for example the boy's shorts. The shade stays.
    func with(secondary: Color) -> Skin {
        Skin(id: id, label: label, primary: primary, secondary: secondary, ink: ink, shade: shade)
    }
}

/// What the app needs to offer a skin in a picker.
public struct SkinInfo: Identifiable, Equatable, Sendable {
    public let id: SkinID
    public let label: LocalizedStringResource
    /// The colour to show in a picker swatch.
    public let swatch: Color
}

/// What the app needs to know about an avatar.
public struct AvatarInfo: Identifiable, Sendable {
    public let id: AvatarID
    /// The avatar's name, for VoiceOver in a dancer picker. Never shown as text.
    public let label: LocalizedStringResource
    /// In picker order.
    public let skins: [SkinInfo]
    public let defaultSkin: SkinID
}

extension SkinID {
    public static let sunny = SkinID(rawValue: "sunny")
    public static let berry = SkinID(rawValue: "berry")
    public static let ocean = SkinID(rawValue: "ocean")
    public static let leaf = SkinID(rawValue: "leaf")
    public static let grape = SkinID(rawValue: "grape")
    public static let pebble = SkinID(rawValue: "pebble")
}

// MARK: - The shared colours

/// The six colours every avatar offers so far (yellow, pink, blue, green, purple, grey), in the
/// same picker order, so the chosen colour stays when the child switches dancer. The second colour is a darker shade of the first;
/// an avatar can swap it (the boy's shorts).
extension Skin {
    static let ink = Color(red: 0.20, green: 0.16, blue: 0.30)

    static let sunny = Skin(
        id: .sunny,
        label: localized("skin.sunny"),
        primary: Color(red: 1.00, green: 0.72, blue: 0.16),
        secondary: Color(red: 0.93, green: 0.55, blue: 0.08),
        ink: ink
    )
    static let berry = Skin(
        id: .berry,
        label: localized("skin.berry"),
        primary: Color(red: 0.93, green: 0.36, blue: 0.60),
        secondary: Color(red: 0.78, green: 0.24, blue: 0.48),
        ink: ink
    )
    static let ocean = Skin(
        id: .ocean,
        label: localized("skin.ocean"),
        primary: Color(red: 0.20, green: 0.62, blue: 0.90),
        secondary: Color(red: 0.12, green: 0.46, blue: 0.74),
        ink: ink
    )
    static let leaf = Skin(
        id: .leaf,
        label: localized("skin.leaf"),
        primary: Color(red: 0.36, green: 0.74, blue: 0.32),
        secondary: Color(red: 0.23, green: 0.57, blue: 0.22),
        ink: ink
    )
    static let grape = Skin(
        id: .grape,
        label: localized("skin.grape"),
        primary: Color(red: 0.60, green: 0.42, blue: 0.85),
        secondary: Color(red: 0.45, green: 0.29, blue: 0.70),
        ink: ink
    )
    static let pebble = Skin(
        id: .pebble,
        label: localized("skin.pebble"),
        primary: Color(red: 0.62, green: 0.64, blue: 0.68),
        secondary: Color(red: 0.45, green: 0.47, blue: 0.52),
        ink: ink
    )

    /// The shared colours after the default (`sunny`), in picker order. An avatar that offers
    /// the shared colours as they are uses `.sunny` as its default skin and these as the others.
    static let sharedOthers: [Skin] = [.berry, .ocean, .leaf, .grape, .pebble]
}
