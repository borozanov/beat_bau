import AvatarKit
import Foundation

/// How the train's eight counts become wagons in rows. Pure, so the rule is unit-tested.
///
/// A one-count card or an empty count is one wagon; a long card (F20) is one wagon over its pair.
/// A row holds `columns` counts. Long cards sit on pairs starting at 1, 3, 5 or 7, so with an even
/// number of columns (four on an iPhone, eight on a wide board) no wagon is ever cut by a row's end.
public enum TrainLayout {
    /// One wagon: the counts it covers and its move, `nil` when empty.
    public struct Wagon: Identifiable, Equatable, Sendable {
        public let counts: Range<Int>
        public let move: MoveID?

        /// The wagon's first count, unique on the train.
        public var id: Int { counts.lowerBound }
    }

    /// The wagons, row by row. With an odd or zero number of columns every row still starts on a
    /// new count, and a long card that wouldn't fit stays whole at the end of its row.
    public static func rows(for routine: Routine, columns: Int) -> [[Wagon]] {
        rows(of: wagons(for: routine), columns: columns)
    }

    /// These wagons, row by row, by the same rule (the battle's answer train, which can be shorter
    /// than a bar).
    public static func rows(of wagons: [Wagon], columns: Int) -> [[Wagon]] {
        let perRow = max(columns, 1)
        var rows: [[Wagon]] = []
        var row: [Wagon] = []
        var countsInRow = 0
        for wagon in wagons {
            if countsInRow > 0, countsInRow + wagon.counts.count > perRow {
                rows.append(row)
                row = []
                countsInRow = 0
            }
            row.append(wagon)
            countsInRow += wagon.counts.count
        }
        if !row.isEmpty {
            rows.append(row)
        }
        return rows
    }

    /// The wagons from count 1 to 8.
    public static func wagons(for routine: Routine) -> [Wagon] {
        wagons(of: routine.placements, in: 0..<Routine.slotCount)
    }

    /// The wagons over `counts`: one per card on them, one per empty count. A card that only
    /// partly lies in `counts` is left out, its counts shown empty.
    public static func wagons(of placements: [Placement], in counts: Range<Int>) -> [Wagon] {
        var wagons: [Wagon] = []
        var count = counts.lowerBound
        while count < counts.upperBound {
            if let card = placements.first(where: { $0.start == count && $0.counts.upperBound <= counts.upperBound }) {
                wagons.append(Wagon(counts: card.counts, move: card.move))
                count = card.counts.upperBound
            } else {
                wagons.append(Wagon(counts: count..<(count + 1), move: nil))
                count += 1
            }
        }
        return wagons
    }
}
