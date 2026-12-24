import CoreGraphics
import Testing
@testable import BrandArt

struct AssetSpecTests {
    @Test func test_init_whenSizeIsValid_keepsTheSize() throws {
        let spec = try AssetSpec(name: "icon", pixelWidth: 1024, pixelHeight: 500, isOpaque: true)

        #expect(spec.size == CGSize(width: 1024, height: 500))
    }

    @Test func test_init_whenSideIsTheLargestAllowed_doesNotThrow() {
        #expect(throws: Never.self) {
            try AssetSpec(name: "huge", pixelWidth: AssetSpec.maxSide, pixelHeight: 1, isOpaque: true)
        }
    }

    @Test(arguments: [(0, 100), (100, -1), (AssetSpec.maxSide + 1, 100)])
    func test_init_whenASideIsOutOfRange_throwsInvalidSize(width: Int, height: Int) {
        #expect(throws: BrandError.invalidSize(asset: "bad", width: width, height: height)) {
            try AssetSpec(name: "bad", pixelWidth: width, pixelHeight: height, isOpaque: true)
        }
    }

    @Test func test_fileName_always_endsInPNG() throws {
        let spec = try AssetSpec(name: "icon", pixelWidth: 1, pixelHeight: 1, isOpaque: true)

        #expect(spec.fileName == "icon.png")
    }
}
