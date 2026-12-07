import SwiftUI

/// How an avatar is painted. A palette for now; part artwork and accessories later.
struct Skin: Equatable, Sendable {
    let id: SkinID
    let label: LocalizedStringResource
    let body: Color
    let limb: Color
    /// Eyes and smile.
    let ink: Color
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
    /// In picker order.
    public let skins: [SkinInfo]
    public let defaultSkin: SkinID
}

extension SkinID {
    public static let sunny = SkinID(rawValue: "sunny")
    public static let berry = SkinID(rawValue: "berry")
    public static let ocean = SkinID(rawValue: "ocean")
}
