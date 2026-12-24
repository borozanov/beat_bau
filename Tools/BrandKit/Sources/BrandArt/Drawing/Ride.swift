import AvatarKit
import SwiftUI

/// One dancer in a wagon: who, doing what, how large and where. All measures are parts of the
/// ride's side; `x` is from the middle, `top` is the upper edge of the dancer's frame.
struct Rider: Identifiable {
    let avatar: AvatarID
    let skin: SkinID
    var move: MoveID?
    var beat = 0
    let width: CGFloat
    var x: CGFloat = 0
    let top: CGFloat

    var id: AvatarID { avatar }
}

/// A wagon of the beat train and what it carries. Only starters ride (`OwnedAvatars.starters`): a
/// champion is a surprise the child wins first (D16).
struct Ride {
    let riders: [Rider]
    let paint: Color
    let rim: Color

    /// Where things are in a ride, as parts of its side. The same for every ride, so the wagons of
    /// a train stand in one line.
    enum Place {
        static let wagonWidth: CGFloat = 0.86
        static let wagonAspect: CGFloat = 0.41
        /// The top of the wagon's rim: faces are above it.
        static let rimTop: CGFloat = 0.61
        /// The highest hand of a dancing rider.
        static let handsTop: CGFloat = 0.095
        static let wheelsEnd = rimTop + wagonWidth * wagonAspect
    }

    /// Bau between two friends: the app icon, and the middle of every banner.
    static let bauAndFriends = Ride(
        riders: [
            Rider(avatar: .bau, skin: .sunny, move: .jump, width: 1.16, top: -0.17),
            Rider(avatar: .dog, skin: .ocean, width: 1.02, x: -0.26, top: -0.06),
            Rider(avatar: .cat, skin: .berry, width: 1.02, x: 0.26, top: -0.06),
        ],
        paint: Theme.background, rim: Theme.drum
    )
    static let children = Ride(
        riders: [
            Rider(avatar: .boy, skin: .leaf, move: .wave, beat: 1, width: 1.05, x: -0.16, top: -0.13),
            Rider(avatar: .girl, skin: .berry, move: .wave, width: 1.05, x: 0.16, top: -0.13),
        ],
        paint: Theme.highlight, rim: Theme.background
    )
    static let robot = Ride(
        riders: [Rider(avatar: .robot, skin: .sunny, move: .jump, width: 1.16, top: -0.13)],
        paint: Theme.right, rim: Theme.background
    )
    /// The far ends of a long train: a wagon full of balls.
    static let cargo = Ride(riders: [], paint: Theme.drum, rim: Theme.background)
}

/// A ride, drawn in a square of `side` with nothing behind it.
struct RideView: View {
    let ride: Ride
    let side: CGFloat

    var body: some View {
        let wagonWidth = side * Ride.Place.wagonWidth
        ZStack(alignment: .top) {
            load
                // Cut off behind the rim, so nothing, a tail for example, shows beside the box.
                .frame(width: side, height: side * Ride.Place.rimTop + Wagon.rimMiddle(ofWidth: wagonWidth), alignment: .top)
                .clipped()
            Wagon(width: wagonWidth, paint: ride.paint, rim: ride.rim, aspect: Ride.Place.wagonAspect)
                .offset(y: side * Ride.Place.rimTop)
        }
        .frame(width: side, height: side, alignment: .top)
    }

    private var load: some View {
        ZStack(alignment: .top) {
            if ride.riders.isEmpty {
                Balls(side: side)
            }
            ForEach(ride.riders) { rider in
                StillDancer(avatar: rider.avatar, skin: rider.skin, move: rider.move, width: side * rider.width, beat: rider.beat)
                    .offset(x: side * rider.x, y: side * rider.top)
            }
        }
    }
}

/// A heap of toy balls in the theme's colours.
private struct Balls: View {
    let side: CGFloat

    private static let balls: [(x: CGFloat, y: CGFloat, size: CGFloat, color: Color)] = [
        (0.00, 0.48, 0.25, Theme.highlight),
        (-0.24, 0.57, 0.24, Theme.right),
        (0.24, 0.57, 0.24, Theme.background),
        (0.00, 0.64, 0.24, Theme.drum),
    ]

    var body: some View {
        ZStack {
            ForEach(Self.balls.indices, id: \.self) { index in
                let ball = Self.balls[index]
                Circle()
                    .fill(ball.color)
                    .frame(width: side * ball.size)
                    .position(x: side * (0.5 + ball.x), y: side * ball.y)
            }
        }
        .frame(width: side, height: side)
    }
}
