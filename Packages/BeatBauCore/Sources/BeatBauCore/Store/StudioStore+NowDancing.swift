import AvatarKit
import WorldKit

/// What is being danced right now, for every view that follows the music: "Jetzt du!" and the TV
/// stage (F9); the train's lit count comes from `TrainBoard`. All of it comes from the playhead, so
/// it follows the one clock and the phone and the TV always agree.
extension StudioStore {
    /// The card being danced; `nil` while stopped, during the count-in and on an empty count.
    public var currentCard: MoveInfo? {
        routine.move(at: playhead).map(card(for:))
    }

    /// The card that comes next: on the next beat, or after a long card's last count, so "next"
    /// never shows the card that is still being danced. `nil` while stopped, at the end and
    /// before an empty count.
    public var upcomingCard: MoveInfo? {
        var beatsLeft = 1
        if let litCount, let litCounts {
            beatsLeft = litCounts.upperBound - litCount
        }
        return routine.move(at: position(beatsAhead: beatsLeft)).map(card(for:))
    }

    /// `true` on the performance's last beat, when nothing comes after it.
    public var isOnLastBeat: Bool {
        playhead != nil && upcomingPosition == nil
    }

    /// `true` in the first half of a beat while playing: the moment the beat lands.
    public var isOnBeat: Bool {
        playhead?.isOffBeat == false
    }

    /// What the backdrop should be doing right now (D16): still while stopped, otherwise the half
    /// beat being heard.
    public var sceneCue: SceneCue {
        SceneCue(at: playhead, beatDuration: Self.beatDuration)
    }
}
