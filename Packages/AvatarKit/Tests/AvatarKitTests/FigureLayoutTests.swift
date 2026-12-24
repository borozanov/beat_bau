import CoreGraphics
import Testing
@testable import AvatarKit

struct FigureLayoutTests {
    private static let tolerance = 1e-9
    private static let neutralHead = HumanoidSkeleton(pose: .neutral).head
    private static let portraitSize = CGSize(width: 72, height: 72)
    /// The widest rim round a face, as a share of the face: 3 pt on the 34 pt one in the picker.
    private static let widestRim = 3.0 / 34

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

    /// The robot's antenna bulb, the highest point of any head, stays in the frame.
    @Test func test_portrait_whenNeutralPose_keepsRobotAntennaInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let bulbTop = layout.place(CGPoint(x: Self.neutralHead.x, y: Self.neutralHead.y - RobotDrawing.antennaReach))

        // Assert
        #expect(bulbTop.y > 0)
    }

    /// The discs on the sides of the robot's head stay in the frame.
    /// The fins on the sides of the dino's head stay in the frame.
    @Test func test_portrait_whenNeutralPose_keepsDinoFinsInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let finTip = layout.place(CGPoint(x: Self.neutralHead.x + DinoDrawing.finReach, y: Self.neutralHead.y))

        // Assert
        #expect(finTip.x < Self.portraitSize.width)
    }

    /// The bumps on top of the dino's head stay in the frame.
    @Test func test_portrait_whenNeutralPose_keepsDinoCrestInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let crestTop = layout.place(CGPoint(x: Self.neutralHead.x, y: Self.neutralHead.y - DinoDrawing.crestReach))

        // Assert
        #expect(crestTop.y > 0)
    }

    /// The bobble on the penguin's hat stays in the frame.
    @Test func test_portrait_whenNeutralPose_keepsPenguinBobbleInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let bobbleTop = layout.place(CGPoint(x: Self.neutralHead.x, y: Self.neutralHead.y - PenguinDrawing.hatReach))

        // Assert
        #expect(bobbleTop.y > 0)
    }

    /// The brim of the penguin's hat, the widest part of its head, stays in the frame.
    @Test func test_portrait_whenNeutralPose_keepsPenguinHatBrimInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let brimEdge = layout.place(CGPoint(x: Self.neutralHead.x + PenguinDrawing.brimReach, y: Self.neutralHead.y))

        // Assert
        #expect(brimEdge.x < Self.portraitSize.width)
    }

    @Test func test_portrait_whenNeutralPose_keepsRobotHeadDiscsInside() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let discEdge = layout.place(CGPoint(x: Self.neutralHead.x + RobotDrawing.discReach, y: Self.neutralHead.y))

        // Assert
        #expect(discEdge.x < Self.portraitSize.width)
    }

    /// The unicorn's horn, the highest point of any head, stays whole: a round face has a rim drawn
    /// over its edge, which would cover the tip of a horn that only just fits the frame.
    @Test func test_portrait_whenHeadHasAHorn_keepsItsTipClearOfTheRim() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead, reach: UnicornDrawing.hornReach)

        // Act
        let hornTip = layout.place(CGPoint(x: Self.neutralHead.x, y: Self.neutralHead.y - UnicornDrawing.hornReach))

        // Assert
        #expect(hornTip.y > Self.widestRim * Self.portraitSize.height)
    }

    /// Making room for the horn must not cost the face: the chin stays clear of the rim too.
    @Test func test_portrait_whenHeadHasAHorn_keepsItsChinClearOfTheRim() {
        // Arrange
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead, reach: UnicornDrawing.hornReach)

        // Act
        let chin = layout.place(CGPoint(x: Self.neutralHead.x, y: Self.neutralHead.y + HumanoidSkeleton.Proportion.headRadius))

        // Assert
        #expect(chin.y < (1 - Self.widestRim) * Self.portraitSize.height)
    }

    /// Only a head too high for the frame moves down: everyone else's portrait stays as it is.
    @Test func test_portrait_whenHeadFitsTheFrame_staysWhereItIs() {
        // Arrange
        let usual = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead)

        // Act
        let layout = FigureLayout.portrait(in: Self.portraitSize, head: Self.neutralHead, reach: HumanoidSkeleton.Proportion.headRadius)

        // Assert
        #expect(layout == usual)
    }

    // MARK: - The canvas's extra room (I-043)

    /// The horn's tip, the highest point of any dancer, at the top of the highest hop of any move.
    @Test func test_bleed_whenUnicornJumps_keepsTheHornInside() {
        // Arrange
        let highestHead = Self.allKeyframes.map { -HumanoidSkeleton(pose: $0).head.y }.max() ?? .infinity

        // Act
        let hornTip = highestHead + UnicornDrawing.hornReach

        // Assert
        #expect(hornTip <= HumanoidSkeleton.Proportion.totalHeight + FigureLayout.bleed)
    }

    /// The widest any dancer reaches: the hand in a sway, with the biggest hand on it.
    @Test func test_bleed_whenDancerSways_keepsTheHandInside() {
        // Arrange
        let widestHand = Self.allKeyframes.map { pose in
            let skeleton = HumanoidSkeleton(pose: pose)
            return max(abs(skeleton.leftArm.tip.x + pose.sway), abs(skeleton.rightArm.tip.x + pose.sway))
        }.max() ?? .infinity

        // Act
        let edge = widestHand + GingerbreadDrawing.handHalfWidth

        // Assert
        #expect(edge <= FigureLayout.figureWidth / 2 + FigureLayout.bleed)
    }

    @Test func test_bleed_whenSpaceIsTwiceAsBig_isTwiceAsBig() {
        // Arrange
        let small = FigureLayout.bleed(in: CGSize(width: 100, height: 100))

        // Act
        let big = FigureLayout.bleed(in: CGSize(width: 200, height: 200))

        // Assert
        #expect(abs(big - 2 * small) < Self.tolerance)
    }

    /// Every keyframe of every dancer, on both sides.
    private static var allKeyframes: [Pose] {
        AvatarCatalog.definitions.flatMap { dancer in
            (Array(dancer.motion.animations.values) + Array(dancer.motion.secondCounts.values)).flatMap { move in
                [move.offBeat, move.onBeat, move.offBeat.mirrored(), move.onBeat.mirrored()]
            }
        }
    }
}
