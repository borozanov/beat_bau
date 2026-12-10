import Foundation

/// What the child has won in Dance-Off Quest (F18): each beaten rival and the most stars earned
/// against it. Kept in `quest.json` (docs/ARCHITECTURE.md §9).
public struct QuestProgress: Equatable, Sendable {
    /// Every beaten rival with its best stars, from 1 to 3. Rivals this app version doesn't know
    /// (from a newer version) are kept, so saving never loses them.
    public private(set) var beaten: [RivalID: Int]

    /// Stars out of range are brought into 1…3.
    public init(beaten: [RivalID: Int] = [:]) {
        self.beaten = beaten.mapValues(Self.clamped)
    }

    public func hasBeaten(_ rival: RivalID) -> Bool {
        beaten[rival] != nil
    }

    /// The best stars earned against a rival, or `nil` if it hasn't been beaten.
    public func stars(for rival: RivalID) -> Int? {
        beaten[rival]
    }

    /// Records a win. A rematch can only raise the best: it never goes down.
    public mutating func recordWin(_ rival: RivalID, stars: Int) {
        beaten[rival] = max(beaten[rival] ?? Stars.fewest, Self.clamped(stars))
    }

    private static func clamped(_ stars: Int) -> Int {
        min(max(stars, Stars.fewest), Stars.most)
    }
}
