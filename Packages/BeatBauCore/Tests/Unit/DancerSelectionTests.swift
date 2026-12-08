import AvatarKit
import Testing
@testable import BeatBauCore

struct DancerSelectionTests {
    @Test func test_starter_whenCreated_wearsStarterAvatarsDefaultSkin() {
        // Arrange
        let defaultSkin = AvatarCatalog.info(for: .bau)?.defaultSkin

        // Act
        let starter = DancerSelection.starter

        // Assert
        #expect(starter.skin == defaultSkin)
    }

    @Test func test_resolved_whenAvatarAndSkinAreKnown_returnsSameSelection() {
        // Arrange
        let dancer = DancerSelection(avatar: .bau, skin: .ocean)

        // Act
        let resolved = dancer.resolved()

        // Assert
        #expect(resolved == dancer)
    }

    @Test func test_resolved_whenAvatarIsUnknown_returnsStarter() {
        // Arrange
        let dancer = DancerSelection(avatar: AvatarID(rawValue: "unicorn"), skin: .ocean)

        // Act
        let resolved = dancer.resolved()

        // Assert
        #expect(resolved == .starter)
    }

    @Test func test_resolved_whenSkinIsUnknown_keepsAvatarInItsDefaultSkin() {
        // Arrange
        let dancer = DancerSelection(avatar: .bau, skin: SkinID(rawValue: "plaid"))

        // Act
        let resolved = dancer.resolved()

        // Assert
        #expect(resolved == DancerSelection(avatar: .bau, skin: .sunny))
    }
}
