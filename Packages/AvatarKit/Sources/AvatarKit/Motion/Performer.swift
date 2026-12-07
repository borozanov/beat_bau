import Foundation

/// Decides the pose an avatar should be in for a cue. Pure: same cue, same pose.
///
/// A move the dancer has its own animation for is danced as is. A special move of another
/// avatar is danced as its core fallback. Anything else (an empty count, an unknown move,
/// counting in, stopped) is the neutral pose. See docs/ARCHITECTURE.md §4.7.
struct Performer: Sendable {
    let catalog: MoveCatalog

    func pose(for cue: StageCue, by dancer: AvatarDefinition) -> Pose {
        switch cue {
        case .idle, .countIn:
            return .neutral
        case let .dance(beat):
            guard let move = beat.move, let animation = animation(for: move, by: dancer) else {
                return .neutral
            }
            let pose = beat.isOffBeat ? animation.offBeat : animation.onBeat
            return beat.isMirrored ? pose.mirrored() : pose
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

// TRANSITIONAL (AV-1): public only until `AvatarView` draws the character (step 5).
extension StageCue {
    /// The pose the given avatar takes for this cue. An unknown avatar dances as the starter avatar.
    public func transitionalPose(for avatar: AvatarID) -> Pose {
        let dancer = AvatarCatalog.definition(for: avatar) ?? .bau
        return Performer(catalog: .standard).pose(for: self, by: dancer)
    }
}
