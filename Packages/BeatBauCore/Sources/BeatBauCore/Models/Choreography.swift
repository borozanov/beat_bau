import AvatarKit
import Foundation

/// Maps a playhead position onto what is happening musically. How the dancer looks
/// is AvatarKit's job; this only says which move and which beat.
extension Routine {
    /// The move that belongs to a playhead position. Count-in and empty slots have none.
    public func move(at position: PlayheadPosition?) -> MoveID? {
        guard let position, position.section == .routine else { return nil }
        return move(at: position.count)
    }

    /// The cue for the avatar at a playhead position; `.idle` when stopped.
    public func cue(at position: PlayheadPosition?, beatDuration: Duration) -> StageCue {
        guard let position else { return .idle }
        switch position.section {
        case .countIn:
            return .countIn(beat: position.absoluteBeat, beatDuration: beatDuration)
        case .routine:
            let placement = placement(covering: position.count)
            return .dance(DanceBeat(
                move: placement?.move,
                beat: position.absoluteBeat,
                isOffBeat: position.isOffBeat,
                beatDuration: beatDuration,
                countInMove: placement.map { position.count - $0.start } ?? 0,
                moveLength: placement?.length ?? .one
            ))
        }
    }
}
