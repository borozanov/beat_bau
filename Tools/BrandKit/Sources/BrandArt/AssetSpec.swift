import CoreGraphics

/// One picture file: its name, its exact size and whether it may be see-through.
public struct AssetSpec: Equatable, Sendable {
    /// The file's name without its extension, with its subfolder; every asset is a PNG.
    public let name: String
    public let pixelWidth: Int
    public let pixelHeight: Int
    /// Stores reject an alpha channel in icons and banners; only a logo is see-through.
    public let isOpaque: Bool

    /// The largest side any store or site asks for, with room to spare.
    static let maxSide = 8192

    public init(name: String, pixelWidth: Int, pixelHeight: Int, isOpaque: Bool) throws {
        let sides = 1...Self.maxSide
        guard sides.contains(pixelWidth), sides.contains(pixelHeight) else {
            throw BrandError.invalidSize(asset: name, width: pixelWidth, height: pixelHeight)
        }
        self.name = name
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.isOpaque = isOpaque
    }

    public var fileName: String { "\(name).png" }

    var size: CGSize { CGSize(width: pixelWidth, height: pixelHeight) }
}
