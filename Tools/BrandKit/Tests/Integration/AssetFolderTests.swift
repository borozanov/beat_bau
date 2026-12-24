import Foundation
import Testing
@testable import BrandArt

/// On the real file system, in a temporary folder of its own per test.
final class AssetFolderTests {
    private let root = FileManager.default.temporaryDirectory.appending(path: "BrandKit-\(UUID().uuidString)")

    deinit {
        try? FileManager.default.removeItem(at: root)
    }

    @Test func test_save_whenTheFolderIsMissing_makesItAndSaves() throws {
        let folder = AssetFolder(url: root.appending(path: "a/b"))

        let file = try folder.save(Data([1, 2]), as: "icon.png")

        #expect(try Data(contentsOf: file) == Data([1, 2]))
    }

    @Test func test_save_whenTheFileExists_replacesIt() throws {
        let folder = AssetFolder(url: root)
        try folder.save(Data([1]), as: "icon.png")

        let file = try folder.save(Data([2]), as: "icon.png")

        #expect(try Data(contentsOf: file) == Data([2]))
    }

    @Test func test_save_whenTheFolderIsAFile_throwsNotAFolder() throws {
        let file = try AssetFolder(url: root).save(Data([1]), as: "taken")

        #expect(throws: BrandError.notAFolder(path: file.path)) {
            try AssetFolder(url: file).save(Data([2]), as: "icon.png")
        }
    }
}
