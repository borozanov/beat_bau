import AvatarKit
import Foundation

/// One card on the train: a move from a count, over one count or, for a long move (F20), over a
/// pair of counts (1–2, 3–4, 5–6, 7–8). Counts are from 0.
public struct Placement: Equatable, Codable, Sendable {
    public let move: MoveID
    public let start: Int
    public let length: MoveLength

    public init(move: MoveID, start: Int, length: MoveLength = .one) {
        self.move = move
        self.start = start
        self.length = length
    }

    /// The counts the card covers.
    public var counts: Range<Int> {
        start..<(start + length.counts)
    }

    /// The same card from another count.
    func starting(at newStart: Int) -> Placement {
        Placement(move: move, start: newStart, length: length)
    }

    /// The counts a card of `length` covers when put on `count`: a long card snaps to the pair
    /// that holds the count, so it always starts on 1, 3, 5 or 7 (index 0, 2, 4, 6).
    static func counts(for length: MoveLength, at count: Int) -> Range<Int> {
        let start = count - count % length.counts
        return start..<(start + length.counts)
    }
}
