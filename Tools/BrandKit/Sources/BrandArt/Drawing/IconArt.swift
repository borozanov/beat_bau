import SwiftUI

/// How the Home Screen shows the app icon; iOS picks one by the user's setting.
public enum IconLook: String, CaseIterable, Sendable {
    case light, dark
    /// Greys only: iOS colours the light parts in the user's tint.
    case tinted
}

/// The app icon (R5): Bau and two friends in a wagon of the beat train, drawn to fill a square.
/// The system rounds the corners, so nothing that matters goes there.
struct IconArt: View {
    let look: IconLook
    let side: CGFloat
    /// Below 1 leaves room around the wagon, for places that cut the picture to a circle.
    var rideScale: CGFloat = 1

    /// The height the ride shrinks towards, so it stays in the middle of a circle.
    private static let shrinkCenter: CGFloat = 0.36
    private static let glowReach: CGFloat = 0.78

    var body: some View {
        let rideSide = side * rideScale
        let rideTop = (side - rideSide) * Self.shrinkCenter
        let floorTop = rideTop + rideSide * Ride.Place.wheelsEnd
        ZStack(alignment: .top) {
            background
            BeatRays(color: .white.opacity(look == .light ? 0.10 : 0.05))
            Rectangle()
                .fill(look == .light ? Theme.ink : Theme.accent)
                .frame(height: side - floorTop)
                .offset(y: floorTop)
            RideView(ride: .bauAndFriends, side: rideSide)
                .offset(y: rideTop)
        }
        .frame(width: side, height: side)
        .clipped()
        .grayscale(look == .tinted ? 1 : 0)
    }

    @ViewBuilder
    private var background: some View {
        if look == .light {
            Theme.accent
        } else {
            // A glow behind the riders: the cat is nearly as dark as the ink around it.
            RadialGradient(colors: [Theme.accent, Theme.ink], center: .center, startRadius: 0, endRadius: side * Self.glowReach)
        }
    }
}
