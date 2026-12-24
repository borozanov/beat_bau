import Foundation
import WorldKit

/// Which places the studio can dance in (F21). It is app state, not WorldKit state: WorldKit only
/// describes what exists. Injected into `DancerStore`.
@MainActor
public protocol PlaceAccess: AnyObject {
    func isOpen(_ place: WorldID) -> Bool
}

/// The places open to the child: the studio always, and each world's place once the world is open
/// on the path (`docs/worlds_plan.md` §5): the jungle from the start, Ice once Rex is beaten, Candy
/// once the penguin is, Clouds once the gingerbread man is. Reads the shared `QuestBook`, so a win
/// opens the next world's place at once.
@MainActor
public final class OpenPlaces: PlaceAccess {
    private let book: QuestBook
    private let path: WorldPath

    public init(book: QuestBook, path: WorldPath = .alpha) {
        self.book = book
        self.path = path
    }

    public func isOpen(_ place: WorldID) -> Bool {
        place == .studio || path.isOpen(place, in: book.progress)
    }
}
