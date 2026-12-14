import AvatarKit
import Foundation
import Testing
@testable import BeatBauCore

struct RivalScriptTests {
    private static let copy = BattleRound.copy([.stomp, .clap])

    private static func script(
        victoryDance: [MoveID] = [.roar],
        rounds: [BattleRound] = [copy]
    ) -> RivalScript {
        RivalScript(rival: .dino, avatar: .dino, reward: .dino, victoryDance: victoryDance, rounds: rounds)
    }

    // MARK: - The rival's ID

    @Test func test_rivalID_whenEncoded_isPlainString() throws {
        // Act
        let data = try JSONEncoder().encode(RivalID.dino)

        // Assert
        #expect(String(decoding: data, as: UTF8.self) == "\"dino\"")
    }

    @Test func test_rivalID_whenUnknownValueIsDecoded_keepsIt() throws {
        // Arrange: a rival from a newer app version.
        let data = Data("\"penguin\"".utf8)

        // Act
        let rival = try JSONDecoder().decode(RivalID.self, from: data)

        // Assert
        #expect(rival.rawValue == "penguin")
    }

    // MARK: - The dino

    @Test func test_dino_whenValidated_passes() throws {
        // Act & Assert
        try RivalScript.dino.validate()
    }

    @Test func test_dino_whenWon_givesTheDino() {
        // Act
        let reward = RivalScript.dino.reward

        // Assert
        #expect(reward == .dino)
    }

    @Test func test_dino_whenBattling_dancesAsTheDino() {
        // Act
        let avatar = RivalScript.dino.avatar

        // Assert
        #expect(avatar == .dino)
    }

    @Test func test_dino_whenBattling_wearsGreen() {
        // Act
        let skin = RivalScript.dino.skin

        // Assert
        #expect(skin == .leaf)
    }

    @Test func test_wornSkin_whenScriptNamesNone_isTheAvatarsDefault() throws {
        // Arrange
        let script = Self.script()
        let defaultSkin = try #require(AvatarCatalog.info(for: .dino)).defaultSkin

        // Act
        let skin = script.wornSkin

        // Assert
        #expect(skin == defaultSkin)
    }

    @Test func test_dino_rounds_areCopyFourGrooveEightCopySix() {
        // Arrange (docs/quest_plan.md §3.4)
        let expected: [BattleRound.Kind] = [.copy, .groove(passHits: 5), .copy]

        // Act
        let rounds = RivalScript.dino.rounds

        // Assert
        #expect(rounds.map(\.kind) == expected && rounds.map(\.phrase.count) == [4, 8, 6])
    }

    @Test func test_dino_rounds_useCoreMovesOnly() {
        // Arrange: every dancer's tray has the core moves, so any child can answer.
        let moves = RivalScript.dino.rounds.flatMap(\.phrase)

        // Act
        let specials = moves.filter { MoveCatalog.standard.info($0)?.isCore != true }

        // Assert
        #expect(specials.isEmpty)
    }

    @Test func test_dino_victoryDance_isTheRoar() {
        // Act
        let moves = Set(RivalScript.dino.victoryDance)

        // Assert
        #expect(moves == [.roar])
    }

    @Test func test_dino_firstPhrase_isShownTwice() {
        // Arrange: a 4-count phrase twice fills the bar, so nobody stands still.
        let round = RivalScript.dino.rounds[0]

        // Act
        let shown = round.phrase.count * round.timesShown

        // Assert
        #expect(shown == Routine.slotCount)
    }

    // MARK: - Validation

    @Test func test_validate_whenNoRounds_throws() {
        // Arrange
        let script = Self.script(rounds: [])

        // Act & Assert
        #expect(throws: RivalScriptError.noRounds) { try script.validate() }
    }

    @Test(arguments: [0, Routine.slotCount + 1])
    func test_validate_whenVictoryDanceDoesNotFitTheBar_throws(length: Int) {
        // Arrange
        let script = Self.script(victoryDance: Array(repeating: .roar, count: length))

        // Act & Assert
        #expect(throws: RivalScriptError.victoryDanceLength) { try script.validate() }
    }

    @Test func test_validate_whenPhraseIsEmpty_throws() {
        // Arrange
        let script = Self.script(rounds: [Self.copy, .copy([])])

        // Act & Assert
        #expect(throws: RivalScriptError.phraseLength(round: 1)) { try script.validate() }
    }

    @Test func test_validate_whenPhraseIsLongerThanTheBar_throws() {
        // Arrange
        let phrase = Array(repeating: MoveID.clap, count: Routine.slotCount + 1)
        let script = Self.script(rounds: [.copy(phrase)])

        // Act & Assert
        #expect(throws: RivalScriptError.phraseLength(round: 0)) { try script.validate() }
    }

    @Test func test_validate_whenPhraseShownTwiceOverflowsTheBar_throws() {
        // Arrange: 5 counts twice is 10, more than one bar.
        let phrase: [MoveID] = [.stomp, .clap, .stomp, .clap, .jump]
        let script = Self.script(rounds: [.copy(phrase, timesShown: 2)])

        // Act & Assert
        #expect(throws: RivalScriptError.phraseLength(round: 0)) { try script.validate() }
    }

    @Test func test_validate_whenFourCountPhraseIsShownTwice_passes() throws {
        // Arrange: a 4-count phrase danced twice fills the bar.
        let script = Self.script(rounds: [.copy([.stomp, .clap, .stomp, .clap], timesShown: 2)])

        // Act & Assert
        try script.validate()
    }

    @Test func test_validate_whenCopyPhraseHasSpecialMove_throws() {
        // Arrange: only the dino's tray has the roar card.
        let script = Self.script(rounds: [.copy([.stomp, .roar])])

        // Act & Assert
        #expect(throws: RivalScriptError.notCoreMove(round: 0, .roar)) { try script.validate() }
    }

    @Test func test_validate_whenPhraseHasLongMove_throwsLongMove() {
        // Arrange: a phrase is danced count by count, so a long wave can't be in it yet (F20).
        let script = Self.script(rounds: [.copy([.stomp, .wave])])

        // Act & Assert
        #expect(throws: RivalScriptError.longMove(round: 0, .wave)) { try script.validate() }
    }

    @Test func test_validate_whenRex_passes() throws {
        // Arrange / Act / Assert
        try RivalScript.dino.validate()
    }

    @Test(arguments: [0, BeatClock.countsPerBar + 1])
    func test_validate_whenGroovePassIsOutOfReach_throws(passHits: Int) {
        // Arrange
        let phrase = Array(repeating: MoveID.clap, count: Routine.slotCount)
        let script = Self.script(rounds: [.groove(phrase, passHits: passHits)])

        // Act & Assert
        #expect(throws: RivalScriptError.passHits(round: 0)) { try script.validate() }
    }
}
