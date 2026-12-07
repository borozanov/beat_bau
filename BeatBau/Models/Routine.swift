import AvatarKit
import Foundation

enum RoutineError: Error, Equatable {
    case slotOutOfRange(Int)
}

/// How many times the full 8-count is danced.
enum RepeatCount: Int, Codable, CaseIterable, Sendable {
    case once = 1
    case twice = 2
    case fourTimes = 4

    /// What a value this app version doesn't know (from a newer version) is read as.
    static let unknownValueDefault = RepeatCount.once

    /// Lenient on purpose: an unknown repeat count must not make the whole routine unreadable
    /// (docs/ARCHITECTURE.md §9, "Evolving a saved format").
    init(from decoder: any Decoder) throws {
        let rawValue = try decoder.singleValueContainer().decode(Int.self)
        self = RepeatCount(rawValue: rawValue) ?? Self.unknownValueDefault
    }

    var next: RepeatCount {
        switch self {
        case .once: .twice
        case .twice: .fourTimes
        case .fourTimes: .once
        }
    }
}

/// Everything the child has built: one optional move per count plus the playback settings.
/// How it looks (the dancer) is not part of it; see `DancerSelection`.
struct Routine: Equatable, Codable, Sendable {
    static let slotCount = 8

    private(set) var slots: [MoveID?]
    var repeatCount: RepeatCount
    var isMirrored: Bool
    var hasCountIn: Bool

    init(
        repeatCount: RepeatCount = .once,
        isMirrored: Bool = false,
        hasCountIn: Bool = true
    ) {
        self.slots = Array(repeating: nil, count: Self.slotCount)
        self.repeatCount = repeatCount
        self.isMirrored = isMirrored
        self.hasCountIn = hasCountIn
    }

    init(from decoder: any Decoder) throws {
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
        self.isMirrored = try container.decode(Bool.self, forKey: .isMirrored)
        self.hasCountIn = try container.decode(Bool.self, forKey: .hasCountIn)
    }

    /// The move on a count, or `nil` for an empty or non-existent slot.
    func move(at index: Int) -> MoveID? {
        slots.indices.contains(index) ? slots[index] : nil
    }

    mutating func place(_ move: MoveID, at index: Int) throws {
        try validate(index)
        slots[index] = move
    }

    mutating func clear(at index: Int) throws {
        try validate(index)
        slots[index] = nil
    }

    /// Moves a card to another slot. If the destination is occupied the two cards swap,
    /// so a card is never lost by accident.
    mutating func moveCard(from source: Int, to destination: Int) throws {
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
