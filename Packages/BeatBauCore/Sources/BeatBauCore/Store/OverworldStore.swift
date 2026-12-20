import Foundation
import Observation
import WorldKit

/// The overworld, the app's first screen (F23, D17): the islands in path order, the world the child
/// is in now, and what a tap on an island opens. Reads the shared `QuestBook`, so a champion beaten
/// shows on the islands the moment the battle records it. Opening the studio or a world's map is the
/// screen's job: the store only says which one a tap opens, and nothing for a closed island or the
/// fog.
///
/// After a new champion's win the path grows to the next island once, when the overworld shows
/// again: until then that island is held back as it was. The store remembers which champions were
/// beaten when the overworld last showed, for this launch only; nothing new is saved, so a relaunch
/// shows every island as it is.
@MainActor
@Observable
public final class OverworldStore {
    /// The champions beaten when the overworld last showed; `nil` until it first shows.
    private var beatenWhenShown: Set<RivalID>?

    @ObservationIgnored private let overworld: Overworld
    @ObservationIgnored private let book: QuestBook

    public init(overworld: Overworld = .alpha, book: QuestBook) {
        self.overworld = overworld
        self.book = book
    }

    /// Every island in path order: the studio, each world, the fog; the arrival held back.
    public var islands: [Island] {
        overworld.islands(in: book.progress, holdingBack: arrival?.world)
    }

    /// The world the child is in now, where their dancer stands: the world before the arrival
    /// until the path has grown to it.
    public var currentWorld: WorldScript? {
        overworld.currentWorld(in: book.progress, holdingBack: arrival?.world)
    }

    /// The world the path grows to when the overworld next shows: the one a champion beaten since
    /// it last showed has opened. `nil` at launch, after a rematch, and after the last champion.
    public var arrival: WorldScript? {
        overworld.arrival(since: beatenWhenShown, in: book.progress)
    }

    /// What a tap on an island opens, or `nil` while it can't be visited (held back included).
    public func destination(of island: IslandID) -> IslandDestination? {
        overworld.destination(of: island, in: book.progress, holdingBack: arrival?.world)
    }

    /// The overworld shows: the path grows to the arrival, if there is one, and the champions beaten
    /// now are remembered, so each win grows the path only once. Call it inside an animation to show
    /// the path growing.
    public func show() {
        beatenWhenShown = overworld.championsBeaten(in: book.progress)
    }
}
