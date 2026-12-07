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

    @Test func test_definition_whenAvatarIsUnknown_returnsNil() {
        // Arrange / Act
        let definition = AvatarCatalog.definition(for: AvatarID(rawValue: "unicorn"))

        // Assert
        #expect(definition == nil)
    }
}
