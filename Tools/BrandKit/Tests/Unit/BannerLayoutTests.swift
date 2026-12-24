import CoreGraphics
import Testing
@testable import BrandArt

struct BannerLayoutTests {
    private static let aspect = WordmarkShape.aspect
    private static let tolerance: CGFloat = -0.01

    private func layout(_ asset: BrandAsset) throws -> (BannerLayout, size: CGSize, safeArea: CGRect) {
        let size = try asset.spec().size
        let safeArea = try #require(asset.safeArea)
        return (BannerLayout(size: size, safeArea: safeArea, wordmarkAspect: Self.aspect), size, safeArea)
    }

    @Test(arguments: BrandAssetTests.banners)
    func test_wordmark_inEveryBanner_isInTheSafeArea(asset: BrandAsset) throws {
        let (layout, _, safeArea) = try layout(asset)

        #expect(safeArea.insetBy(dx: Self.tolerance, dy: Self.tolerance).contains(layout.wordmark))
    }

    @Test(arguments: BrandAssetTests.banners)
    func test_faces_inEveryBanner_areInTheSafeArea(asset: BrandAsset) throws {
        let (layout, _, safeArea) = try layout(asset)

        #expect(safeArea.insetBy(dx: Self.tolerance, dy: Self.tolerance).contains(layout.faces))
    }

    @Test(arguments: BrandAssetTests.banners)
    func test_groundTop_inEveryBanner_keepsTheWheelsInThePicture(asset: BrandAsset) throws {
        let (layout, size, _) = try layout(asset)

        #expect(layout.groundTop < size.height)
    }

    @Test(arguments: BrandAssetTests.banners)
    func test_wagonsPerSide_inEveryBanner_reachTheEdge(asset: BrandAsset) throws {
        let (layout, size, _) = try layout(asset)

        #expect(layout.middleRide.maxX + CGFloat(layout.wagonsPerSide) * layout.pitch >= size.width - 1)
    }

    @Test func test_wagonsPerSide_whenTheBannerIsOneWagonWide_isZero() {
        let square = CGRect(x: 0, y: 0, width: 100, height: 400)

        let layout = BannerLayout(size: square.size, safeArea: square, wordmarkAspect: Self.aspect)

        #expect(layout.wagonsPerSide == 0)
    }

    @Test func test_hasRoomForCounts_whenTheGroundIsDeep_isTrue() throws {
        let (layout, _, _) = try layout(.appStoreUniversal)

        #expect(layout.hasRoomForCounts)
    }

    @Test func test_hasRoomForCounts_whenTheGroundIsThin_isFalse() throws {
        let (layout, _, _) = try layout(.playFeature)

        #expect(!layout.hasRoomForCounts)
    }
}
