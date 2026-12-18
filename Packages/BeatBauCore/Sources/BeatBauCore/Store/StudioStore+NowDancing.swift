import AvatarKit
import WorldKit

/// What is being danced right now, for every view that follows the music: the train's lit count,
/// "Jetzt du!" and the TV stage (F9). All of it comes from the playhead, so it follows the one
/// clock and the phone and the TV always agree.
extension StudioStore {
    /// The count whose card is being danced; `nil` while stopped and during the count-in.
    public var litCount: Int? {
        guard let playhead, playhead.section == .routine else { return nil }
        return playhead.count
    }

    /// The counts that light up now: the lit count, or both counts of a long card (F20), so the
    /// pair stays lit for both beats. `nil` while stopped and during the count-in.
    public var litCounts: Range<Int>? {
        guard let litCount else { return nil }
        return routine.placement(covering: litCount)?.counts ?? litCount..<(litCount + 1)
    }

    /// Which count of the lit card is being danced, from 0: always 0 for a one-count card, 0 then
    /// 1 for a long one (its two dots fill one per beat). `nil` while nothing is lit.
    public var countInLitMove: Int? {
        guard let litCount, let litCounts else { return nil }
        return litCount - litCounts.lowerBound
    }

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
