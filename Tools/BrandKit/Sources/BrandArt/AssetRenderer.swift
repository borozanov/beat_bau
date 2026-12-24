import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

/// Turns a SwiftUI drawing into a PNG of exactly the asset's size, in sRGB. No files here:
/// `AssetFolder` saves the result.
@MainActor
public struct AssetRenderer {
    public init() {}

    public func png(of artwork: some View, for spec: AssetSpec) throws -> Data {
        let renderer = ImageRenderer(content: artwork.frame(width: spec.size.width, height: spec.size.height))
        renderer.scale = 1
        let bitmap = try emptyBitmap(for: spec)
        renderer.render { _, draw in
            draw(bitmap)
        }
        guard let image = bitmap.makeImage() else {
            throw BrandError.renderingFailed(asset: spec.name)
        }
        return try encode(image, for: spec)
    }

    /// The bitmap a picture is drawn straight into, on the processor. Going through
    /// `ImageRenderer.cgImage` came out one colour step apart at some edges from run to run, so a
    /// saved icon looked changed in git when it wasn't. An opaque asset gets no alpha channel at
    /// all, not just a filled one.
    private func emptyBitmap(for spec: AssetSpec) throws -> CGContext {
        let alpha: CGImageAlphaInfo = spec.isOpaque ? .noneSkipLast : .premultipliedLast
        guard
            let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
            let context = CGContext(
                data: nil,
                width: spec.pixelWidth,
                height: spec.pixelHeight,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: colorSpace,
                bitmapInfo: alpha.rawValue
            )
        else {
            throw BrandError.renderingFailed(asset: spec.name)
        }
        context.clear(CGRect(origin: .zero, size: spec.size))
        return context
    }

    private func encode(_ image: CGImage, for spec: AssetSpec) throws -> Data {
        let data = NSMutableData()
        guard
            let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)
        else {
            throw BrandError.encodingFailed(asset: spec.name)
        }
        CGImageDestinationAddImage(destination, image, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw BrandError.encodingFailed(asset: spec.name)
        }
        return data as Data
    }
}
