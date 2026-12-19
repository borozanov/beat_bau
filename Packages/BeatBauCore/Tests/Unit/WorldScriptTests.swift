import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// A world as data (F21): its stops, their battles and the rules a world must keep.
struct WorldScriptTests {
    private static let stop = WorldStop(id: .copy, round: .copy([.stomp, .clap]), wakes: .bass)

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

    /// Copy brings back the ice, Groove the northern lights (the drums).
    @Test func test_ice_stops_wakeTheBassThenTheDrums() {
        // Arrange / Act
        let stops = WorldScript.ice.stops

        // Assert
        #expect(stops.map(\.id) == [.copy, .groove] && stops.map(\.wakes) == [.bass, .drums])
    }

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
        let battle = try #require(jungle.battle(for: .stop(.copy), layers: .asleep))

        // Assert
        #expect(battle.script.rounds == [RivalScript.dino.rounds[0]] && battle.script.avatar == .dino)
    }

    @Test func test_battleForAStop_wakesItsLayerAndPlaysInTheWorld() throws {
        // Arrange
        let jungle = WorldScript.jungle

        // Act
        let battle = try #require(jungle.battle(for: .stop(.groove), layers: .bass))

        // Assert
        #expect(battle.goal == .stop(.groove, wakes: .drums) && battle.layers == .bass && battle.script.world == .jungle)
    }

    @Test func test_battleForAStop_endsWithClappingNotTheChampionsOwnMove() throws {
        // Arrange
        let jungle = WorldScript.jungle

        // Act
        let battle = try #require(jungle.battle(for: .stop(.copy), layers: .asleep))

        // Assert
        #expect(!battle.script.victoryDance.contains(.roar) && battle.script.victoryDance == WorldScript.stopVictoryDance)
    }

    @Test func test_battleForTheFinale_isTheChampionsBattle() throws {
        // Arrange
        let jungle = WorldScript.jungle

        // Act
        let battle = try #require(jungle.battle(for: .finale, layers: [.bass, .drums]))

        // Assert
        #expect(battle == WorldBattle(script: .dino, goal: .champion, layers: [.bass, .drums]))
    }

    @Test func test_battleForAStop_thatTheWorldLacks_isNil() {
        // Arrange / Act
        let battle = WorldScript.jungle.battle(for: .stop(StopID(rawValue: "fixIt")), layers: .asleep)

        // Assert
        #expect(battle == nil)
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

    @Test func test_validate_aChampionFromAnotherWorld_throws() {
        // Arrange: Rex battles in the jungle, not in the studio.
        let world = WorldScript(world: .studio, champion: .dino, stops: [Self.stop])

        // Act / Assert
        #expect(throws: WorldScriptError.championElsewhere) { try world.validate() }
    }
}
