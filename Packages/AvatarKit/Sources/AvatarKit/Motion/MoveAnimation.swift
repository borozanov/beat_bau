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
    /// A stamp (stomp, roar): the foot comes up on the beat (`onBeat`), stamps down early in the
    /// off-beat (`offBeat`) and holds still, so the move has finished before the next count,
    /// whatever that count is (I-027).
    case stamp
}

/// How one avatar dances one move: it moves into `onBeat` on the beat and into `offBeat` in the
/// second half of the beat. Most moves hit `onBeat` and relax to `offBeat`; a stamp lifts into
/// `onBeat` and stamps into `offBeat`. Two keyframes for now; longer tracks come with Phase 2.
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
    /// Each move's animation; a long move (F20) dances it on both its counts unless
    /// `secondCounts` has one of its own.
    let animations: [MoveID: MoveAnimation]
    /// A long move's second count, where it isn't the first one again (F20): the spin's second
    /// half-turn, the jump's landing. The wave and the shake repeat theirs, so they have none.
    let secondCounts: [MoveID: MoveAnimation]

    init(animations: [MoveID: MoveAnimation], secondCounts: [MoveID: MoveAnimation] = [:]) {
        self.animations = animations
        self.secondCounts = secondCounts
    }

    /// The move's animation on its first count.
    func animation(for move: MoveID) -> MoveAnimation? {
        animations[move]
    }

    /// The move's animation on this count of it: `countInMove` 0 is the first count, 1 the second
    /// of a long move.
    func animation(for move: MoveID, countInMove: Int) -> MoveAnimation? {
        if countInMove > 0, let second = secondCounts[move] {
            return second
        }
        return animations[move]
    }

    /// This set plus an avatar's own moves, keeping every second count: the robot's dance, the
    /// dino's roar. A long move whose second count differs from its first brings that too
    /// (`ownSecondCounts`, the Cookie Hop). A move already in the set keeps its animations.
    func adding(
        _ own: [MoveID: MoveAnimation],
        secondCounts ownSecondCounts: [MoveID: MoveAnimation] = [:]
    ) -> MotionSet {
        MotionSet(
            animations: animations.merging(own) { existing, _ in existing },
            secondCounts: secondCounts.merging(ownSecondCounts) { existing, _ in existing }
        )
    }
}
