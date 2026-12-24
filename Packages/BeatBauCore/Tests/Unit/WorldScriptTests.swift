import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// A world as data (F21): its stops, their battles and the rules a world must keep.
struct WorldScriptTests {
    private static let stop = WorldStop(id: .copy, round: .copy([.stomp, .clap]))

    @Test func test_jungle_isValid() throws {
        // Act / Assert
        try WorldScript.jungle.validate()
    }

    @Test func test_jungle_isRexsWorld() {
        // Arrange / Act
        let jungle = WorldScript.jungle

        // Assert
        #expect(jungle.world == .jungle && jungle.champion == .dino)
    }

    @Test func test_ice_isValid() throws {
        // Act / Assert
        try WorldScript.ice.validate()
    }

    @Test func test_ice_isThePenguinsWorld() {
        // Arrange / Act
        let ice = WorldScript.ice

        // Assert
        #expect(ice.world == .ice && ice.champion == .penguin)
    }

    @Test func test_ice_stops_areCopyThenGroove() {
        // Arrange / Act
        let stops = WorldScript.ice.stops

        // Assert
        #expect(stops.map(\.id) == [.copy, .groove])
    }

    @Test func test_candy_isValid() throws {
        // Act / Assert
        try WorldScript.candy.validate()
    }

    @Test func test_candy_isTheGingerbreadMansWorld() {
        // Arrange / Act
        let candy = WorldScript.candy

        // Assert
        #expect(candy.world == .candy && candy.champion == .gingerbread)
    }

    @Test func test_candy_stops_areCopyThenGroove() {
        // Arrange / Act
        let stops = WorldScript.candy.stops

        // Assert
        #expect(stops.map(\.id) == [.copy, .groove])
    }

    @Test func test_clouds_isValid() throws {
        // Act / Assert
        try WorldScript.clouds.validate()
    }

    @Test func test_clouds_isTheUnicornsWorld() {
        // Arrange / Act
        let clouds = WorldScript.clouds

        // Assert
        #expect(clouds.world == .clouds && clouds.champion == .unicorn)
    }

    @Test func test_clouds_stops_areCopyThenGroove() {
        // Arrange / Act
        let stops = WorldScript.clouds.stops

        // Assert
        #expect(stops.map(\.id) == [.copy, .groove])
    }

    /// The Show (F24) stands beside the path: the finale doesn't wait for it.
    @Test func test_steps_jungle_areCopyThenGrooveThenTheFinale() {
        // Arrange / Act
        let steps = WorldScript.jungle.steps

        // Assert
        #expect(steps == [.stop(.copy), .stop(.groove), .finale])
    }

    @Test func test_battleForAStop_isOneRoundWithTheChampion() throws {
        // Arrange
        let jungle = WorldScript.jungle

        // Act
        let battle = try #require(jungle.battle(for: .stop(.copy)))

        // Assert
        #expect(battle.script.rounds == [jungle.stops[0].round] && battle.script.avatar == .dino)
    }

    @Test func test_battleForAStop_isForThatStopInTheWorld() throws {
        // Arrange
        let jungle = WorldScript.jungle

        // Act
        let battle = try #require(jungle.battle(for: .stop(.groove)))

        // Assert
        #expect(battle.goal == .stop(.groove) && battle.script.world == .jungle)
    }

    @Test func test_battleForAStop_neverHasTheChampionsOwnMove() throws {
        // Arrange
        let jungle = WorldScript.jungle

        // Act
        let battle = try #require(jungle.battle(for: .stop(.copy)))

        // Assert
        #expect(!battle.script.victoryDance.contains(.roar) && battle.script.victoryDance == WorldScript.stopVictoryDance)
    }

    @Test func test_battleForTheFinale_isTheChampionsBattle() throws {
        // Arrange
        let jungle = WorldScript.jungle

        // Act
        let battle = try #require(jungle.battle(for: .finale))

        // Assert
        #expect(battle == WorldBattle(script: .dino, goal: .champion))
    }

    /// The path is a plain 1-2-3 (I-045): the finale is one new round, so it never looks as if the
    /// quest started over.
    @Test(arguments: WorldPath.alpha.worlds)
    func test_battleForTheFinale_inEveryWorld_isOneRoundNoStopHad(world: WorldScript) throws {
        // Arrange
        let danced = world.stops.map(\.round.phrase)

        // Act
        let battle = try #require(world.battle(for: .finale))

        // Assert
        #expect(battle.script.rounds.count == 1 && battle.script.rounds.allSatisfy { !danced.contains($0.phrase) })
    }

    /// The first battle of a launch shows the intro, and after a relaunch that can be the finale: its
    /// first two cards go on the train there, so they are two different moves.
    @Test(arguments: WorldPath.alpha.worlds)
    func test_battleForTheFinale_inEveryWorld_opensWithTwoDifferentMoves(world: WorldScript) throws {
        // Arrange
        let battle = try #require(world.battle(for: .finale))

        // Act
        let opening = try Battle(script: battle.script).introMoves

        // Assert
        #expect(Set(opening).count == 2)
    }

    @Test func test_battleForAStop_thatTheWorldLacks_isNil() {
        // Arrange / Act
        let battle = WorldScript.jungle.battle(for: .stop(StopID(rawValue: "fixIt")))

        // Assert
        #expect(battle == nil)
    }

    // MARK: - The Show (F24)

    @Test func test_jungle_show_offersTheMovesOfRexsPhrases() throws {
        // Arrange / Act
        let show = try #require(WorldScript.jungle.show)

        // Assert
        #expect(show.moves == [.stomp, .clap, .jump, .spin])
    }

    @Test func test_ice_show_leansOnTheLongCards() throws {
        // Arrange / Act
        let show = try #require(WorldScript.ice.show)

        // Assert
        #expect(show.moves == [.sway, .clap, .wave, .shake, .spin])
    }

    /// The gingerbread man hops, so the jump comes first.
    @Test func test_candy_show_startsWithTheJump() throws {
        // Arrange / Act
        let show = try #require(WorldScript.candy.show)

        // Assert
        #expect(show.moves == [.jump, .clap, .stomp, .spin, .shake])
    }

    @Test func test_clouds_show_offersTheMovesOfTheUnicornsPhrases() throws {
        // Arrange
        let clouds = WorldScript.clouds
        let danced = Set((clouds.stops.map(\.round) + clouds.champion.rounds).flatMap(\.phrase))

        // Act
        let show = try #require(WorldScript.clouds.show)

        // Assert
        #expect(Set(show.moves) == danced)
    }

    @Test func test_validate_aShowWithoutMoves_throws() {
        // Arrange
        let world = WorldScript(world: .jungle, champion: .dino, stops: [Self.stop], show: WorldShow(moves: []))

        // Act / Assert
        #expect(throws: WorldScriptError.showWithoutMoves) { try world.validate() }
    }

    @Test func test_validate_aShowWithAMoveTwice_throws() {
        // Arrange
        let world = WorldScript(world: .jungle, champion: .dino, stops: [Self.stop], show: WorldShow(moves: [.clap, .stomp, .clap]))

        // Act / Assert
        #expect(throws: WorldScriptError.showMoveTwice(.clap)) { try world.validate() }
    }

    /// The champion's own move stays the finale's prize: it is never on the Show's tray.
    @Test func test_validate_aShowWithTheChampionsOwnMove_throws() {
        // Arrange
        let world = WorldScript(world: .jungle, champion: .dino, stops: [Self.stop], show: WorldShow(moves: [.stomp, .roar]))

        // Act / Assert
        #expect(throws: WorldScriptError.showNotCoreMove(.roar)) { try world.validate() }
    }

    @Test func test_validate_aShowWithAMoveThisVersionDoesntKnow_throws() {
        // Arrange
        let unknown = MoveID(rawValue: "moonwalk")
        let world = WorldScript(world: .jungle, champion: .dino, stops: [Self.stop], show: WorldShow(moves: [unknown]))

        // Act / Assert
        #expect(throws: WorldScriptError.showNotCoreMove(unknown)) { try world.validate() }
    }

    @Test func test_validate_withoutStops_throws() {
        // Arrange
        let world = WorldScript(world: .jungle, champion: .dino, stops: [])

        // Act / Assert
        #expect(throws: WorldScriptError.noStops) { try world.validate() }
    }

    @Test func test_validate_aStopTwice_throws() {
        // Arrange
        let world = WorldScript(world: .jungle, champion: .dino, stops: [Self.stop, Self.stop])

        // Act / Assert
        #expect(throws: WorldScriptError.stopTwice(.copy)) { try world.validate() }
    }

    /// A finale that repeats a stop looks like a reset (I-045), however often the phrase is shown.
    @Test func test_validate_aFinaleWithAStopsPhrase_throws() {
        // Arrange
        let champion = RivalScript(
            rival: .dino, avatar: .dino, reward: .dino, victoryDance: [.roar],
            rounds: [.copy([.clap, .stomp]), .copy([.stomp, .clap], timesShown: 2)], world: .jungle
        )
        let world = WorldScript(world: .jungle, champion: champion, stops: [Self.stop])

        // Act / Assert
        #expect(throws: WorldScriptError.finaleRepeatsStop(.copy)) { try world.validate() }
    }

    @Test func test_validate_aChampionFromAnotherWorld_throws() {
        // Arrange: Rex battles in the jungle, not in the studio.
        let world = WorldScript(world: .studio, champion: .dino, stops: [Self.stop])

        // Act / Assert
        #expect(throws: WorldScriptError.championElsewhere) { try world.validate() }
    }
}
