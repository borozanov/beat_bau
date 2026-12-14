import AvatarKit
import Foundation

/// The child's answer in a Copy round: a train with as many counts as the rival's phrase. Cards go
/// on like in the studio (tap to fill the first empty count, tap to take one off); past the
/// phrase's last count there is no room. As a `Routine`, the child's dancer performs it.
public struct AnswerTrain: Equatable, Sendable {
    /// How many counts the answer has, from count 1.
    public private(set) var counts: Int
    /// The answer as a routine: the cards on the first `counts` counts, nothing after them.
    public private(set) var routine: Routine

    /// Throws `RoutineError.slotOutOfRange` unless `counts` fits one bar (1 to 8).
    public init(counts: Int) throws {
        guard (1...Routine.slotCount).contains(counts) else {
            throw RoutineError.slotOutOfRange(counts)
        }
        self.counts = counts
        self.routine = Routine()
    }

    /// The card on each answer count, `nil` where there is none.
    public var slots: [MoveID?] {
        Array(routine.slots.prefix(counts))
    }

    /// Every answer count has a card.
    public var isComplete: Bool {
        slots.allSatisfy { $0 != nil }
    }

    /// Puts a card on the first free spot for its length and returns its first count: the first
    /// empty count, or for a long card (F20) the first free pair inside the answer. Throws
    /// `RoutineError.full`, and changes nothing, when there is none.
    @discardableResult
    public mutating func add(_ move: MoveID, length: MoveLength = .one) throws -> Int {
        guard let start = routine.firstFreeStart(for: length), start + length.counts <= counts else {
            throw RoutineError.full
        }
        return try routine.add(move, length: length)
    }

    /// Takes the card off a count. Throws `RoutineError.slotOutOfRange` past the answer.
    public mutating func clear(at count: Int) throws {
        try validate(count)
        try routine.clear(at: count)
    }

    /// Makes the answer shorter (the phrase got shorter); the cards on the counts that remain stay.
    /// A long card cut by the new end comes off whole, as tapping either of its counts would.
    /// Throws `RoutineError.slotOutOfRange` unless the new length is 1 to the current one.
    public mutating func shorten(to newCounts: Int) throws {
        guard (1...counts).contains(newCounts) else {
            throw RoutineError.slotOutOfRange(newCounts)
        }
        var shortened = routine
        for count in newCounts..<counts {
            try shortened.clear(at: count)
        }
        routine = shortened
        counts = newCounts
    }

    private func validate(_ count: Int) throws {
        guard (0..<counts).contains(count) else {
            throw RoutineError.slotOutOfRange(count)
        }
    }
}
