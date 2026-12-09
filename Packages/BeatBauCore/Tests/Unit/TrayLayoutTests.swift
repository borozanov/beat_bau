import Testing
@testable import BeatBauCore

struct TrayLayoutTests {
    private static let narrow = Routine.slotCount / 2
    private static let wide = Routine.slotCount

    @Test func test_columns_whenNarrowBoardHasEightCards_keepsBoardColumns() {
        // Arrange / Act
        let columns = TrayLayout.columns(forCards: 8, boardColumns: Self.narrow)

        // Assert
        #expect(columns == Self.narrow)
    }

    /// The robot's tray: the eight core cards and its robot dance stay in two rows.
    @Test(arguments: [9, 10])
    func test_columns_whenNarrowBoardHasMoreThanTwoRows_addsOneColumn(cards: Int) {
        // Arrange / Act
        let columns = TrayLayout.columns(forCards: cards, boardColumns: Self.narrow)

        // Assert
        #expect(columns == Self.narrow + 1)
    }

    /// Beyond ten cards the tray grows a row; how a bigger tray works is F1's decision.
    @Test func test_columns_whenNarrowBoardHasElevenCards_addsNoMoreThanOneColumn() {
        // Arrange / Act
        let columns = TrayLayout.columns(forCards: 11, boardColumns: Self.narrow)

        // Assert
        #expect(columns == Self.narrow + 1)
    }

    @Test func test_columns_whenWideBoardHasNineCards_keepsBoardColumns() {
        // Arrange / Act
        let columns = TrayLayout.columns(forCards: 9, boardColumns: Self.wide)

        // Assert
        #expect(columns == Self.wide)
    }

    @Test func test_columns_whenTrayIsEmpty_keepsBoardColumns() {
        // Arrange / Act
        let columns = TrayLayout.columns(forCards: 0, boardColumns: Self.narrow)

        // Assert
        #expect(columns == Self.narrow)
    }

    @Test(arguments: [0, -1])
    func test_columns_whenBoardHasNoColumns_returnsOne(boardColumns: Int) {
        // Arrange / Act
        let columns = TrayLayout.columns(forCards: 9, boardColumns: boardColumns)

        // Assert
        #expect(columns == 1)
    }
}
