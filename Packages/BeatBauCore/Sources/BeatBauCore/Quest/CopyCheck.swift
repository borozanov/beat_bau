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
}
