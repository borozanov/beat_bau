import AvatarKit
import Foundation

/// Maps a playhead position onto what the character should be doing.
extension Routine {
    /// The move that belongs to a playhead position. Count-in and empty slots have none.
    func move(at position: PlayheadPosition?) -> MoveID? {
        guard let position, position.section == .routine else { return nil }
        return move(at: position.count)
    }

    /// The pose to show at a playhead position: pose B on the beat, pose A on the off-beat,
    /// neutral when stopped, counting in or on an empty slot. Mirroring is applied here.
    func pose(at position: PlayheadPosition?) -> Pose {
        guard let position, let moveID = move(at: position), let move = MoveLibrary.move(for: moveID) else {
            return .neutral
        }
        let pose = position.isOffBeat ? move.poseA : move.poseB
        return isMirrored ? pose.mirrored() : pose
    }
}
