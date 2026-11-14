import SwiftUI

/// Shared sizes and colours. Touch targets never go below `minTouch`.
enum Theme {
    static let minTouch: CGFloat = 60
    static let maxCardHeight: CGFloat = 96
    static let spacing: CGFloat = 10
    static let cardCorner: CGFloat = 18
    static let panelCorner: CGFloat = 24
    static let labelSize: CGFloat = 15
    static let emojiSize: CGFloat = 34
    static let iconSize: CGFloat = 26

    static let background = Color(red: 1.0, green: 0.97, blue: 0.90)
    static let panel = Color.white.opacity(0.7)
    static let ink = Color(red: 0.20, green: 0.16, blue: 0.30)
    static let highlight = Color(red: 1.0, green: 0.78, blue: 0.10)
    static let accent = Color(red: 0.45, green: 0.30, blue: 0.85)
    static let emptySlot = Color(red: 0.90, green: 0.87, blue: 0.95)

    static func label(_ size: CGFloat = labelSize) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }
}

extension MoveID {
    var label: LocalizedStringKey {
        switch self {
        case .clap: "move.clap"
        case .jump: "move.jump"
        case .spin: "move.spin"
        case .stomp: "move.stomp"
        case .wave: "move.wave"
        case .sway: "move.sway"
        case .stepTouch: "move.stepTouch"
        case .shake: "move.shake"
        }
    }

    var tint: Color {
        switch self {
        case .clap: Color(red: 1.00, green: 0.80, blue: 0.36)
        case .jump: Color(red: 0.62, green: 0.87, blue: 0.48)
        case .spin: Color(red: 0.52, green: 0.80, blue: 0.98)
        case .stomp: Color(red: 1.00, green: 0.66, blue: 0.55)
        case .wave: Color(red: 0.99, green: 0.74, blue: 0.86)
        case .sway: Color(red: 0.56, green: 0.88, blue: 0.80)
        case .stepTouch: Color(red: 0.78, green: 0.72, blue: 0.98)
        case .shake: Color(red: 1.00, green: 0.88, blue: 0.45)
        }
    }
}

extension CharacterColor {
    var body: Color {
        switch self {
        case .sunny: Color(red: 1.00, green: 0.72, blue: 0.16)
        case .berry: Color(red: 0.93, green: 0.36, blue: 0.60)
        case .ocean: Color(red: 0.20, green: 0.62, blue: 0.90)
        }
    }

    var limb: Color {
        switch self {
        case .sunny: Color(red: 0.93, green: 0.55, blue: 0.08)
        case .berry: Color(red: 0.78, green: 0.24, blue: 0.48)
        case .ocean: Color(red: 0.12, green: 0.46, blue: 0.74)
        }
    }

    var label: LocalizedStringKey {
        switch self {
        case .sunny: "color.sunny"
        case .berry: "color.berry"
        case .ocean: "color.ocean"
        }
    }
}
