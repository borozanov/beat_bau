import Foundation
import SwiftUI
import Testing
@testable import AvatarKit

struct MoveCatalogTests {
    private static let dino = AvatarID(rawValue: "dino")
    private static let roar = MoveID(rawValue: "dinoRoar")

    private static func move(_ id: MoveID, owner: AvatarID? = nil, fallback: MoveID? = nil) -> MoveInfo {
        MoveInfo(id: id, emoji: "x", label: "x", tint: .gray, owner: owner, fallback: fallback)
    }

    // MARK: - Standard catalog

    @Test func test_issues_whenStandardCatalog_returnsNone() {
        // Arrange
        let catalog = MoveCatalog.standard

        // Act
        let issues = catalog.issues()

        // Assert
        #expect(issues.isEmpty)
    }

    @Test func test_label_whenEnglish_resolvesFromPackageCatalog() throws {
        // Arrange
        var label = try #require(MoveCatalog.standard.info(.clap)).label
        label.locale = Locale(identifier: "en")

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == "Clap")
    }

    // MARK: - Lookup

    @Test func test_info_whenMoveIsUnknown_returnsNil() {
        // Arrange
        let catalog = MoveCatalog.standard

        // Act
        let info = catalog.info(MoveID(rawValue: "moonwalk"))

        // Assert
        #expect(info == nil)
    }

    @Test func test_card_whenMoveIsUnknown_returnsPlaceholderForThatID() {
        // Arrange
        let unknown = MoveID(rawValue: "moonwalk")

        // Act
        let card = MoveCatalog.standard.card(for: unknown)

        // Assert
        #expect(card == MoveCatalog.placeholder(for: unknown))
    }

    // MARK: - Tray

    @Test func test_trayMoves_whenDancerOwnsSpecialMove_includesIt() {
        // Arrange
        let catalog = MoveCatalog(moves: [Self.move(.clap), Self.move(Self.roar, owner: Self.dino, fallback: .clap)])

        // Act
        let tray = catalog.trayMoves(for: Self.dino)

        // Assert
        #expect(tray.map(\.id) == [.clap, Self.roar])
    }

    @Test func test_trayMoves_whenSpecialMoveBelongsToOtherAvatar_excludesIt() {
        // Arrange
        let catalog = MoveCatalog(moves: [Self.move(.clap), Self.move(Self.roar, owner: Self.dino, fallback: .clap)])

        // Act
        let tray = catalog.trayMoves(for: .bau)

        // Assert
        #expect(tray.map(\.id) == [.clap])
    }

    // MARK: - Consistency rules

    @Test func test_issues_whenSpecialMoveHasNoFallback_reportsMissingFallback() {
        // Arrange
        let catalog = MoveCatalog(moves: [Self.move(.clap), Self.move(Self.roar, owner: Self.dino)])

        // Act
        let issues = catalog.issues()

        // Assert
        #expect(issues == [.missingFallback(Self.roar)])
    }

    @Test func test_issues_whenFallbackIsAnotherSpecialMove_reportsFallbackIsNotCore() {
        // Arrange
        let stomp = MoveID(rawValue: "dinoStomp")
        let catalog = MoveCatalog(moves: [
            Self.move(.clap),
            Self.move(stomp, owner: Self.dino, fallback: .clap),
            Self.move(Self.roar, owner: Self.dino, fallback: stomp),
        ])

        // Act
        let issues = catalog.issues()

        // Assert
        #expect(issues == [.fallbackIsNotCore(Self.roar)])
    }

    @Test func test_issues_whenFallbackIsUnknown_reportsFallbackIsNotCore() {
        // Arrange
        let catalog = MoveCatalog(moves: [Self.move(Self.roar, owner: Self.dino, fallback: .clap)])

        // Act
        let issues = catalog.issues()

        // Assert
        #expect(issues == [.fallbackIsNotCore(Self.roar)])
    }

    @Test func test_issues_whenCoreMoveHasFallback_reportsIt() {
        // Arrange
        let catalog = MoveCatalog(moves: [Self.move(.clap), Self.move(.jump, fallback: .clap)])

        // Act
        let issues = catalog.issues()

        // Assert
        #expect(issues == [.coreMoveHasFallback(.jump)])
    }

    @Test func test_issues_whenIDAppearsTwice_reportsDuplicate() {
        // Arrange
        let catalog = MoveCatalog(moves: [Self.move(.clap), Self.move(.clap)])

        // Act
        let issues = catalog.issues()

        // Assert
        #expect(issues == [.duplicateID(.clap)])
    }
}

struct MoveIDTests {
    @Test func test_decode_whenMoveIsUnknown_keepsRawValue() throws {
        // Arrange
        let json = Data("\"moonwalk\"".utf8)

        // Act
        let id = try JSONDecoder().decode(MoveID.self, from: json)

        // Assert
        #expect(id.rawValue == "moonwalk")
    }

    @Test func test_encode_whenCoreMove_writesSameStringAsBefore() throws {
        // Arrange
        let id = MoveID.stepTouch

        // Act
        let json = String(decoding: try JSONEncoder().encode(id), as: UTF8.self)

        // Assert
        #expect(json == "\"stepTouch\"")
    }
}
