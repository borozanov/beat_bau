import CoreGraphics
import Testing
@testable import BrandArt

struct BrandAssetTests {
    static let banners = BrandAsset.allCases.filter { $0.safeArea != nil }

    /// The App Store turns down an icon with an alpha channel.
    @Test(arguments: BrandAsset.appIcons)
    func test_spec_forAnAppIcon_isOpaque(asset: BrandAsset) throws {
        #expect(try asset.spec().isOpaque)
    }

    @Test(arguments: BrandAsset.appIcons)
    func test_spec_forAnAppIcon_isTheSquareXcodeWants(asset: BrandAsset) throws {
        #expect(try asset.spec().size == CGSize(width: 1024, height: 1024))
    }

    /// Google Play asks for 32-bit PNG: with an alpha channel, unlike everything else in a store.
    @Test func test_spec_forThePlayIcon_hasAnAlphaChannel() throws {
        #expect(try !BrandAsset.playIcon.spec().isOpaque)
    }

    @Test(arguments: banners)
    func test_spec_forABanner_isOpaque(asset: BrandAsset) throws {
        #expect(try asset.spec().isOpaque)
    }

    @Test(arguments: banners)
    func test_safeArea_forABanner_isInsideThePicture(asset: BrandAsset) throws {
        let picture = CGRect(origin: .zero, size: try asset.spec().size)
        let safeArea = try #require(asset.safeArea)

        #expect(picture.contains(safeArea))
    }
}
