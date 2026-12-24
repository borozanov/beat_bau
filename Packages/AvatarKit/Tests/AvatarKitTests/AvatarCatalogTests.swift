import Foundation
import Testing
@testable import AvatarKit

/// Rules every shipped avatar must follow (docs/ARCHITECTURE.md §4.6).
struct AvatarCatalogTests {
    private static let shippedAvatars = AvatarCatalog.definitions.map(\.id)

    private static func definition(_ id: AvatarID) throws -> AvatarDefinition {
        try #require(AvatarCatalog.definition(for: id))
    }

    @Test(arguments: shippedAvatars)
    func test_motion_whenShippedAvatar_coversEveryCoreMove(avatar: AvatarID) throws {
        // Arrange
        let motion = try Self.definition(avatar).motion

        // Act
        let missing = MoveCatalog.standard.moves.filter { $0.isCore && motion.animation(for: $0.id) == nil }

        // Assert
        #expect(missing.map(\.id).isEmpty)
    }

    @Test(arguments: shippedAvatars)
    func test_motion_whenShippedAvatar_coversItsOwnSpecialMoves(avatar: AvatarID) throws {
        // Arrange
        let motion = try Self.definition(avatar).motion

        // Act
        let missing = MoveCatalog.standard.moves.filter { $0.owner == avatar && motion.animation(for: $0.id) == nil }

        // Assert
        #expect(missing.map(\.id).isEmpty)
    }

    @Test(arguments: shippedAvatars)
    func test_motion_whenShippedAvatar_hasNoOtherAvatarsSpecialMoves(avatar: AvatarID) throws {
        // Arrange
        let motion = try Self.definition(avatar).motion

        // Act
        let foreign = motion.animations.keys.filter { id in
            guard let owner = MoveCatalog.standard.info(id)?.owner else { return false }
            return owner != avatar
        }

        // Assert
        #expect(foreign.isEmpty)
    }

    @Test(arguments: shippedAvatars)
    func test_motion_whenShippedAvatar_hasOnlyCatalogMoves(avatar: AvatarID) throws {
        // Arrange
        let motion = try Self.definition(avatar).motion

        // Act
        let unknown = motion.animations.keys.filter { MoveCatalog.standard.info($0) == nil }

        // Assert
        #expect(unknown.isEmpty)
    }

    @Test func test_definitions_whenShipped_haveUniqueIDs() {
        // Arrange
        let ids = AvatarCatalog.definitions.map(\.id)

        // Act
        let unique = Set(ids)

        // Assert
        #expect(unique.count == ids.count)
    }

    @Test func test_all_whenShipped_listsAvatarsInPickerOrder() {
        // Arrange / Act
        let avatars = AvatarCatalog.all.map(\.id)

        // Assert
        #expect(avatars == [.bau, .boy, .girl, .dog, .cat, .robot, .dino, .penguin, .gingerbread, .unicorn])
    }

    /// The avatars differ in more than colour: each one has a look of its own.
    @Test func test_figures_whenShipped_areAllDifferent() {
        // Arrange
        let figures = AvatarCatalog.definitions.map(\.figure)

        // Act
        let unique = Set(figures)

        // Assert
        #expect(unique.count == figures.count)
    }

    @Test(arguments: shippedAvatars, ["de", "en"])
    func test_label_whenShippedAvatar_isTranslated(avatar: AvatarID, language: String) throws {
        // Arrange
        var label = try #require(AvatarCatalog.info(for: avatar)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text != label.key)
    }

    @Test func test_label_whenEnglish_resolvesAvatarNameFromPackageCatalog() throws {
        // Arrange
        var label = try #require(AvatarCatalog.info(for: .girl)).label
        label.locale = Locale(identifier: "en")

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == "Girl")
    }

    @Test func test_label_whenGermanRobot_resolvesAvatarNameFromPackageCatalog() throws {
        // Arrange
        var label = try #require(AvatarCatalog.info(for: .robot)).label
        label.locale = Locale(identifier: "de")

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == "Roboter")
    }

    @Test(arguments: [("de", "Pinguin"), ("en", "Penguin")])
    func test_label_whenPenguin_resolvesAvatarNameFromPackageCatalog(language: String, expected: String) throws {
        // Arrange
        var label = try #require(AvatarCatalog.info(for: .penguin)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == expected)
    }

    @Test(arguments: [("de", "Lebkuchenmann"), ("en", "Gingerbread man")])
    func test_label_whenGingerbreadMan_resolvesAvatarNameFromPackageCatalog(language: String, expected: String) throws {
        // Arrange
        var label = try #require(AvatarCatalog.info(for: .gingerbread)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == expected)
    }

    @Test(arguments: [("de", "Einhorn"), ("en", "Unicorn")])
    func test_label_whenUnicorn_resolvesAvatarNameFromPackageCatalog(language: String, expected: String) throws {
        // Arrange
        var label = try #require(AvatarCatalog.info(for: .unicorn)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == expected)
    }

    @Test func test_definition_whenAvatarIsUnknown_returnsNil() {
        // Arrange / Act
        let definition = AvatarCatalog.definition(for: AvatarID(rawValue: "notAnAvatar"))

        // Assert
        #expect(definition == nil)
    }
}

struct SkinTests {
    @Test func test_info_whenStarterAvatar_listsSkinsInPickerOrder() throws {
        // Arrange / Act
        let info = try #require(AvatarCatalog.info(for: .bau))

        // Assert
        #expect(info.skins.map(\.id) == [.sunny, .berry, .ocean, .leaf, .grape, .pebble])
    }

    /// So a child who switches dancer keeps the colour they chose.
    @Test(arguments: [AvatarID.boy, .girl, .dog, .cat, .robot, .dino, .penguin, .gingerbread, .unicorn])
    func test_info_whenNotStarter_offersStarterColoursInPickerOrder(avatar: AvatarID) throws {
        // Arrange
        let starterColours = try #require(AvatarCatalog.info(for: .bau)).skins.map(\.id)

        // Act
        let colours = try #require(AvatarCatalog.info(for: avatar)).skins.map(\.id)

        // Assert
        #expect(colours == starterColours)
    }

    @Test func test_skin_whenSkinIsUnknown_returnsDefaultSkin() {
        // Arrange
        let bau = AvatarDefinition.bau

        // Act
        let skin = bau.skin(SkinID(rawValue: "plaid"))

        // Assert
        #expect(skin == bau.defaultSkin)
    }

    @Test(arguments: AvatarCatalog.definitions.map(\.id))
    func test_skins_whenShippedAvatar_haveUniqueIDs(avatar: AvatarID) throws {
        // Arrange
        let skins = try #require(AvatarCatalog.definition(for: avatar)).skins.map(\.id)

        // Act
        let unique = Set(skins)

        // Assert
        #expect(unique.count == skins.count)
    }

    @Test(arguments: AvatarDefinition.bau.skins.map(\.id), ["de", "en"])
    func test_label_whenSharedSkin_isTranslated(skin: SkinID, language: String) throws {
        // Arrange
        var label = AvatarDefinition.bau.skin(skin).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text != label.key)
    }

    @Test func test_label_whenGermanGrey_resolvesSkinNameFromPackageCatalog() {
        // Arrange
        var label = AvatarDefinition.bau.skin(.pebble).label
        label.locale = Locale(identifier: "de")

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == "Grau")
    }

    @Test func test_label_whenEnglish_resolvesSkinNameFromPackageCatalog() throws {
        // Arrange
        var label = try #require(AvatarCatalog.info(for: .bau)?.skins.first).label
        label.locale = Locale(identifier: "en")

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == "Yellow")
    }
}
