import AvatarKit
import Foundation

/// A rival's phrase on the bar (F20). A script writes a phrase as cards in order (`.copy([.jump,
/// .stomp, .clap, .spin])`); laid out, the cards go back to back from count 1, each on as many
/// counts as it lasts, the way the child's cards go on the answer train. Everything that checks or
/// shows a phrase count by count (`CopyCheck`, hints, ticks, the drum) reads `counts(of:)`, where a
/// long card is on both its counts, as in `Routine.slots`.
public enum PhraseLayout {
    /// The cards back to back from count 1, `times` times over.
    public static func placements(of cards: [MoveID], times: Int = 1, catalog: MoveCatalog) -> [Placement] {
        var start = 0
        var placements: [Placement] = []
        for card in Array(repeating: cards, count: max(times, 0)).joined() {
            let length = catalog.card(for: card).length
            placements.append(Placement(move: card, start: start, length: length))
            start += length.counts
        }
        return placements
    }

    /// How many counts the cards take.
    public static func countTotal(of placements: [Placement]) -> Int {
        placements.last.map(\.counts.upperBound) ?? 0
    }

    /// The move on each count: a long card on both its counts.
    public static func counts(of placements: [Placement]) -> [MoveID] {
        placements.flatMap { Array(repeating: $0.move, count: $0.length.counts) }
    }

    /// The first long card that would start on count 2, 4, 6 or 8: the answer train has no room for
    /// it there (long cards sit on 1–2, 3–4, 5–6, 7–8). `nil` when every card fits.
    public static func firstMisaligned(in placements: [Placement]) -> Placement? {
        placements.first { $0.length.counts > 1 && !$0.start.isMultiple(of: $0.length.counts) }
    }

    /// The whole cards within the first `counts` counts: a long card the cut would split goes too,
    /// so a shorter phrase never ends on half a move.
    public static func wholeCards(of placements: [Placement], within counts: Int) -> [Placement] {
        placements.filter { $0.counts.upperBound <= counts }
    }

    /// The same cards again right after them, `times` times in all.
    public static func repeated(_ placements: [Placement], times: Int) -> [Placement] {
        let total = countTotal(of: placements)
        return (0..<max(times, 0)).flatMap { showing in
            placements.map { $0.starting(at: $0.start + showing * total) }
        }
    }

    /// The cards as a routine; the rest of the bar is empty. Throws `RoutineError` when they don't
    /// fit one bar or a long card is misaligned.
    public static func routine(of placements: [Placement]) throws -> Routine {
        if let misaligned = firstMisaligned(in: placements) {
            // `Routine.place` would snap it to its pair and cover the card before it.
            throw RoutineError.misaligned(start: misaligned.start)
        }
        var routine = Routine()
        for placement in placements {
            try routine.place(placement.move, length: placement.length, at: placement.start)
        }
        return routine
    }
}
