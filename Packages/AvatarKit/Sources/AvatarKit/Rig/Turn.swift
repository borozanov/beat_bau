import Foundation

/// How the dancer looks when turned about its vertical axis (`Pose.spin`), for a turn that
/// reads as a body in space rather than a flat card flipping over.
///
/// The figure is drawn in a context scaled horizontally by `bodyScale`: a body has depth, so it
/// never gets thinner than `minimumBodyWidth`. The skeleton's joints are pulled towards the middle
/// by `limbSpread` on top of that, so arms and legs end up where a turning body would put them
/// (`limbSpread × bodyScale = cos(spin)`). The arm on the far side is drawn behind the body.
struct Turn: Equatable, Sendable {
    /// The narrowest the body gets, side on, as a fraction of its width facing the viewer.
    static let minimumBodyWidth = 0.65
    /// How far in front of the body's plane the arms hang, relative to the shoulders' half-width.
    /// Facing the viewer both arms are in front; side on, only the near one.
    static let armDepth = 0.5

    private let cosine: Double
    private let sine: Double

    /// `spin` in degrees, as in `Pose.spin`.
    init(spin: Double) {
        let radians = spin * .pi / 180
        cosine = cos(radians)
        sine = sin(radians)
    }

    /// `true` while the front of the dancer is more towards the viewer than its back.
    var isFacingFront: Bool {
        cosine >= 0
    }

    /// Horizontal scale for the whole figure; negative from behind, which mirrors it.
    var bodyScale: Double {
        max(abs(cosine), Self.minimumBodyWidth) * (isFacingFront ? 1 : -1)
    }

    /// How far the joints stay from the middle, within the scaled figure: 1 facing the viewer
    /// or facing away, 0 side on.
    var limbSpread: Double {
        cosine / bodyScale
    }

    /// Whether an arm on `side` (+1 the character's left, -1 its right) is in front of the body.
    func isArmInFront(side: Double) -> Bool {
        side * sine + Self.armDepth * cosine >= 0
    }

    /// The skeleton's arms that are drawn on one side of the body: in front of it, or behind it.
    func arms(of skeleton: HumanoidSkeleton, inFront: Bool) -> [HumanoidSkeleton.LimbPoints] {
        [(skeleton.leftArm, 1.0), (skeleton.rightArm, -1.0)]
            .filter { _, side in isArmInFront(side: side) == inFront }
            .map { arm, _ in arm }
    }
}
