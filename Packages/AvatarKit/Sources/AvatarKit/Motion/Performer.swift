import Foundation

/// How the body moves into a pose.
enum MotionCurve: Equatable, Sendable {
    /// Fast at the start, slowing into the pose: the hit lands on the beat.
    case easeOut
    /// Slow at both ends: a continuous, flowing motion.
    case easeInOut
}

/// The pose to move into for a cue, and how: over `duration`, along `curve`.
struct PoseTransition: Equatable, Sendable {
    let pose: Pose
    let curve: MotionCurve
    let duration: Duration
}

/// Decides the pose an avatar should be in for a cue. Pure: same cue, same pose.
///
/// A move the dancer has its own animation for is danced as is. A special move of another
/// avatar is danced as its core fallback. Anything else (an empty count, an unknown move,
/// counting in, stopped) is the neutral pose. See docs/ARCHITECTURE.md §4.7.
///
/// Each transition lasts the whole half-beat, so the body is always on its way to the next
/// keyframe and never freezes in between, at any tempo.
struct Performer: Sendable {
    /// How long settling into the neutral pose takes when there is no tempo (stopped).
    static let idleDuration = Duration.milliseconds(300)

    let catalog: MoveCatalog

    func pose(for cue: StageCue, by dancer: AvatarDefinition) -> Pose {
        transition(for: cue, by: dancer).pose
    }

    func transition(for cue: StageCue, by dancer: AvatarDefinition) -> PoseTransition {
        switch cue {
        case .idle:
            return PoseTransition(pose: .neutral, curve: .easeInOut, duration: Self.idleDuration)
        case let .countIn(_, beatDuration):
            return PoseTransition(pose: .neutral, curve: .easeInOut, duration: beatDuration / 2)
        case let .dance(beat):
            let halfBeat = beat.beatDuration / 2
            guard let move = beat.move, let animation = animation(for: move, by: dancer) else {
                return PoseTransition(pose: .neutral, curve: .easeInOut, duration: halfBeat)
            }
            if beat.isOffBeat {
                return PoseTransition(pose: animation.offBeat, curve: .easeInOut, duration: halfBeat)
            }
            return PoseTransition(pose: animation.onBeat, curve: Self.onBeatCurve(animation.style), duration: halfBeat)
        }
    }

    /// An accent bursts out on the beat; the relax on the off-beat is always smooth.
    private static func onBeatCurve(_ style: MotionStyle) -> MotionCurve {
        switch style {
        case .accent: .easeOut
        case .flowing: .easeInOut
        }
    }

    private func animation(for move: MoveID, by dancer: AvatarDefinition) -> MoveAnimation? {
        if let own = dancer.motion.animation(for: move) {
            return own
        }
        guard let fallback = catalog.info(move)?.fallback else { return nil }
        return dancer.motion.animation(for: fallback)
    }
}
