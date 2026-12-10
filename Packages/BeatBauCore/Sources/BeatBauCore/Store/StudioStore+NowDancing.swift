import AvatarKit

/// What is being danced right now, for every view that follows the music: the train's lit count,
/// "Jetzt du!" and the TV stage (F9). All of it comes from the playhead, so it follows the one
/// clock and the phone and the TV always agree.
extension StudioStore {
    /// The count whose card is being danced; `nil` while stopped and during the count-in.
    public var litCount: Int? {
        guard let playhead, playhead.section == .routine else { return nil }
        return playhead.count
    }

    /// The card being danced; `nil` while stopped, during the count-in and on an empty count.
    public var currentCard: MoveInfo? {
        routine.move(at: playhead).map(card(for:))
    }

    /// The card of the next beat; `nil` while stopped, on the last beat and before an empty count.
    public var upcomingCard: MoveInfo? {
        routine.move(at: upcomingPosition).map(card(for:))
    }

    /// `true` on the performance's last beat, when nothing comes after it.
    public var isOnLastBeat: Bool {
        playhead != nil && upcomingPosition == nil
    }

    /// `true` in the first half of a beat while playing: the moment the beat lands.
    public var isOnBeat: Bool {
        playhead?.isOffBeat == false
    }
}
