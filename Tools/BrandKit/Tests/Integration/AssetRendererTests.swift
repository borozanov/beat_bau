import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import Testing
@testable import BrandArt

/// Draws for real and reads the PNG back, as a store would.
@MainActor
struct AssetRendererTests {
    @Test func test_png_always_hasTheExactPixelSize() throws {
        let spec = try AssetSpec(name: "banner", pixelWidth: 321, pixelHeight: 77, isOpaque: true)

        let image = try decoded(AssetRenderer().png(of: Theme.accent, for: spec))

        #expect(CGSize(width: image.width, height: image.height) == spec.size)
    }

    @Test func test_png_whenOpaque_hasNoAlphaChannel() throws {
        let spec = try AssetSpec(name: "icon", pixelWidth: 8, pixelHeight: 8, isOpaque: true)

        let image = try decoded(AssetRenderer().png(of: Theme.accent, for: spec))

        #expect([.none, .noneSkipLast, .noneSkipFirst].contains(image.alphaInfo))
    }

    @Test func test_png_whenSeeThrough_keepsEmptyPartsClear() throws {
        let spec = try AssetSpec(name: "logo", pixelWidth: 8, pixelHeight: 8, isOpaque: false)

        let image = try decoded(AssetRenderer().png(of: Color.clear, for: spec))

        let first = try pixel(ofFirstIn: image)
        #expect(first.alpha == 0)
    }

    /// The colours come from the app's own `Theme.swift` and must reach the file unchanged.
    @Test func test_png_ofTheThemesAccent_keepsItsColour() throws {
        let spec = try AssetSpec(name: "accent", pixelWidth: 8, pixelHeight: 8, isOpaque: true)
        let accent = Theme.accent.resolve(in: EnvironmentValues())

        let drawn = try pixel(ofFirstIn: decoded(AssetRenderer().png(of: Theme.accent, for: spec)))

        #expect(abs(Double(drawn.red) - Double(accent.red) * 255) <= 1.5)
    }

    /// A dancer stuck in the neutral stance would draw the same picture for every move.
    @Test func test_png_ofADancer_showsTheMove() throws {
        let spec = try AssetSpec(name: "dancer", pixelWidth: 150, pixelHeight: 200, isOpaque: true)
        let renderer = AssetRenderer()

        let jump = try renderer.png(of: StillDancer(avatar: .bau, skin: .sunny, move: .jump, width: 150), for: spec)
        let sway = try renderer.png(of: StillDancer(avatar: .bau, skin: .sunny, move: .sway, width: 150), for: spec)

        #expect(jump != sway)
    }

    private func decoded(_ png: Data) throws -> CGImage {
        let source = try #require(CGImageSourceCreateWithData(png as CFData, nil))
        return try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
    }

    /// The first pixel's red and alpha, read from a bitmap that owns its memory.
    private func pixel(ofFirstIn image: CGImage) throws -> (red: UInt8, alpha: UInt8) {
        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let area = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        context.clear(area)
        context.draw(image, in: area)
        let bytes = try #require(context.data).assumingMemoryBound(to: UInt8.self)
        return (bytes[0], bytes[3])
    }
}
