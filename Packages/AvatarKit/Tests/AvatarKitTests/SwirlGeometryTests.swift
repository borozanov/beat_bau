import CoreGraphics
import Testing
@testable import AvatarKit

/// The spin's swirl: streaks on rings round the dancer, split into the parts behind and in
/// front of the body (I-019).
struct SwirlGeometryTests {
    private static let tolerance = 1e-9
    /// A piece ends on the first point past a side, so it joins the next one without a gap:
    /// that point may sit one sample step (5°) over the line, at most r·flatness·sin 5° ≈ 0.006.
    private static let joinTolerance = 0.01
    private static let hip = CGPoint(x: 0, y: -0.4)

    /// The y of the ring a piece belongs to: the ring centre nearest to its points.
    private static func ringCenterY(of piece: SwirlGeometry.Piece) -> Double {
        let averageY = piece.points.map(\.y).reduce(0, +) / Double(piece.points.count)
        let centers = SwirlGeometry.rings.map { hip.y + $0.offsetFromHip }
        return centers.min { abs($0 - averageY) < abs($1 - averageY) } ?? hip.y
    }

    @Test(arguments: [0.0, 45, 90, 200, 333])
    func test_pieces_whenInFront_lieOnTheNearHalfOfTheirRing(spin: Double) {
        // Arrange / Act
        let pieces = SwirlGeometry(spin: spin, hip: Self.hip).pieces.filter(\.isInFront)

        // Assert: the near half of a flat ring seen from above is its lower half on screen.
        #expect(pieces.allSatisfy { piece in
            piece.points.allSatisfy { $0.y >= Self.ringCenterY(of: piece) - Self.joinTolerance }
        })
    }

    @Test(arguments: [0.0, 45, 90, 200, 333])
    func test_pieces_whenBehind_lieOnTheFarHalfOfTheirRing(spin: Double) {
        // Arrange / Act
        let pieces = SwirlGeometry(spin: spin, hip: Self.hip).pieces.filter { !$0.isInFront }

        // Assert
        #expect(pieces.allSatisfy { piece in
            piece.points.allSatisfy { $0.y <= Self.ringCenterY(of: piece) + Self.joinTolerance }
        })
    }

    @Test func test_pieces_atAnyAngle_taperFromTailToHead() {
        // Arrange / Act
        let pieces = SwirlGeometry(spin: 30, hip: Self.hip).pieces

        // Assert
        #expect(pieces.allSatisfy { piece in
            piece.progress.count == piece.points.count
                && zip(piece.progress, piece.progress.dropFirst()).allSatisfy { $0 < $1 }
        })
    }

    @Test func test_init_whenSpinTurnsAFullTurn_drawsTheSameSwirl() {
        // Arrange
        let start = SwirlGeometry(spin: 30, hip: Self.hip)

        // Act
        let fullTurnLater = SwirlGeometry(spin: 390, hip: Self.hip)

        // Assert
        #expect(zip(start.pieces, fullTurnLater.pieces).allSatisfy { a, b in
            a.isInFront == b.isInFront
                && zip(a.points, b.points).allSatisfy { abs($0.x - $1.x) < 1e-6 && abs($0.y - $1.y) < 1e-6 }
        })
    }

    @Test func test_init_whenSpinAdvances_streaksTurnWithTheBody() {
        // Arrange
        let before = SwirlGeometry(spin: 0, hip: Self.hip)

        // Act
        let after = SwirlGeometry(spin: 20, hip: Self.hip)

        // Assert: the first streak's tail started at the dancer's left side and moved forward,
        // towards the middle (x shrinks as cos), like the left arm does.
        let tailBefore = before.pieces[0].points[0]
        let tailAfter = after.pieces[0].points[0]
        #expect(tailAfter.x < tailBefore.x)
    }
}
