import Foundation
import Testing
import WorldKit

struct WorldCatalogTests {
    @Test func test_all_startsWithTheStudio() {
        // Arrange / Act
        let first = WorldCatalog.all.first?.id

        // Assert
        #expect(first == .studio)
    }

    @Test func test_all_hasNoWorldTwice() {
        // Arrange / Act
        let ids = WorldCatalog.all.map(\.id)

        // Assert
        #expect(Set(ids).count == ids.count)
    }

    /// The worlds come in the order a child walks them: the jungle, Ice, Candy, then
    /// Clouds.
    @Test func test_all_listsTheWorldsInPathOrder() {
        // Arrange / Act
        let ids = WorldCatalog.all.map(\.id)

        // Assert
        #expect(ids == [.studio, .jungle, .ice, .candy, .clouds])
    }

    @Test func test_info_unknownWorld_isNil() {
        // Arrange / Act
        let info = WorldCatalog.info(for: WorldID(rawValue: "volcanoIsland"))

        // Assert
        #expect(info == nil)
    }

    @Test(arguments: WorldCatalog.all.map(\.id), ["de", "en"])
    func test_label_everyWorld_isTranslated(world: WorldID, language: String) throws {
        // Arrange
        var label = try #require(WorldCatalog.info(for: world)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text != label.key)
    }

    @Test func test_label_englishStudio_resolvesFromThePackageCatalog() throws {
        // Arrange
        var label = try #require(WorldCatalog.info(for: .studio)).label
        label.locale = Locale(identifier: "en")

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == "Dance studio")
    }
}
