import AvatarKit
import Foundation

/// What the beat train, the card tray and their drag need from a screen's store: the train, the
/// playhead that lights it, the cards, and the intents that change the train. The studio and a
/// world's Show (F24) conform, so both screens use the same train and tray. What lights up and where
/// a dragged card lands come from this extension, so the two screens always agree.
@MainActor
public protocol TrainBoard: AnyObject {
    /// The cards on the train.
    var routine: Routine { get }
    /// The musical position that is audible right now; `nil` while stopped.
    var playhead: PlayheadPosition? { get }
    /// How many tray taps found every count taken. The view shakes the train when it changes.
    var fullTrainTaps: Int { get }

    /// The card for a move; a "?" card for a move this app version doesn't know.
    func card(for move: MoveID) -> MoveInfo
    /// Adds a tray card to the first free spot for its length and returns its first count; `nil`
    /// when there is no room.
    @discardableResult
    func tapTrayCard(_ move: MoveID) -> Int?
    /// Takes the card on a count off the train.
    func tapSlot(_ index: Int)
    /// Finishes a drag onto a count, or off the train (`target` is `nil`).
    func drop(_ move: MoveID, from origin: DragOrigin, onSlot target: Int?)
}

extension TrainBoard {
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

    /// The counts the card on `count` covers: one, or both of a long card's pair (F20). `nil` for
    /// an empty count.
    public func cardCounts(covering count: Int) -> Range<Int>? {
        routine.placement(covering: count)?.counts
    }

    /// The counts a dragged card would land on over `count`: a long card lifts its whole pair.
    /// `nil` off the train.
    public func dropTarget(for move: MoveID, hovering count: Int?) -> Range<Int>? {
        count.flatMap { Routine.dropTarget(for: card(for: move).length, at: $0) }
    }
}
