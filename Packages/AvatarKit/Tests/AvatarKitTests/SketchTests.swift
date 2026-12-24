import SwiftUI
import Testing
@testable import AvatarKit

/// The small circles every figure is made of (eye highlights, shines, crumbs) are round (I-041).
@MainActor
struct SketchTests {
    /// SwiftUI draws a very small ellipse as a rectangle, however far the canvas is scaled up.
    @Test(arguments: [0.004, 0.008])
    func test_circle_whenVerySmall_leavesItsCornersEmpty(radius: Double) throws {
        // Arrange / Act
        let picture = try Picture(circleOfRadius: radius)

        // Assert: just inside the corner of the square round the circle
        #expect(picture.opacity(atX: -0.95 * radius, y: -0.95 * radius) == 0)
    }

    @Test(arguments: [0.004, 0.008, 0.1])
    func test_circle_whenDrawn_fillsItsMiddle(radius: Double) throws {
        // Arrange / Act
        let picture = try Picture(circleOfRadius: radius)

        // Assert
        #expect(picture.opacity(atX: 0, y: 0) == 255)
    }

    @Test func test_circle_whenRadiusIsZero_drawsNothing() throws {
        // Arrange / Act
        let picture = try Picture(circleOfRadius: 0)

        // Assert
        #expect(picture.opacity(atX: 0, y: 0) == 0)
    }

    /// A circle in the middle of a square canvas, drawn in figure units like a dancer.
    @MainActor
    private struct Picture {
        private static let side = 240
        private static let pointsPerUnit = 1000.0
        private let opacities: [UInt8]

        init(circleOfRadius radius: Double) throws {
            let canvas = Canvas { context, size in
                context.translateBy(x: size.width / 2, y: size.height / 2)
                context.scaleBy(x: Self.pointsPerUnit, y: Self.pointsPerUnit)
                Sketch.circle(at: .zero, radius: radius, color: .black, in: context)
            }
            .frame(width: CGFloat(Self.side), height: CGFloat(Self.side))
            let image = try #require(ImageRenderer(content: canvas).cgImage)
            var pixels = [UInt8](repeating: 0, count: Self.side * Self.side)
            let bitmap = try #require(CGContext(
                data: &pixels, width: Self.side, height: Self.side, bitsPerComponent: 8, bytesPerRow: Self.side,
                space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue
            ))
            bitmap.draw(image, in: CGRect(x: 0, y: 0, width: Self.side, height: Self.side))
            opacities = pixels
        }

        /// How opaque the picture is at a point given in figure units from its middle, 0 to 255.
        func opacity(atX x: Double, y: Double) -> UInt8 {
            let column = Int((x * Self.pointsPerUnit).rounded()) + Self.side / 2
            let row = Int((y * Self.pointsPerUnit).rounded()) + Self.side / 2
            return opacities[row * Self.side + column]
        }
    }
}
