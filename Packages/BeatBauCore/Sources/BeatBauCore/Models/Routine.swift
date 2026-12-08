import AvatarKit
import Foundation

public enum RoutineError: Error, Equatable {
    case slotOutOfRange(Int)
    /// Every count already has a card, so there is no room to add one.
    case full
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

/// Everything the child has built: one optional move per count plus how often to dance it.
/// Every performance counts in; sides are part of the moves (for example wave left/right).
/// How it looks (the dancer) is not part of it; see `DancerSelection`.
public struct Routine: Equatable, Codable, Sendable {
    public static let slotCount = 8

    public private(set) var slots: [MoveID?]
    public var repeatCount: RepeatCount

    public init(repeatCount: RepeatCount = .once) {
        self.slots = Array(repeating: nil, count: Self.slotCount)
        self.repeatCount = repeatCount
    }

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
        self.slots = slots
        self.repeatCount = try container.decode(RepeatCount.self, forKey: .repeatCount)
    }

    /// The move on a count, or `nil` for an empty or non-existent slot.
    public func move(at index: Int) -> MoveID? {
        slots.indices.contains(index) ? slots[index] : nil
    }

    /// No card on any count.
    public var isEmpty: Bool {
        slots.allSatisfy { $0 == nil }
    }

    public mutating func place(_ move: MoveID, at index: Int) throws {
        try validate(index)
        slots[index] = move
    }

    /// The lowest count without a card, or `nil` when every count has one. A gap left by a
    /// removed card is filled before the counts after it.
    public var firstEmptySlot: Int? {
        slots.firstIndex { $0 == nil }
    }

    /// Puts a move on the first empty count and returns that count. Throws `RoutineError.full`
    /// and leaves the routine as it was when every count already has a card.
    @discardableResult
    public mutating func add(_ move: MoveID) throws -> Int {
        guard let index = firstEmptySlot else {
            throw RoutineError.full
        }
        slots[index] = move
        return index
    }

    public mutating func clear(at index: Int) throws {
        try validate(index)
        slots[index] = nil
    }

    /// Takes every card off the train. How often to dance it stays as it is.
    public mutating func clearAll() {
        slots = Array(repeating: nil, count: Self.slotCount)
    }

    /// Moves a card to another slot. If the destination is occupied the two cards swap,
    /// so a card is never lost by accident.
    public mutating func moveCard(from source: Int, to destination: Int) throws {
        try validate(source)
        try validate(destination)
        slots.swapAt(source, destination)
    }

    private func validate(_ index: Int) throws {
        guard slots.indices.contains(index) else {
            throw RoutineError.slotOutOfRange(index)
        }
    }
}
