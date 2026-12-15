import AvatarKit
import Foundation

/// The cards a battle's tray offers. A guided battle keeps the choice small, for 5-year-olds: only
/// the moves in the phrase and one more. A rematch offers every core move, like the studio.
public enum BattleTray {
    /// How many moves a guided tray adds to the moves in play, so the choice is still a choice.
    public static let extraMoves = 1

    /// The moves on offer, in the catalog's order (the studio shelf's order). Core moves only, long
    /// ones (F20) too: a Copy phrase never holds a special move, so it could never be right.
    public static func moves(for phrase: [MoveID], guidance: Battle.Guidance, catalog: MoveCatalog) -> [MoveInfo] {
        let core = catalog.moves.filter(\.isCore)
        guard guidance == .guided else { return core }
        let inPlay = Set(phrase)
        let extras = core.lazy.map(\.id).filter { !inPlay.contains($0) }.prefix(extraMoves)
        let offered = inPlay.union(extras)
        return core.filter { offered.contains($0.id) }
    }
}
