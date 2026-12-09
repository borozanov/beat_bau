/// How many columns the tray's cards stand in. Pure, so the rule is unit-tested.
///
/// The tray shares the train's columns: four on a narrow board (an iPhone), eight on a wide one.
/// A dancer with a move of its own (F13) has one more card than two rows of four hold. A third
/// row would squeeze the cards below the 60 pt touch target on the smallest iPhone, so a narrow
/// tray takes a fifth column instead, with room for ten cards; the view sets its cards a little
/// closer together then. A wide board has the height for a second row and keeps its columns.
/// More cards than that is the bigger tray of F1 (docs/ROADMAP.md).
public enum TrayLayout {
    /// The rows a narrow tray keeps.
    static let narrowRows = 2

    /// The tray's columns for `cardCount` cards on a board of `boardColumns` columns (the
    /// train's). Never less than one.
    public static func columns(forCards cardCount: Int, boardColumns: Int) -> Int {
        guard boardColumns > 0 else { return 1 }
        let isNarrow = boardColumns < Routine.slotCount
        guard isNarrow, cardCount > boardColumns * narrowRows else { return boardColumns }
        return boardColumns + 1
    }
}
