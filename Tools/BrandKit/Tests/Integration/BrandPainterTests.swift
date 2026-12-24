import AvatarKit
import BeatBauCore
import Foundation
import ImageIO
import SwiftUI
import Testing
@testable import BrandArt

/// The whole set, drawn for real into a temporary folder, and what the app takes from it.
@MainActor
final class BrandPainterTests {
    private let root = FileManager.default.temporaryDirectory.appending(path: "BrandKit-\(UUID().uuidString)")
    private static let repository = URL(filePath: #filePath).appending(path: "../../../../..").standardizedFileURL
    private static let assetCatalog = repository.appending(path: "BeatBau/Assets.xcassets")
    /// Play Console's limit for the icon.
    private static let playIconMaxBytes = 1024 * 1024

    deinit {
        try? FileManager.default.removeItem(at: root)
    }

    @Test(arguments: BrandAsset.allCases)
    func test_png_ofEveryAsset_hasItsExactSize(asset: BrandAsset) throws {
        let png = try BrandPainter().png(of: asset)

        #expect(try pixelSize(of: png) == asset.spec().size)
    }

    /// Two assets with the same picture would mean one is wired to the wrong drawing. Only the Play
    /// icon and the app icon show the same, in different sizes.
    @Test func test_drawEverything_always_savesNoPictureTwice() throws {
        let files = try BrandPainter().drawEverything(into: AssetFolder(url: root))

        #expect(try Set(files.map { try Data(contentsOf: $0) }).count == BrandAsset.allCases.count)
    }

    @Test func test_png_ofThePlayIcon_staysUnderGooglesLimit() throws {
        let icon = try BrandPainter().png(of: .playIcon)

        #expect(icon.count <= Self.playIconMaxBytes)
    }

    @Test func test_drawAppIcon_always_makesTheFilesTheAssetCatalogNames() throws {
        let drawn = try BrandPainter().drawAppIcon(into: AssetFolder(url: root)).map(\.lastPathComponent)

        let contents = try Data(contentsOf: Self.assetCatalog.appending(path: "AppIcon.appiconset/Contents.json"))
        let named = try JSONDecoder().decode(IconSet.self, from: contents).images.map(\.filename)
        #expect(Set(drawn) == Set(named))
    }

    @Test func test_drawAppIcon_whenTheFolderIsAFile_throwsNotAFolder() throws {
        let file = try AssetFolder(url: root).save(Data([1]), as: "taken")

        #expect(throws: BrandError.notAFolder(path: file.path)) {
            try BrandPainter().drawAppIcon(into: AssetFolder(url: file))
        }
    }

    /// A champion is a surprise the child wins first (D16), so none may show in a store.
    @Test func test_rides_inEveryWagon_carryOnlyStarters() {
        let riders = [Ride.bauAndFriends, .children, .robot, .cargo].flatMap(\.riders).map(\.avatar)

        #expect(OwnedAvatars.starters.isSuperset(of: riders))
    }

    /// The launch screen turns into the splash (F10) without a flash only in the same colour.
    @Test func test_launchBackground_inTheApp_isTheThemesBackground() throws {
        let contents = try Data(contentsOf: Self.assetCatalog.appending(path: "LaunchBackground.colorset/Contents.json"))
        let color = try #require(JSONDecoder().decode(ColorSet.self, from: contents).colors.first).color.components
        let theme = Theme.background.resolve(in: EnvironmentValues())

        #expect([color.red, color.green, color.blue] == [theme.red, theme.green, theme.blue].map { String(format: "%.3f", $0) })
    }

    private func pixelSize(of png: Data) throws -> CGSize {
        let source = try #require(CGImageSourceCreateWithData(png as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        return CGSize(width: image.width, height: image.height)
    }
}

private struct IconSet: Decodable {
    struct Image: Decodable { let filename: String }
    let images: [Image]
}

private struct ColorSet: Decodable {
    struct Entry: Decodable { let color: Value }
    struct Value: Decodable { let components: Components }
    struct Components: Decodable { let red, green, blue: String }
    let colors: [Entry]
}
