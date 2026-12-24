import Foundation
import SwiftUI
import Testing
@testable import AvatarKit

struct MoveCatalogTests {
    private static let dino = AvatarID(rawValue: "dino")
    private static let roar = MoveID(rawValue: "dinoRoar")

    private static func move(
        _ id: MoveID,
        owner: AvatarID? = nil,
        fallback: MoveID? = nil,
        length: MoveLength = .one
    ) -> MoveInfo {
        MoveInfo(id: id, emoji: "x", label: "x", tint: .gray, owner: owner, fallback: fallback, length: length)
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

    @Test(arguments: MoveCatalog.standard.moves.map(\.id), ["de", "en"])
    func test_label_whenStandardMove_isTranslated(move: MoveID, language: String) throws {
        // Arrange
        var label = try #require(MoveCatalog.standard.info(move)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text != label.key)
    }

    // MARK: - The robot dance, the first special move

    @Test func test_info_whenRobotDance_belongsToRobotWithShakeAsFallback() throws {
        // Arrange / Act
        let info = try #require(MoveCatalog.standard.info(.robotDance))

        // Assert
        #expect(info.owner == AvatarID.robot && info.fallback == MoveID.shake)
    }

    @Test func test_trayMoves_whenRobotDances_addsRobotDanceAfterCoreMoves() {
        // Arrange
        let coreMoves = MoveCatalog.standard.moves.filter(\.isCore).map(\.id)

        // Act
        let tray = MoveCatalog.standard.trayMoves(for: .robot)

        // Assert
        #expect(tray.map(\.id) == coreMoves + [.robotDance])
    }

    // MARK: - The roar, the dino's own move (F14)

    @Test func test_info_whenRoar_belongsToDinoWithStompAsFallback() throws {
        // Arrange / Act
        let info = try #require(MoveCatalog.standard.info(.roar))

        // Assert
        #expect(info.owner == AvatarID.dino && info.fallback == MoveID.stomp)
    }

    @Test func test_trayMoves_whenDinoDances_addsRoarAfterCoreMoves() {
        // Arrange
        let coreMoves = MoveCatalog.standard.moves.filter(\.isCore).map(\.id)

        // Act
        let tray = MoveCatalog.standard.trayMoves(for: .dino)

        // Assert
        #expect(tray.map(\.id) == coreMoves + [.roar])
    }

    @Test(arguments: [("de", "Brüllen"), ("en", "Roar")])
    func test_label_whenRoar_resolvesFromPackageCatalog(language: String, expected: String) throws {
        // Arrange
        var label = try #require(MoveCatalog.standard.info(.roar)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == expected)
    }

    // MARK: - The waddle, the penguin's own move (F15)

    @Test func test_info_whenWaddle_belongsToPenguinWithSwayAsFallback() throws {
        // Arrange / Act
        let info = try #require(MoveCatalog.standard.info(.waddle))

        // Assert
        #expect(info.owner == AvatarID.penguin && info.fallback == MoveID.sway)
    }

    @Test func test_trayMoves_whenPenguinDances_addsWaddleAfterCoreMoves() {
        // Arrange
        let coreMoves = MoveCatalog.standard.moves.filter(\.isCore).map(\.id)

        // Act
        let tray = MoveCatalog.standard.trayMoves(for: .penguin)

        // Assert
        #expect(tray.map(\.id) == coreMoves + [.waddle])
    }

    @Test(arguments: [AvatarID.bau, .robot, .dino])
    func test_trayMoves_whenAnotherAvatarDances_leavesWaddleOut(avatar: AvatarID) {
        // Arrange / Act
        let tray = MoveCatalog.standard.trayMoves(for: avatar)

        // Assert
        #expect(!tray.map(\.id).contains(.waddle))
    }

    @Test(arguments: [("de", "Watscheln"), ("en", "Waddle")])
    func test_label_whenWaddle_resolvesFromPackageCatalog(language: String, expected: String) throws {
        // Arrange
        var label = try #require(MoveCatalog.standard.info(.waddle)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == expected)
    }

    /// One count, like the sway every other dancer dances in its place (F20).
    @Test func test_length_whenWaddle_isOneCountLikeItsFallback() throws {
        // Arrange / Act
        let waddle = try #require(MoveCatalog.standard.info(.waddle))

        // Assert
        #expect(waddle.length == .one)
    }

    // MARK: - The Cookie Hop, the gingerbread man's own move (F25)

    @Test func test_info_whenCookieHop_belongsToGingerbreadManWithJumpAsFallback() throws {
        // Arrange / Act
        let info = try #require(MoveCatalog.standard.info(.cookieHop))

        // Assert
        #expect(info.owner == AvatarID.gingerbread && info.fallback == MoveID.jump)
    }

    @Test func test_trayMoves_whenGingerbreadManDances_addsCookieHopAfterCoreMoves() {
        // Arrange
        let coreMoves = MoveCatalog.standard.moves.filter(\.isCore).map(\.id)

        // Act
        let tray = MoveCatalog.standard.trayMoves(for: .gingerbread)

        // Assert
        #expect(tray.map(\.id) == coreMoves + [.cookieHop])
    }

    @Test(arguments: [AvatarID.bau, .robot, .penguin])
    func test_trayMoves_whenAnotherAvatarDances_leavesCookieHopOut(avatar: AvatarID) {
        // Arrange / Act
        let tray = MoveCatalog.standard.trayMoves(for: avatar)

        // Assert
        #expect(!tray.map(\.id).contains(.cookieHop))
    }

    @Test(arguments: [("de", "Kekshopser"), ("en", "Cookie Hop")])
    func test_label_whenCookieHop_resolvesFromPackageCatalog(language: String, expected: String) throws {
        // Arrange
        var label = try #require(MoveCatalog.standard.info(.cookieHop)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == expected)
    }

    /// Two counts, like the jump every other dancer dances in its place (F20).
    @Test func test_length_whenCookieHop_isTwoCountsLikeItsFallback() throws {
        // Arrange / Act
        let cookieHop = try #require(MoveCatalog.standard.info(.cookieHop))

        // Assert
        #expect(cookieHop.length == .two)
    }

    // MARK: - The gallop, the unicorn's own move (F16)

    @Test func test_info_whenGallop_belongsToUnicornWithJumpAsFallback() throws {
        // Arrange / Act
        let info = try #require(MoveCatalog.standard.info(.gallop))

        // Assert
        #expect(info.owner == AvatarID.unicorn && info.fallback == MoveID.jump)
    }

    @Test func test_trayMoves_whenUnicornDances_addsGallopAfterCoreMoves() {
        // Arrange
        let coreMoves = MoveCatalog.standard.moves.filter(\.isCore).map(\.id)

        // Act
        let tray = MoveCatalog.standard.trayMoves(for: .unicorn)

        // Assert
        #expect(tray.map(\.id) == coreMoves + [.gallop])
    }

    @Test(arguments: [AvatarID.bau, .dino, .gingerbread])
    func test_trayMoves_whenAnotherAvatarDances_leavesGallopOut(avatar: AvatarID) {
        // Arrange / Act
        let tray = MoveCatalog.standard.trayMoves(for: avatar)

        // Assert
        #expect(!tray.map(\.id).contains(.gallop))
    }

    @Test(arguments: [("de", "Galopp"), ("en", "Gallop")])
    func test_label_whenGallop_resolvesFromPackageCatalog(language: String, expected: String) throws {
        // Arrange
        var label = try #require(MoveCatalog.standard.info(.gallop)).label
        label.locale = Locale(identifier: language)

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == expected)
    }

    /// Two counts, like the jump every other dancer dances in its place (F20).
    @Test func test_length_whenGallop_isTwoCountsLikeItsFallback() throws {
        // Arrange / Act
        let gallop = try #require(MoveCatalog.standard.info(.gallop))

        // Assert
        #expect(gallop.length == .two)
    }

    @Test func test_trayMoves_whenOtherAvatarDances_leavesRobotDanceOut() {
        // Arrange / Act
        let tray = MoveCatalog.standard.trayMoves(for: .cat)

        // Assert
        #expect(!tray.map(\.id).contains(.robotDance))
    }

    @Test func test_label_whenGermanRobotDance_resolvesFromPackageCatalog() throws {
        // Arrange
        var label = try #require(MoveCatalog.standard.info(.robotDance)).label
        label.locale = Locale(identifier: "de")

        // Act
        let text = String(localized: label)

        // Assert
        #expect(text == "Roboter")
    }

    // MARK: - Badge

    @Test func test_badge_whenAnotherAvatarDancesSpecialMove_returnsOwner() {
        // Arrange
        let roar = Self.move(Self.roar, owner: Self.dino, fallback: .clap)

        // Act
        let badge = roar.badge(for: .bau)

        // Assert
        #expect(badge == Self.dino)
    }

    @Test func test_badge_whenOwnerDancesSpecialMove_returnsNil() {
        // Arrange
        let roar = Self.move(Self.roar, owner: Self.dino, fallback: .clap)

        // Act
        let badge = roar.badge(for: Self.dino)

        // Assert
        #expect(badge == nil)
    }

    @Test func test_badge_whenCoreMove_returnsNil() {
        // Arrange
        let clap = Self.move(.clap)

        // Act
        let badge = clap.badge(for: Self.dino)

        // Assert
        #expect(badge == nil)
    }

    @Test func test_badge_whenMoveIsUnknown_returnsNil() {
        // Arrange
        let placeholder = MoveCatalog.standard.card(for: MoveID(rawValue: "moonwalk"))

        // Act
        let badge = placeholder.badge(for: .bau)

        // Assert
        #expect(badge == nil)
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

    // MARK: - Length (F20)

    /// The long moves (F20): the jump, the spin, the wave, the shake, and the special moves they
    /// stand in for: the robot dance (the shake), the Cookie Hop and the gallop (the jump, F25 and F16).
    private static let longMoves: [MoveID] = [.jump, .spin, .wave, .shake, .robotDance, .cookieHop, .gallop]

    @Test(arguments: longMoves)
    func test_length_whenLongMove_isTwoCounts(id: MoveID) throws {
        // Arrange / Act
        let move = try #require(MoveCatalog.standard.info(id))

        // Assert
        #expect(move.length == .two)
    }

    @Test func test_length_whenStandardMoveIsNotLong_isOneCount() {
        // Arrange
        let others = MoveCatalog.standard.moves.filter { !Self.longMoves.contains($0.id) }

        // Act
        let longOnes = others.filter { $0.length != .one }

        // Assert
        #expect(longOnes.isEmpty)
    }

    @Test func test_length_whenMoveIsUnknown_isOneCount() {
        // Arrange / Act
        let card = MoveCatalog.standard.card(for: MoveID(rawValue: "moonwalk"))

        // Assert
        #expect(card.length == .one)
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

    @Test func test_issues_whenSpecialMoveLastsLongerThanItsFallback_reportsFallbackLengthDiffers() {
        // Arrange
        let catalog = MoveCatalog(moves: [
            Self.move(.clap),
            Self.move(Self.roar, owner: Self.dino, fallback: .clap, length: .two),
        ])

        // Act
        let issues = catalog.issues()

        // Assert
        #expect(issues == [.fallbackLengthDiffers(Self.roar)])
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

    @Test func test_encode_whenRobotDance_writesStableString() throws {
        // Arrange
        let id = MoveID.robotDance

        // Act
        let json = String(decoding: try JSONEncoder().encode(id), as: UTF8.self)

        // Assert
        #expect(json == "\"robotDance\"")
    }

    @Test func test_encode_whenWaddle_writesStableString() throws {
        // Arrange
        let id = MoveID.waddle

        // Act
        let json = String(decoding: try JSONEncoder().encode(id), as: UTF8.self)

        // Assert
        #expect(json == "\"waddle\"")
    }

    @Test func test_encode_whenCookieHop_writesStableString() throws {
        // Arrange
        let id = MoveID.cookieHop

        // Act
        let json = String(decoding: try JSONEncoder().encode(id), as: UTF8.self)

        // Assert
        #expect(json == "\"cookieHop\"")
    }

    @Test func test_encode_whenGallop_writesStableString() throws {
        // Arrange
        let id = MoveID.gallop

        // Act
        let json = String(decoding: try JSONEncoder().encode(id), as: UTF8.self)

        // Assert
        #expect(json == "\"gallop\"")
    }
}
