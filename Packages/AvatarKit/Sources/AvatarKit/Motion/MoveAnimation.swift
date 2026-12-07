import Foundation

/// How one avatar dances one move: it hits `onBeat` on the beat and relaxes to `offBeat`
/// in the second half of the beat. Two keyframes for now; longer tracks come with Phase 2.
struct MoveAnimation: Equatable, Sendable {
    let offBeat: Pose
    let onBeat: Pose
}

/// Every move one avatar can dance: all core moves plus its own special moves.
struct MotionSet: Sendable {
    let animations: [MoveID: MoveAnimation]

    func animation(for move: MoveID) -> MoveAnimation? {
        animations[move]
    }
}
