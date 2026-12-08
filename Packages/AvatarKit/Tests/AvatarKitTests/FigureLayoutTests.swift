import CoreGraphics
import Testing
@testable import AvatarKit

struct FigureLayoutTests {
    private static let tolerance = 1e-9
    private static let neutralHead = HumanoidSkeleton(pose: .neutral).head
    private static let portraitSize = CGSize(width: 72, height: 72)

    // MARK: - Full body

    @Test func test_fullBody_whenCanvasIsWide_keepsHighestJumpInside() {
        // Arrange
        let layout = FigureLayout.fullBody(in: CGSize(width: 400, height: 200))

        // Act
        let top = layout.place(CGPoint(x: 0, y: -HumanoidSkeleton.Proportion.totalHeight))

        // Assert
        #expect(top.y > -Self.tolerance)
    }

    @Test func test_fullBody_whenCanvasIsNarrow_keepsWidestPoseInside() {
        // Arrange
        let layout = FigureLayout.fullBody(in: CGSize(width: 100, height: 400))

        // Act
        let leftEdge = layout.place(CGPoint(x: -FigureLayout.figureWidth / 2, y: 0))

        // Assert
        #expect(leftEdge.x > -Self.tolerance)
    }

    // MARK: - Portrait

    @Test func test_portrait_whenNeutralPose_centresHeadHorizontally() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let head = layout.place(Self.neutralHead)

        // Assert
        #expect(abs(head.x - Self.portraitSize.width / 2) < Self.tolerance)
    }

    /// The tallest hair (the girl's, radius 0.125 around the head's centre) stays in the frame.
    @Test func test_portrait_whenNeutralPose_keepsTopOfHairInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let hairTop = layout.place(CGPoint(x: Self.neutralHead.x, y: Self.neutralHead.y - 0.125))

        // Assert
        #expect(hairTop.y > 0)
    }

    /// The widest hair (the girl's pigtails, 0.205 to the side of the head's centre) stays in the frame.
    @Test func test_portrait_whenNeutralPose_keepsPigtailsInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let pigtailEdge = layout.place(CGPoint(x: Self.neutralHead.x + 0.205, y: Self.neutralHead.y))

        // Assert
        #expect(pigtailEdge.x < Self.portraitSize.width)
    }

    /// The cat's ear tips (0.155 above the head's centre) stay in the frame.
    @Test func test_portrait_whenNeutralPose_keepsCatEarsInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let earTip = layout.place(CGPoint(x: Self.neutralHead.x, y: Self.neutralHead.y - 0.155))

        // Assert
        #expect(earTip.y > 0)
    }
}
