import SwiftUI

/// A wide picture for a store or a page: the app's name over the beat train, which runs through
/// from edge to edge.
struct BannerArt: View {
    let size: CGSize
    let safeArea: CGRect

    private static let confettiShare: CGFloat = 0.05
    private static let couplingWidth: CGFloat = 0.20
    private static let couplingHeight: CGFloat = 0.035
    private static let couplingY: CGFloat = 0.84

    var body: some View {
        let layout = BannerLayout(size: size, safeArea: safeArea, wordmarkAspect: WordmarkShape.aspect)
        ZStack(alignment: .topLeading) {
            Theme.accent
            BeatRays(
                color: .white.opacity(0.10),
                center: UnitPoint(x: layout.faces.midX / size.width, y: layout.faces.midY / size.height)
            )
            Confetti(pieceSize: layout.middleRide.width * Self.confettiShare, clear: layout.wordmark)
                .frame(width: size.width, height: layout.faces.maxY)
            Theme.ink
                .frame(width: size.width, height: max(0, size.height - layout.groundTop))
                .offset(y: layout.groundTop)
            if layout.hasRoomForCounts {
                CountDots(size: CGSize(width: size.width, height: size.height - layout.groundTop))
                    .offset(y: layout.groundTop)
            }
            train(layout)
            Wordmark(height: layout.wordmark.height, color: Theme.background)
                .offset(x: layout.wordmark.minX, y: layout.wordmark.minY)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
    }

    /// The couplings first, so they end behind both wagons they join.
    private func train(_ layout: BannerLayout) -> some View {
        let side = layout.middleRide.width
        let positions = -layout.wagonsPerSide...layout.wagonsPerSide
        return ZStack(alignment: .topLeading) {
            ForEach(positions, id: \.self) { position in
                Capsule()
                    .fill(Theme.wheel)
                    .frame(width: side * Self.couplingWidth, height: side * Self.couplingHeight)
                    .offset(
                        x: x(of: position, in: layout) - side * Self.couplingWidth / 2,
                        y: layout.middleRide.minY + side * Self.couplingY
                    )
            }
            ForEach(positions, id: \.self) { position in
                RideView(ride: Self.ride(at: position), side: side)
                    .offset(x: x(of: position, in: layout), y: layout.middleRide.minY)
            }
        }
    }

    private func x(of position: Int, in layout: BannerLayout) -> CGFloat {
        layout.middleRide.minX + CGFloat(position) * layout.pitch
    }

    /// Bau and friends in the middle, the other starters beside them, balls at the far ends.
    static func ride(at position: Int) -> Ride {
        switch position {
        case 0: .bauAndFriends
        case -1: .children
        case 1: .robot
        default: .cargo
        }
    }
}
