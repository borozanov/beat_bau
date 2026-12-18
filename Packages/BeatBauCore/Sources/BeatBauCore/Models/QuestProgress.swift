import Foundation
import WorldKit

/// What the child has won in Dance-Off Quest (F18): each beaten rival and the most stars earned
/// against it, and each stop passed on a world's path (F21) with its best stars. Kept in
/// `quest.json` (docs/ARCHITECTURE.md §9).
public struct QuestProgress: Equatable, Sendable {
    /// Every beaten rival with its best stars, from 1 to 3. Rivals this app version doesn't know
    /// (from a newer version) are kept, so saving never loses them.
    public private(set) var beaten: [RivalID: Int]
    /// Every passed stop with its best stars, by world. Unknown worlds and stops are kept, like
    /// unknown rivals.
    public private(set) var stops: [WorldID: [StopID: Int]]

    /// Stars out of range are brought into 1…3.
    public init(beaten: [RivalID: Int] = [:], stops: [WorldID: [StopID: Int]] = [:]) {
        self.beaten = beaten.mapValues(Self.clamped)
        self.stops = stops.mapValues { $0.mapValues(Self.clamped) }.filter { !$0.value.isEmpty }
    }

    public func hasBeaten(_ rival: RivalID) -> Bool {
        beaten[rival] != nil
    }

    /// The best stars earned against a rival, or `nil` if it hasn't been beaten.
    public func stars(for rival: RivalID) -> Int? {
        beaten[rival]
    }

    /// The best stars earned at a stop of a world, or `nil` if it hasn't been passed.
    public func stars(forStop stop: StopID, in world: WorldID) -> Int? {
        stops[world]?[stop]
    }

    /// Records a win. A rematch can only raise the best: it never goes down.
    public mutating func recordWin(_ rival: RivalID, stars: Int) {
        beaten[rival] = max(beaten[rival] ?? Stars.fewest, Self.clamped(stars))
    }

    /// Records a stop passed. Playing it again can only raise the best.
    public mutating func recordStop(_ stop: StopID, in world: WorldID, stars: Int) {
        let best = stops[world]?[stop] ?? Stars.fewest
        stops[world, default: [:]][stop] = max(best, Self.clamped(stars))
    }

    private static func clamped(_ stars: Int) -> Int {
        min(max(stars, Stars.fewest), Stars.most)
    }
}
