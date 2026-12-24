import Foundation

/// The folder the pictures are saved in; made on the first save if it isn't there yet.
public struct AssetFolder: Sendable {
    public let url: URL

    public init(url: URL) {
        self.url = url
    }

    /// Saves one picture, replacing an older one of the same name, and says where it is. The name
    /// may start with a subfolder.
    @discardableResult
    public func save(_ png: Data, as fileName: String) throws -> URL {
        var isFolder: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isFolder), !isFolder.boolValue {
            throw BrandError.notAFolder(path: url.path)
        }
        let file = url.appending(path: fileName)
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try png.write(to: file, options: .atomic)
        return file
    }
}
