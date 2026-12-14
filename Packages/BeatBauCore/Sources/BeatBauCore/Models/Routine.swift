import AvatarKit
import Foundation

public enum RoutineError: Error, Equatable {
    case slotOutOfRange(Int)
    /// There is no room for the card: no empty count, or for a long card no free pair.
    case full
    /// A long card must start on 1, 3, 5 or 7 (index 0, 2, 4, 6) (F20).
    case misaligned(start: Int)
    /// Two cards would cover the same count.
    case overlapping(count: Int)
    /// A moved card would push the cards on its new counts somewhere they don't fit, for example
    /// a one-count card dropped on a long card whose other half has no room (F20). Nothing moves.
    case doesNotFit
}

/// How many times the full 8-count is danced.
public enum RepeatCount: Int, Codable, CaseIterable, Sendable {
    case once = 1
    case twice = 2
    case fourTimes = 4

    /// What a value this app version doesn't know (from a newer version) is read as.
    public static let unknownValueDefault = RepeatCount.once

    /// Lenient on purpose: an unknown repeat count must not make the whole routine unreadable
    /// (docs/ARCHITECTURE.md §9, "Evolving a saved format").
    public init(from decoder: any Decoder) throws {
        let rawValue = try decoder.singleValueContainer().decode(Int.self)
        self = RepeatCount(rawValue: rawValue) ?? Self.unknownValueDefault
    }

    public var next: RepeatCount {
        switch self {
        case .once: .twice
        case .twice: .fourTimes
        case .fourTimes: .once
        }
    }
}

/// Everything the child has built: the cards on the eight counts plus how often to dance it.
/// A card covers one count, or a pair for a long move (F20). The cards are the truth; the move on
/// each count (`slots`) is worked out from them. Every performance counts in; sides are part of
/// the moves. How it looks (the dancer) is not part of it; see `DancerSelection`.
///
/// The routine doesn't know which moves are long: whoever adds a card says how long it is, from
/// the move catalogue, so a saved card keeps its length even if a later version changes it.
public struct Routine: Equatable, Codable, Sendable {
    public static let slotCount = 8

    /// The cards, ordered by count, never overlapping, long ones on a pair.
    public private(set) var placements: [Placement]
    public var repeatCount: RepeatCount

    public init(repeatCount: RepeatCount = .once) {
        self.placements = []
        self.repeatCount = repeatCount
    }

    /// The move on each count, `nil` where there is none. A long card's move is on both its counts.
    public var slots: [MoveID?] {
        var slots = [MoveID?](repeating: nil, count: Self.slotCount)
        for placement in placements {
            for count in placement.counts {
                slots[count] = placement.move
            }
        }
        return slots
    }

    /// The move on a count, or `nil` for an empty or non-existent slot.
    public func move(at index: Int) -> MoveID? {
        placement(covering: index)?.move
    }

    /// The card that covers a count, or `nil` for an empty or non-existent one.
    public func placement(covering count: Int) -> Placement? {
        placements.first { $0.counts.contains(count) }
    }

    /// No card on any count.
    public var isEmpty: Bool {
        placements.isEmpty
    }

    /// The lowest count without a card, or `nil` when every count has one. A gap left by a
    /// removed card is filled before the counts after it.
    public var firstEmptySlot: Int? {
        slots.firstIndex { $0 == nil }
    }

    /// Where a card of `length` would go if added now: the first empty count, or for a long card
    /// the first pair with both counts empty. `nil` when there is no room.
    public func firstFreeStart(for length: MoveLength) -> Int? {
        let slots = slots
        return stride(from: 0, to: Self.slotCount, by: length.counts).first { start in
            let counts = start..<(start + length.counts)
            return counts.upperBound <= Self.slotCount && counts.allSatisfy { slots[$0] == nil }
        }
    }

    /// The counts a card of `length` lands on when dropped on `count`: a long card snaps to the
    /// pair that holds it. `nil` for a count off the train.
    public static func dropTarget(for length: MoveLength, at count: Int) -> Range<Int>? {
        guard (0..<slotCount).contains(count) else { return nil }
        return Placement.counts(for: length, at: count)
    }

    /// Puts a card on a count, snapped to its pair if it is long. Cards it lands on come off,
    /// as a tray card dropped on a filled count replaces it.
    public mutating func place(_ move: MoveID, length: MoveLength = .one, at index: Int) throws {
        try validate(index)
        let counts = Placement.counts(for: length, at: index)
        var kept = placements.filter { !$0.counts.overlaps(counts) }
        kept.append(Placement(move: move, start: counts.lowerBound, length: length))
        placements = try Self.validated(kept)
    }

    /// Puts a card on the first free spot for its length (`firstFreeStart(for:)`) and returns its
    /// first count. Throws `RoutineError.full` and leaves the routine as it was when there is none.
    @discardableResult
    public mutating func add(_ move: MoveID, length: MoveLength = .one) throws -> Int {
        guard let start = firstFreeStart(for: length) else {
            throw RoutineError.full
        }
        placements = try Self.validated(placements + [Placement(move: move, start: start, length: length)])
        return start
    }

    /// Takes the card that covers a count off, both counts of a long one. An empty count does nothing.
    public mutating func clear(at index: Int) throws {
        try validate(index)
        placements.removeAll { $0.counts.contains(index) }
    }

    /// Takes every card off the train. How often to dance it stays as it is.
    public mutating func clearAll() {
        placements = []
    }

    /// Moves the card that covers `source` to `destination`, snapped to a pair if it is long. The
    /// cards on its new counts swap into the counts it left, keeping their order, so a card is
    /// never lost by accident. When they don't fit there it throws `RoutineError.doesNotFit` and
    /// nothing changes. An empty source does nothing.
    public mutating func moveCard(from source: Int, to destination: Int) throws {
        try validate(source)
        try validate(destination)
        guard let moving = placement(covering: source) else { return }
        let target = Placement.counts(for: moving.length, at: destination)
        guard target.lowerBound != moving.start else { return }

        let displaced = placements.filter { $0 != moving && $0.counts.overlaps(target) }
        let untouched = placements.filter { $0 != moving && !$0.counts.overlaps(target) }
        let swapped = displaced.map { $0.starting(at: $0.start - target.lowerBound + moving.start) }
        let freed = moving.counts
        let fitsWhereTheCardWas = swapped.allSatisfy {
            $0.start >= freed.lowerBound && $0.counts.upperBound <= freed.upperBound
        }
        guard fitsWhereTheCardWas else {
            throw RoutineError.doesNotFit
        }
        placements = try Self.validated(untouched + swapped + [moving.starting(at: target.lowerBound)])
    }

    private func validate(_ index: Int) throws {
        guard (0..<Self.slotCount).contains(index) else {
            throw RoutineError.slotOutOfRange(index)
        }
    }

    /// The cards ordered by count; throws for one off the train, a long one off its pair, or two
    /// on the same count.
    static func validated(_ placements: [Placement]) throws -> [Placement] {
        let sorted = placements.sorted { $0.start < $1.start }
        var covered = Set<Int>()
        for placement in sorted {
            guard placement.start >= 0, placement.counts.upperBound <= slotCount else {
                throw RoutineError.slotOutOfRange(placement.start)
            }
            guard placement.start.isMultiple(of: placement.length.counts) else {
                throw RoutineError.misaligned(start: placement.start)
            }
            for count in placement.counts where !covered.insert(count).inserted {
                throw RoutineError.overlapping(count: count)
            }
        }
        return sorted
    }
}

// MARK: - Saved form

extension Routine {
    private enum CodingKeys: String, CodingKey {
        case placements
        case slots
        case repeatCount
    }

    /// Reads `placements` (F20) when they are valid and match `slots`; otherwise each move in
    /// `slots` becomes a one-count card. So a file from before F20, or from a newer version whose
    /// cards this one can't read, still loads every move.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let slots = try container.decode([MoveID?].self, forKey: .slots)
        guard slots.count == Self.slotCount else {
            throw DecodingError.dataCorruptedError(
                forKey: .slots,
                in: container,
                debugDescription: "Expected \(Self.slotCount) slots, found \(slots.count)."
            )
        }
        // Lenient on purpose, like `RepeatCount`: cards this version can't read (for example a
        // length from a newer version) fall back to `slots` instead of losing the routine.
        let saved = (try? container.decodeIfPresent([Placement].self, forKey: .placements)) ?? nil
        self.placements = Self.placements(saved, matching: slots) ?? Self.oneCountPlacements(from: slots)
        self.repeatCount = try container.decode(RepeatCount.self, forKey: .repeatCount)
    }

    /// Writes the cards and, for builds from before F20, the move on each count.
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(placements, forKey: .placements)
        try container.encode(slots, forKey: .slots)
        try container.encode(repeatCount, forKey: .repeatCount)
    }

    /// The saved cards, if they are valid and put the same move on every count as `slots`.
    static func placements(_ saved: [Placement]?, matching slots: [MoveID?]) -> [Placement]? {
        guard let saved, let valid = try? validated(saved) else { return nil }
        var routine = Routine()
        routine.placements = valid
        return routine.slots == slots ? valid : nil
    }

    static func oneCountPlacements(from slots: [MoveID?]) -> [Placement] {
        slots.enumerated().compactMap { count, move in
            move.map { Placement(move: $0, start: count) }
        }
    }
}
