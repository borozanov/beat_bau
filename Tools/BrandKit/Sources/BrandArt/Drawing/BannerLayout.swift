import CoreGraphics

/// Where the name and the train go in a banner, so that the name and every face in the middle
/// wagon stay inside the store's safe area. Pure, so the rules are unit-tested.
struct BannerLayout: Equatable {
    let wordmark: CGRect
    /// The square of the middle ride (`RideView`).
    let middleRide: CGRect
    /// From one wagon to the next.
    let pitch: CGFloat
    /// How many wagons are at least partly visible on each side of the middle one.
    let wagonsPerSide: Int

    private static let wordmarkShare: CGFloat = 0.32
    private static let gapShare: CGFloat = 0.05
    /// The least ground under the wheels, as a part of the banner's height.
    private static let groundShare: CGFloat = 0.04
    private static let pitchShare: CGFloat = 0.99
    private static let deepGroundShare: CGFloat = 0.25

    init(size: CGSize, safeArea: CGRect, wordmarkAspect: CGFloat) {
        let nameHeight = min(safeArea.height * Self.wordmarkShare, safeArea.width / wordmarkAspect)
        let nameWidth = nameHeight * wordmarkAspect
        let handsTop = safeArea.minY + nameHeight + safeArea.height * Self.gapShare

        // As large as the safe area lets the faces be, but never with the wheels out of the picture.
        let facesHeight = Ride.Place.rimTop - Ride.Place.handsTop
        let fullHeight = Ride.Place.wheelsEnd - Ride.Place.handsTop
        let side = min(
            (safeArea.maxY - handsTop) / facesHeight,
            (size.height * (1 - Self.groundShare) - handsTop) / fullHeight,
            safeArea.width
        )

        wordmark = CGRect(x: safeArea.midX - nameWidth / 2, y: safeArea.minY, width: nameWidth, height: nameHeight)
        middleRide = CGRect(
            x: safeArea.midX - side / 2, y: handsTop - side * Ride.Place.handsTop, width: side, height: side
        )
        pitch = side * Self.pitchShare
        let roomBeside = max(0, size.width / 2 - side / 2)
        wagonsPerSide = Int((roomBeside / pitch).rounded(.up))
        let ground = size.height - (middleRide.minY + side * Ride.Place.wheelsEnd)
        hasRoomForCounts = ground > size.height * Self.deepGroundShare
    }

    /// Whether the ground is so deep that it would look empty.
    let hasRoomForCounts: Bool

    /// The top of the ground the train runs on.
    var groundTop: CGFloat { middleRide.minY + middleRide.height * Ride.Place.wheelsEnd }
    /// The part of the middle ride with hands and faces.
    var faces: CGRect {
        CGRect(
            x: middleRide.minX,
            y: middleRide.minY + middleRide.height * Ride.Place.handsTop,
            width: middleRide.width,
            height: middleRide.height * (Ride.Place.rimTop - Ride.Place.handsTop)
        )
    }
}
