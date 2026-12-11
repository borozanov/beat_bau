import AvatarKit
import Foundation

/// Whether the child's answer copies the rival's phrase.
public enum CopyResult: Equatable, Sendable {
    case match
    /// The first count that differs: it lights up as the hint.
    case wrong(firstCount: Int)
}

/// Checks memory, never how the child dances: the answer must have the phrase's card on every
/// count, and nothing after the phrase (the rival danced nothing there).
public enum CopyCheck {
    public static func check(answer: [MoveID?], phrase: [MoveID]) -> CopyResult {
        for count in 0..<max(answer.count, phrase.count) {
            let expected = phrase.indices.contains(count) ? phrase[count] : nil
            let given = answer.indices.contains(count) ? answer[count] : nil
            if given != expected {
                return .wrong(firstCount: count)
            }
        }
        return .match
    }

    /// The counts whose card is already right, so they can be ticked as the child's dancer dances
    /// them: a child sees what they got right, not only what to fix.
    public static func rightCounts(answer: [MoveID?], phrase: [MoveID]) -> Set<Int> {
        Set(zip(answer, phrase).enumerated().compactMap { count, pair in
            pair.0 == pair.1 ? count : nil
        })
    }
}
