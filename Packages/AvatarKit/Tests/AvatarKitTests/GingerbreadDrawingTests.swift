import SwiftUI
import Testing
@testable import AvatarKit

/// The gingerbread man's shape (F25): short biscuit arms that stay in the picture when he tips with
/// them straight out, thick legs that stand on the ground, spice on the biscuit and not beside it,
/// and colours that read as baked.
struct GingerbreadDrawingTests {
    private static var look: GingerbreadLook? {
        if case let .gingerbread(look) = AvatarDefinition.gingerbread.figure {
            return look
        }
        return nil
    }

    /// Baked: darkest at the edge, lighter with every ring of the crust, golden in the middle. The
    /// dark edge is also what shows an arm where it crosses the body.
    @Test func test_crust_whenShipped_getsLighterTowardsTheMiddle() throws {
        // Arrange
        let look = try #require(Self.look)

        // Act
        let fromTheEdgeIn = ([look.edge] + look.crust + [look.biscuit]).map(Self.luminance(of:))

        // Assert
        #expect(zip(fromTheEdgeIn, fromTheEdgeIn.dropFirst()).allSatisfy { $0 < $1 })
    }

    /// The icing is what makes him a gingerbread man: it must stand out from the biscuit.
    @Test func test_icing_whenShipped_isMuchLighterThanTheBiscuit() throws {
        // Arrange
        let look = try #require(Self.look)

        // Act
        let icing = Self.luminance(of: look.icing)

        // Assert
        #expect(icing > 3 * Self.luminance(of: look.biscuit))
    }

    /// A biscuit's arm is a stub: it ends short of the hand, but past the elbow.
    @Test func test_stub_whenArmIsStraight_endsBetweenTheElbowAndTheHand() {
        // Arrange
        let arm = HumanoidSkeleton(pose: Pose(leftArm: Limb(upper: 90, lower: 0))).leftArm

        // Act
        let stub = GingerbreadDrawing.stub(of: arm)

        // Assert
        #expect(stub.tip.x > arm.joint.x && stub.tip.x < arm.tip.x)
    }

    /// Shortening an arm never moves its shoulder or its elbow, so it still bends where the
    /// skeleton does.
    @Test func test_stub_whenArmIsBent_keepsTheShoulderAndTheElbow() {
        // Arrange
        let arm = HumanoidSkeleton(pose: Pose(leftArm: Limb(upper: 30, lower: 110))).leftArm

        // Act
        let stub = GingerbreadDrawing.stub(of: arm)

        // Assert
        #expect(stub.root == arm.root && stub.joint == arm.joint)
    }

    /// Tipped over with his arms straight out he is at his widest: he must still fit the stage.
    @Test(arguments: [0, 1])
    func test_reach_whenCookieHopTips_staysInsideTheFigureWidth(count: Int) throws {
        // Arrange
        let hop = try #require(MotionSet.gingerbread.animation(for: .cookieHop, countInMove: count))
        let skeleton = HumanoidSkeleton(pose: hop.onBeat)

        // Act
        let reach = [skeleton.leftArm, skeleton.rightArm]
            .map { abs(GingerbreadDrawing.stub(of: $0).tip.x + hop.onBeat.sway) + GingerbreadDrawing.handHalfWidth }
            .max() ?? .infinity

        // Assert
        #expect(reach <= FigureLayout.figureWidth / 2)
    }

    /// His feet are thicker than everyone's, but his soles sit where theirs do, so jumps and
    /// crouches land the same.
    @Test func test_leg_whenStanding_reachesTheGroundLikeEveryonesFeet() {
        // Arrange
        let leg = HumanoidSkeleton(pose: .neutral).leftLeg

        // Act
        let sole = GingerbreadDrawing.leg(of: leg).tip.y + GingerbreadDrawing.footHalfWidth

        // Assert
        #expect(abs(sole - (leg.tip.y + HumanoidSkeleton.Proportion.footRadius)) < 1e-9)
    }

    /// Raising the foot never moves the hip or the knee, so the leg still bends where the skeleton does.
    @Test func test_leg_whenKneeIsLifted_keepsTheHipAndTheKnee() {
        // Arrange
        let leg = HumanoidSkeleton(pose: Pose(leftLeg: Limb(upper: 60, lower: -20))).leftLeg

        // Act
        let biscuitLeg = GingerbreadDrawing.leg(of: leg)

        // Assert
        #expect(biscuitLeg.root == leg.root && biscuitLeg.joint == leg.joint)
    }

    /// A speck of spice past the edge would float in the air beside him.
    @Test func test_specks_whenShipped_lieOnTheBiscuit() {
        // Arrange
        let body = GingerbreadDrawing.bodyOutline
        let head = GingerbreadDrawing.headOutline

        // Act
        let areOnTheBiscuit = GingerbreadDrawing.bodySpecks.allSatisfy { body.contains($0.center) }
            && GingerbreadDrawing.headSpecks.allSatisfy { head.contains($0.center) }

        // Assert
        #expect(areOnTheBiscuit)
    }

    /// Relative luminance, from the colour's linear components.
    private static func luminance(of color: Color) -> Float {
        let resolved = color.resolve(in: EnvironmentValues())
        return 0.2126 * resolved.linearRed + 0.7152 * resolved.linearGreen + 0.0722 * resolved.linearBlue
    }
}
