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

    // The train and the shelf (I-015): two different things, not one grid with a line between.
    /// A wagon's body, around the card it carries.
    static let wagon = emptySlot
    /// An empty wagon: a plain white inside (it hides the top of the wheels) and a dashed
    /// outline that says "a card goes here".
    static let emptyWagon = Color.white
    static let emptyWagonOutline = ink.opacity(0.35)
    static let wheel = ink
    static let track = Color(red: 0.64, green: 0.58, blue: 0.72)
    /// The tray: a warm toy shelf the cards stand on.
    static let shelf = Color(red: 0.98, green: 0.87, blue: 0.70)
    static let shelfEdge = Color(red: 0.88, green: 0.70, blue: 0.48)
    /// Tray cards are raised, so they look like something to pick up.
    static let raisedCardShadow = Color.black.opacity(0.18)

    static func label(_ size: CGFloat = labelSize) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }
}
