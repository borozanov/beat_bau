import Foundation

/// Draws the brand pictures and saves them, one after the other.
@MainActor
public struct BrandPainter {
    private let renderer = AssetRenderer()

    public init() {}

    /// Every picture, in a folder per store. Returns the files.
    @discardableResult
    public func drawEverything(into folder: AssetFolder) throws -> [URL] {
        try BrandAsset.allCases.map { asset in
            try folder.save(png(of: asset), as: asset.spec().fileName)
        }
    }

    /// Only the app icon's three looks, straight into Xcode's `AppIcon.appiconset`.
    @discardableResult
    public func drawAppIcon(into appIconSet: AssetFolder) throws -> [URL] {
        try BrandAsset.appIcons.map { asset in
            try appIconSet.save(png(of: asset), as: URL(filePath: asset.spec().fileName).lastPathComponent)
        }
    }

    func png(of asset: BrandAsset) throws -> Data {
        let spec = try asset.spec()
        return try renderer.png(of: asset.artwork(size: spec.size), for: spec)
    }
}
