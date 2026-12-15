import Foundation

/// How the body moves into a pose.
enum MotionCurve: Equatable, Sendable {
    /// Fast at the start, slowing into the pose: the hit lands on the beat.
    case easeOut
    /// Slow at both ends: a continuous, flowing motion.
    case easeInOut
    /// An even speed that stops dead: a machine's step.
    case linear
    /// Slow at the start, fastest at the end: a foot falling into a stamp.
    case easeIn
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
/// keyframe and never freezes in between, at any tempo. A mechanical move is the exception: it
/// snaps into the keyframe in part of the half-beat and holds still for the rest, like a robot.
/// So is a stamp's off-beat: the foot comes down in part of the half-beat and the body holds
/// still for the rest, so the stamp has landed before the next count (I-027).
///
/// Moves switch sides every beat (F1): a move is danced as authored on even beats and mirrored on
/// odd ones, so two stomps in a row stamp one foot, then the other, and a sway goes left, then
/// right. A move that is the same on both sides looks the same on every beat. The count-in has an
/// even number of beats, so the first count always leads with the authored side. A long move
/// (F20) switches sides once per move, not per beat (`DanceBeat.moveNumber`): it keeps one side for
/// both its counts, repeating its keyframes, and the next long move takes the other side, so two
/// long waves in a row wave one hand twice, then the other hand twice.
struct Performer: Sendable {
    /// How long settling into the neutral pose takes when there is no tempo (stopped).
    static let idleDuration = Duration.milliseconds(300)
    /// A mechanical move snaps into its keyframe in this part of the half-beat (1 / divisor)
    /// and holds still for the rest. A whole number, so the duration stays exact.
    static let mechanicalSnapDivisor = 2
    /// A stamp comes down in this part of the off-beat (1 / divisor) and holds still for the rest:
    /// with 2 it lands at three quarters of the count. A whole number, so the duration stays exact.
    static let stampDivisor = 2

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
            guard let move = beat.move, let authored = animation(for: move, countInMove: beat.countInMove, by: dancer) else {
                return PoseTransition(pose: .neutral, curve: .easeInOut, duration: halfBeat)
            }
            let animation = Self.dancesOtherSide(onBeat: beat.moveNumber) ? authored.mirrored() : authored
            if animation.style == .mechanical {
                let pose = beat.isOffBeat ? animation.offBeat : animation.onBeat
                return PoseTransition(pose: pose, curve: .linear, duration: halfBeat / Self.mechanicalSnapDivisor)
            }
            if beat.isOffBeat {
                if animation.style == .stamp {
                    return PoseTransition(pose: animation.offBeat, curve: .easeIn, duration: halfBeat / Self.stampDivisor)
                }
                return PoseTransition(pose: animation.offBeat, curve: .easeInOut, duration: halfBeat)
            }
            return PoseTransition(pose: animation.onBeat, curve: Self.onBeatCurve(animation.style), duration: halfBeat)
        }
    }

    /// Whether a move on this beat (counted from the start of playback) is danced mirrored.
    static func dancesOtherSide(onBeat beat: Int) -> Bool {
        !beat.isMultiple(of: 2)
    }

    /// An accent bursts out on the beat, and so does a stamp's lift; the relax on the off-beat is
    /// smooth, except for a mechanical move, which steps both ways, and a stamp, which falls.
    private static func onBeatCurve(_ style: MotionStyle) -> MotionCurve {
        switch style {
        case .accent, .stamp: .easeOut
        case .flowing: .easeInOut
        case .mechanical: .linear
        }
    }

    /// The dancer's animation for this count of the move, or of its fallback (a special move
    /// another dancer owns): a long move's second count may have its own (F20).
    private func animation(for move: MoveID, countInMove: Int, by dancer: AvatarDefinition) -> MoveAnimation? {
        if let own = dancer.motion.animation(for: move, countInMove: countInMove) {
            return own
        }
        guard let fallback = catalog.info(move)?.fallback else { return nil }
        return dancer.motion.animation(for: fallback, countInMove: countInMove)
    }
}
