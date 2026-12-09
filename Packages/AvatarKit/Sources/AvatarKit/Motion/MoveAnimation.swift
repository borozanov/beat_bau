import Foundation

/// The character of a move, which decides how the body travels between its keyframes.
enum MotionStyle: Equatable, Sendable {
    /// A hit (clap, stomp): bursts out on the beat and settles over the half-beat.
    case accent
    /// A continuous motion (sway, spin): eases in and out, always moving.
    case flowing
    /// A robot's stiff steps (the robot dance): snaps into each keyframe at an even speed and
    /// holds it, on the beat and off it.
    case mechanical
}

/// How one avatar dances one move: it hits `onBeat` on the beat and relaxes to `offBeat`
/// in the second half of the beat. Two keyframes for now; longer tracks come with Phase 2.
struct MoveAnimation: Equatable, Sendable {
    let offBeat: Pose
    let onBeat: Pose
    let style: MotionStyle

    /// The same move danced on the other side: both keyframes mirrored, in the same style.
    /// A move that is the same on both sides (clap, jump) doesn't change.
    func mirrored() -> MoveAnimation {
        MoveAnimation(offBeat: offBeat.mirrored(), onBeat: onBeat.mirrored(), style: style)
    }
}

/// Every move one avatar can dance: all core moves plus its own special moves.
struct MotionSet: Sendable {
    let animations: [MoveID: MoveAnimation]

    func animation(for move: MoveID) -> MoveAnimation? {
        animations[move]
    }
}
