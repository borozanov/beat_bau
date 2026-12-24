import Foundation

/// What can go wrong while drawing or saving a picture.
public enum BrandError: Error, Equatable, LocalizedError {
    case invalidSize(asset: String, width: Int, height: Int)
    case renderingFailed(asset: String)
    case encodingFailed(asset: String)
    case notAFolder(path: String)

    public var errorDescription: String? {
        switch self {
        case let .invalidSize(asset, width, height):
            "\(asset): \(width) × \(height) px is not a size a picture can have."
        case let .renderingFailed(asset):
            "\(asset): the picture could not be drawn."
        case let .encodingFailed(asset):
            "\(asset): the picture could not be saved as PNG."
        case let .notAFolder(path):
            "\(path) is a file, not a folder to save pictures in."
        }
    }
}
