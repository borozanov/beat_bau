import AvatarKit
import Foundation

/// Maps a playhead position onto what is happening musically. How the dancer looks
/// is AvatarKit's job; this only says which move, which beat and whether to mirror.
extension Routine {
    /// The move that belongs to a playhead position. Count-in and empty slots have none.
    func move(at position: PlayheadPosition?) -> MoveID? {
        guard let position, position.section == .routine else { return nil }
        return move(at: position.count)
    }

    /// The cue for the avatar at a playhead position; `.idle` when stopped.
    func cue(at position: PlayheadPosition?, beatDuration: Duration) -> StageCue {
        guard let position else { return .idle }
        switch position.section {
        case .countIn:
            return .countIn(beat: position.absoluteBeat, beatDuration: beatDuration)
        case .routine:
            return .dance(DanceBeat(
                move: move(at: position.count),
                beat: position.absoluteBeat,
                isOffBeat: position.isOffBeat,
                isMirrored: isMirrored,
                beatDuration: beatDuration
            ))
        }
    }
}
