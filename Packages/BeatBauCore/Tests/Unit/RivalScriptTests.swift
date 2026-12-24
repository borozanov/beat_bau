import AvatarKit
import Foundation
import Testing
import WorldKit
@testable import BeatBauCore

struct RivalScriptTests {
    private static let copy = BattleRound.copy([.stomp, .clap])

    private static func script(
        victoryDance: [MoveID] = [.roar],
        rounds: [BattleRound] = [copy]
    ) -> RivalScript {
        RivalScript(rival: .dino, avatar: .dino, reward: .dino, victoryDance: victoryDance, rounds: rounds)
    }

    /// Every round a child dances with a world's champion, stone by stone: its stops, then the finale.
    private static func rounds(in world: WorldScript) -> [BattleRound] {
        world.stops.map(\.round) + world.champion.rounds
    }

    // MARK: - Where the battle takes place (F22)

    @Test func test_dino_battlesInTheJungle() {
        // Arrange / Act
        let world = RivalScript.dino.world

        // Assert
        #expect(world == .jungle)
    }

    @Test func test_world_whenScriptNamesNone_isTheStudio() {
        // Arrange / Act
        let world = Self.script().world

        // Assert
        #expect(world == .studio)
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
        let data = Data("\"yeti\"".utf8)

        // Act
        let rival = try JSONDecoder().decode(RivalID.self, from: data)

        // Assert
        #expect(rival.rawValue == "yeti")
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
        let rounds = Self.rounds(in: .jungle)

        // Assert
        let counts = rounds.map { PhraseLayout.countTotal(of: PhraseLayout.placements(of: $0.phrase, catalog: .standard)) }
        #expect(rounds.map(\.kind) == expected && counts == [4, 8, 6])
    }

    @Test func test_dino_phrases_holdJumpAndSpinAsLongCards() {
        // Arrange: jump and spin are long (F20); fewer cards in the finale (owner, 2026-12-15), which
        // opens with two short ones for the intro (I-045).
        let expected: [[MoveID]] = [
            [.stomp, .clap, .stomp, .clap],
            [.stomp, .clap, .stomp, .clap, .jump, .spin],
            [.clap, .stomp, .jump, .spin],
        ]

        // Act
        let phrases = Self.rounds(in: .jungle).map(\.phrase)

        // Assert
        #expect(phrases == expected)
    }

    @Test func test_dino_rounds_useCoreMovesOnly() {
        // Arrange: every dancer's tray has the core moves, so any child can answer.
        let moves = Self.rounds(in: .jungle).flatMap(\.phrase)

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
        let round = Self.rounds(in: .jungle)[0]

        // Act
        let shown = round.phrase.count * round.timesShown

        // Assert
        #expect(shown == Routine.slotCount)
    }

    // MARK: - The penguin (F21)

    @Test func test_penguin_whenValidated_passes() throws {
        // Act / Assert
        try RivalScript.penguin.validate()
    }

    @Test func test_penguin_whenWon_givesThePenguinInIce() {
        // Arrange / Act
        let script = RivalScript.penguin

        // Assert
        #expect(script.avatar == .penguin && script.reward == .penguin && script.world == .ice)
    }

    /// The berry hat and scarf stand out against the ice; the penguin must have that colour.
    @Test func test_penguin_whenBattling_wearsAColourThePenguinHas() throws {
        // Arrange
        let skins = try #require(AvatarCatalog.info(for: .penguin)).skins.map(\.id)

        // Act
        let skin = RivalScript.penguin.wornSkin

        // Assert
        #expect(skin == .berry && skins.contains(skin))
    }

    @Test func test_penguin_rounds_areCopyFourGrooveEightCopySix() {
        // Arrange (docs/worlds_plan.md §4: Ice's phrases are 4–6 counts, Groove passes with 5 of 8)
        let expected: [BattleRound.Kind] = [.copy, .groove(passHits: 5), .copy]

        // Act
        let rounds = Self.rounds(in: .ice)

        // Assert
        let counts = rounds.map { PhraseLayout.countTotal(of: PhraseLayout.placements(of: $0.phrase, catalog: .standard)) }
        #expect(rounds.map(\.kind) == expected && counts == [4, 8, 6])
    }

    /// Ice is slow: every round has a long card (F20).
    @Test func test_penguin_everyRound_hasALongCard() {
        // Arrange
        let rounds = Self.rounds(in: .ice)

        // Act
        let withLongCards = rounds.filter { round in
            round.phrase.contains { MoveCatalog.standard.card(for: $0).length == .two }
        }

        // Assert
        #expect(withLongCards.count == rounds.count)
    }

    @Test func test_penguin_rounds_useCoreMovesOnly() {
        // Arrange
        let moves = Self.rounds(in: .ice).flatMap(\.phrase)

        // Act
        let specials = moves.filter { MoveCatalog.standard.info($0)?.isCore != true }

        // Assert
        #expect(specials.isEmpty)
    }

    @Test func test_penguin_victoryDance_isTheWaddle() {
        // Act
        let moves = Set(RivalScript.penguin.victoryDance)

        // Assert
        #expect(moves == [.waddle])
    }

    // MARK: - The gingerbread man (F25)

    @Test func test_gingerbread_whenValidated_passes() throws {
        // Act / Assert
        try RivalScript.gingerbread.validate()
    }

    @Test func test_gingerbread_whenWon_givesTheGingerbreadManInCandy() {
        // Arrange / Act
        let script = RivalScript.gingerbread

        // Assert
        #expect(script.avatar == .gingerbread && script.reward == .gingerbread && script.world == .candy)
    }

    /// The blue bow tie stands out against the biscuit and the pink hills; he must have that colour.
    @Test func test_gingerbread_whenBattling_wearsAColourHeHas() throws {
        // Arrange
        let skins = try #require(AvatarCatalog.info(for: .gingerbread)).skins.map(\.id)

        // Act
        let skin = RivalScript.gingerbread.wornSkin

        // Assert
        #expect(skin == .ocean && skins.contains(skin))
    }

    @Test func test_gingerbread_rounds_areCopyFourGrooveEightCopySix() {
        // Arrange (docs/worlds_plan.md §4: Candy's phrases are 4–6 counts, Groove passes with 6 of 8)
        let expected: [BattleRound.Kind] = [.copy, .groove(passHits: 6), .copy]

        // Act
        let rounds = Self.rounds(in: .candy)

        // Assert
        let counts = rounds.map { PhraseLayout.countTotal(of: PhraseLayout.placements(of: $0.phrase, catalog: .standard)) }
        #expect(rounds.map(\.kind) == expected && counts == [4, 8, 6])
    }

    /// He is the one who hops: every round has a jump, the core move his Cookie Hop stands in for.
    @Test func test_gingerbread_everyRound_hasAJump() {
        // Arrange
        let rounds = Self.rounds(in: .candy)

        // Act
        let withAJump = rounds.filter { $0.phrase.contains(.jump) }

        // Assert
        #expect(withAJump.count == rounds.count)
    }

    /// The intro shows the first two cards of the first round, so they are two different moves.
    @Test func test_gingerbread_firstPhrase_opensWithTwoDifferentMoves() {
        // Arrange
        let phrase = Self.rounds(in: .candy)[0].phrase

        // Act
        let opening = Set(phrase.prefix(2))

        // Assert
        #expect(opening.count == 2)
    }

    @Test func test_gingerbread_rounds_useCoreMovesOnly() {
        // Arrange
        let moves = Self.rounds(in: .candy).flatMap(\.phrase)

        // Act
        let specials = moves.filter { MoveCatalog.standard.info($0)?.isCore != true }

        // Assert
        #expect(specials.isEmpty)
    }

    /// The Cookie Hop is a long card, so four of them fill the bar.
    @Test func test_gingerbread_victoryDance_isTheCookieHopOverTheWholeBar() {
        // Arrange
        let dance = RivalScript.gingerbread.victoryDance

        // Act
        let counts = PhraseLayout.countTotal(of: PhraseLayout.placements(of: dance, catalog: .standard))

        // Assert
        #expect(Set(dance) == [.cookieHop] && counts == Routine.slotCount)
    }

    // MARK: - The unicorn (F16)

    @Test func test_unicorn_whenValidated_passes() throws {
        // Act / Assert
        try RivalScript.unicorn.validate()
    }

    @Test func test_unicorn_whenWon_givesTheUnicornInClouds() {
        // Arrange / Act
        let script = RivalScript.unicorn

        // Assert
        #expect(script.avatar == .unicorn && script.reward == .unicorn && script.world == .clouds)
    }

    /// The pink star and hooves stand out against the blue sky and the pale clouds; it must have
    /// that colour.
    @Test func test_unicorn_whenBattling_wearsAColourItHas() throws {
        // Arrange
        let skins = try #require(AvatarCatalog.info(for: .unicorn)).skins.map(\.id)

        // Act
        let skin = RivalScript.unicorn.wornSkin

        // Assert
        #expect(skin == .berry && skins.contains(skin))
    }

    @Test func test_unicorn_rounds_areCopySixGrooveEightCopyEight() {
        // Arrange (docs/worlds_plan.md §4: Clouds' phrases are 6–8 counts, Groove passes with 5 of 8)
        let expected: [BattleRound.Kind] = [.copy, .groove(passHits: 5), .copy]

        // Act
        let rounds = Self.rounds(in: .clouds)

        // Assert
        let counts = rounds.map { PhraseLayout.countTotal(of: PhraseLayout.placements(of: $0.phrase, catalog: .standard)) }
        #expect(rounds.map(\.kind) == expected && counts == [6, 8, 8])
    }

    /// The longest phrases so far are easier to remember: each comes back to the two moves it
    /// opened with, once its first long card is over.
    @Test func test_unicorn_everyRound_comesBackToItsFirstTwoMoves() {
        // Arrange
        let phrases = Self.rounds(in: .clouds).map(\.phrase)

        // Act
        let withRefrain = phrases.filter { Array($0.dropFirst(3).prefix(2)) == Array($0.prefix(2)) }

        // Assert
        #expect(withRefrain.count == phrases.count)
    }

    /// The intro shows the first two cards of the first round, so they are two different moves.
    @Test func test_unicorn_firstPhrase_opensWithTwoDifferentMoves() {
        // Arrange
        let phrase = Self.rounds(in: .clouds)[0].phrase

        // Act
        let opening = Set(phrase.prefix(2))

        // Assert
        #expect(opening.count == 2)
    }

    @Test func test_unicorn_rounds_useCoreMovesOnly() {
        // Arrange
        let moves = Self.rounds(in: .clouds).flatMap(\.phrase)

        // Act
        let specials = moves.filter { MoveCatalog.standard.info($0)?.isCore != true }

        // Assert
        #expect(specials.isEmpty)
    }

    /// The Gallop is a long card, so four of them fill the bar.
    @Test func test_unicorn_victoryDance_isTheGallopOverTheWholeBar() {
        // Arrange
        let dance = RivalScript.unicorn.victoryDance

        // Act
        let counts = PhraseLayout.countTotal(of: PhraseLayout.placements(of: dance, catalog: .standard))

        // Assert
        #expect(Set(dance) == [.gallop] && counts == Routine.slotCount)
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

    @Test func test_validate_whenLongCardStartsOnAnEvenCount_throwsMisaligned() {
        // Arrange: after one stomp a long wave would start on count 2 (F20); the train has no room
        // for it there.
        let script = Self.script(rounds: [Self.copy, .copy([.stomp, .wave])])

        // Act & Assert
        #expect(throws: RivalScriptError.misaligned(round: 1, .wave)) { try script.validate() }
    }

    @Test func test_validate_whenLongCardSitsOnAPair_passes() throws {
        // Arrange: stomp, clap, then a long wave on counts 3–4.
        let script = Self.script(rounds: [Self.copy, .copy([.stomp, .clap, .wave])])

        // Act & Assert
        try script.validate()
    }

    @Test func test_validate_whenLongCardIsMisalignedTheSecondTimeShown_throwsMisaligned() {
        // Arrange: wave and clap take 3 counts, so the second wave would start on count 4.
        let script = Self.script(rounds: [Self.copy, .copy([.wave, .clap], timesShown: 2)])

        // Act & Assert
        #expect(throws: RivalScriptError.misaligned(round: 1, .wave)) { try script.validate() }
    }

    @Test func test_validate_whenLongCardsTakeMoreThanTheBar_throwsPhraseLength() {
        // Arrange: five long waves are ten counts, though only five cards.
        let script = Self.script(rounds: [Self.copy, .copy(Array(repeating: .wave, count: 5))])

        // Act & Assert
        #expect(throws: RivalScriptError.phraseLength(round: 1)) { try script.validate() }
    }

    @Test func test_validate_whenFirstPhraseOpensWithALongCard_throwsIntroNeedsShortMoves() {
        // Arrange: the intro shows the first two cards going on the train one per count.
        let script = Self.script(rounds: [.copy([.wave, .stomp, .clap])])

        // Act & Assert
        #expect(throws: RivalScriptError.introNeedsShortMoves) { try script.validate() }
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
