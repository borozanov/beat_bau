import AvatarKit
import Testing
@testable import BeatBauCore

struct TrainLayoutTests {
    @Test func test_wagons_whenTrainIsEmpty_isOneWagonPerCount() {
        // Arrange
        let routine = Routine()

        // Act
        let wagons = TrainLayout.wagons(for: routine)

        // Assert
        #expect(wagons.map(\.counts) == (0..<Routine.slotCount).map { $0..<($0 + 1) })
    }

    @Test func test_wagons_whenWaveOnCountsOneAndTwo_isOneWagonOverBoth() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.wave, length: .two, at: 0)

        // Act
        let first = TrainLayout.wagons(for: routine).first

        // Assert
        #expect(first == TrainLayout.Wagon(counts: 0..<2, move: .wave))
    }

    @Test func test_rows_whenFourColumnsAndWaveOnFirstPair_putsFourCountsInEachRow() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.wave, length: .two, at: 0)

        // Act
        let rows = TrainLayout.rows(for: routine, columns: 4)

        // Assert
        #expect(rows.map { $0.map(\.id) } == [[0, 2, 3], [4, 5, 6, 7]])
    }

    @Test func test_rows_whenEightColumns_isOneRow() throws {
        // Arrange
        var routine = Routine()
        try routine.place(.wave, length: .two, at: 6)

        // Act
        let rows = TrainLayout.rows(for: routine, columns: 8)

        // Assert
        #expect(rows.map { $0.map(\.id) } == [[0, 1, 2, 3, 4, 5, 6]])
    }

    @Test func test_rows_whenColumnsIsZero_stillShowsEveryWagon() {
        // Arrange
        let routine = Routine()

        // Act
        let rows = TrainLayout.rows(for: routine, columns: 0)

        // Assert
        #expect(rows.flatMap { $0 }.count == Routine.slotCount)
    }

    @Test func test_wagons_whenCountsAreShorterThanTheBar_coverOnlyThoseCounts() {
        // Arrange: the battle's answer train, 4 counts, a long spin on 3–4.
        let placements = [Placement(move: .clap, start: 0), Placement(move: .spin, start: 2, length: .two)]

        // Act
        let wagons = TrainLayout.wagons(of: placements, in: 0..<4)

        // Assert
        #expect(wagons.map(\.counts) == [0..<1, 1..<2, 2..<4] && wagons.map(\.move) == [.clap, nil, .spin])
    }

    @Test func test_wagons_whenALongCardReachesPastTheEnd_leavesItsCountEmpty() {
        // Arrange: only count 4 of the range, the long spin goes on to count 5.
        let placements = [Placement(move: .spin, start: 3, length: .two)]

        // Act
        let wagons = TrainLayout.wagons(of: placements, in: 3..<4)

        // Assert
        #expect(wagons == [TrainLayout.Wagon(counts: 3..<4, move: nil)])
    }
}
