import AvatarKit
import Testing
import WorldKit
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
        let dancer = DancerSelection(avatar: AvatarID(rawValue: "notAnAvatar"), skin: .ocean)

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

    // MARK: - The place (F22)

    @Test func test_starter_whenCreated_dancesInTheStudio() {
        // Arrange / Act
        let place = DancerSelection.starter.place

        // Assert
        #expect(place == .studio)
    }

    @Test func test_resolved_whenPlaceIsUnknown_movesToTheStudio() {
        // Arrange
        let selection = DancerSelection(avatar: .girl, skin: .berry, place: WorldID(rawValue: "volcanoIsland"))

        // Act
        let resolved = selection.resolved()

        // Assert
        #expect(resolved == DancerSelection(avatar: .girl, skin: .berry, place: .studio))
    }

    @Test func test_resolved_whenAvatarIsUnknown_keepsAKnownPlace() {
        // Arrange
        let selection = DancerSelection(avatar: AvatarID(rawValue: "dragon"), skin: .sunny, place: .jungle)

        // Act
        let resolved = selection.resolved()

        // Assert
        #expect(resolved == DancerSelection(avatar: .bau, skin: .sunny, place: .jungle))
    }
}
