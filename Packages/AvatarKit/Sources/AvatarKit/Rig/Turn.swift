import SwiftUI

/// How the dancer looks when turned about its vertical axis (`Pose.spin`), for a turn that
/// reads as a body in space rather than a flat card flipping over.
///
/// The figure is drawn in a context scaled horizontally by `bodyScale`: a body has depth, so it
/// never gets thinner than `minimumBodyWidth`. The skeleton's joints are pulled towards the middle
/// by `limbSpread` on top of that, so arms and legs end up where a turning body would put them
/// (`limbSpread × bodyScale = cos(spin)`); a joint in front of the body (an arm reaching forward)
/// also moves sideways by its depth times `depthShift` (`depthShift × bodyScale = −sin(spin)`).
/// The arm on the far side is drawn behind the body.
struct Turn: Equatable, Sendable {
    /// The narrowest the body gets, side on, as a fraction of its width facing the viewer.
    static let minimumBodyWidth = 0.65
    /// How far in front of the body's plane the arms hang, relative to the shoulders' half-width.
    /// Facing the viewer both arms are in front; side on, only the near one.
    static let armDepth = 0.5
    private static let sideTolerance = 1e-9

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

    /// How far a point in front of the body moves sideways per unit of depth, within the scaled
    /// figure: 0 facing the viewer, the most side on. Negative: as `spin` grows the front of the
    /// body turns towards the screen's left, like the face (`faceShift(radius:)`).
    var depthShift: Double {
        -sine / bodyScale
    }

    /// Whether an arm on `side` (+1 the character's left, -1 its right) is in front of the body.
    func isArmInFront(side: Double) -> Bool {
        isInFront(side: side, depth: Self.armDepth)
    }

    /// Whether something on `side` of the body or head is in front of it. `depth` says where it
    /// sits facing the viewer: positive in front of the middle (arms), 0 level with it (ears on
    /// top of the head), negative behind it (pigtails).
    func isInFront(side: Double, depth: Double) -> Bool {
        // The tolerance keeps both sides in front at exactly 0° and 180°, where sin is ±1e-16.
        side * sine + depth * cosine >= -Self.sideTolerance
    }

    // MARK: - The head (I-020)

    /// The narrowest a context may be scaled to: a zero scale would make it unusable.
    private static let minimumScale = 0.001

    /// How far the middle of the face has slid round a head of `radius`, sideways on screen.
    /// A head is a ball: the face moves across it instead of being squashed.
    func faceShift(radius: Double) -> Double {
        -radius * sine
    }

    /// How wide the face looks as it turns away: 1 facing the viewer, 0 side on.
    var faceWidth: Double {
        max(cosine, 0)
    }

    /// How far apart things on the head's sides (ears, pigtails, a bow) look: they turn like
    /// the limbs do. Negative from behind, which swaps them.
    var headSideScale: Double {
        let scale = abs(cosine) < Self.minimumScale ? Self.minimumScale : abs(cosine)
        return isFacingFront ? scale : -scale
    }
}

// MARK: - Contexts for drawing a turned head

extension Turn {
    /// The head's context without the body's squash, so the head stays round from every side.
    func roundHead(_ head: GraphicsContext) -> GraphicsContext {
        var round = head
        round.scaleBy(x: 1 / bodyScale, y: 1)
        return round
    }

    /// For things on the sides of a round head: they move in towards the middle as it turns.
    func headSides(_ roundHead: GraphicsContext) -> GraphicsContext {
        var sides = roundHead
        sides.scaleBy(x: headSideScale, y: 1)
        return sides
    }

    /// The face on a round head of `radius`, slid round and narrowed by the turn; `nil` once
    /// the dancer faces away.
    func face(on roundHead: GraphicsContext, radius: Double) -> GraphicsContext? {
        guard isFacingFront else { return nil }
        var face = roundHead
        face.translateBy(x: faceShift(radius: radius), y: 0)
        face.scaleBy(x: max(faceWidth, Self.minimumScale), y: 1)
        return face
    }

    /// The skeleton's arms that are drawn on one side of the body: in front of it, or behind it.
    func arms(of skeleton: HumanoidSkeleton, inFront: Bool) -> [HumanoidSkeleton.LimbPoints] {
        [(skeleton.leftArm, 1.0), (skeleton.rightArm, -1.0)]
            .filter { _, side in isArmInFront(side: side) == inFront }
            .map { arm, _ in arm }
    }
}
