import Foundation
import Observation
import WorldKit

/// The overworld, the app's first screen (F23, D17): the islands in path order, the world the child
/// is in now, and what a tap on an island opens. Reads the shared `QuestBook`, so a champion beaten
/// shows on the islands the moment the battle records it. Opening the studio or a world's map is the
/// screen's job: the store only says which one a tap opens, and nothing for a closed island or the
/// fog.
@MainActor
@Observable
public final class OverworldStore {
    @ObservationIgnored private let overworld: Overworld
    @ObservationIgnored private let book: QuestBook

    public init(overworld: Overworld = .alpha, book: QuestBook) {
        self.overworld = overworld
        self.book = book
    }

    /// Every island in path order: the studio, each world, the fog.
    public var islands: [Island] {
        overworld.islands(in: book.progress)
    }

    /// The world the child is in now, where their dancer stands.
    public var currentWorld: WorldScript? {
        overworld.currentWorld(in: book.progress)
    }

    /// What a tap on an island opens, or `nil` while it can't be visited.
    public func destination(of island: IslandID) -> IslandDestination? {
        overworld.destination(of: island, in: book.progress)
    }
}
