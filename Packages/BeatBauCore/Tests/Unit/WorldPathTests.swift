import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// The walk through the worlds (F21): which worlds and steps are open, and how awake a world is.
struct WorldPathTests {
    private static let path = WorldPath.alpha
    private static let jungle = WorldScript.jungle

    /// A second world after the jungle, for the rule that worlds open in order.
    private static let cave: WorldScript = {
        let champion = RivalScript(
            rival: RivalID(rawValue: "bat"), avatar: .robot, reward: .robot,
            victoryDance: [.clap], rounds: [.copy([.stomp, .clap])], world: WorldID(rawValue: "cave")
        )
        return WorldScript(
            world: WorldID(rawValue: "cave"), champion: champion,
            stops: [WorldStop(id: .copy, round: .copy([.clap, .stomp]))]
        )
    }()

    /// The cave with a Show of its own, for the rule that a closed world's Show is closed too.
    private static let caveWithShow = WorldScript(
        world: cave.world, champion: cave.champion, stops: cave.stops, show: WorldShow(moves: [.clap, .stomp])
    )

    private func state(_ step: WorldStep, _ progress: QuestProgress) -> StepState {
        Self.path.state(of: step, in: Self.jungle, progress: progress)
    }

    // MARK: - Worlds

    @Test func test_isOpen_theFirstWorld_isAlwaysOpen() {
        // Arrange / Act
        let isOpen = Self.path.isOpen(.jungle, in: QuestProgress())

        // Assert
        #expect(isOpen)
    }

    @Test func test_isOpen_theNextWorld_waitsForThePreviousChampion() {
        // Arrange
        let path = WorldPath(worlds: [Self.jungle, Self.cave])

        // Act
        let before = path.isOpen(Self.cave.world, in: QuestProgress(stops: [.jungle: [.copy: 3, .groove: 3]]))
        let after = path.isOpen(Self.cave.world, in: QuestProgress(beaten: [.dino: 1]))

        // Assert
        #expect(!before && after)
    }

    @Test func test_isOpen_aWorldThePathLacks_isClosed() {
        // Arrange / Act
        let isOpen = Self.path.isOpen(WorldID(rawValue: "cave"), in: QuestProgress(beaten: [.dino: 3]))

        // Assert
        #expect(!isOpen)
    }

    @Test func test_state_inAClosedWorld_closesEveryStep() {
        // Arrange
        let path = WorldPath(worlds: [Self.jungle, Self.cave])

        // Act
        let states = Self.cave.steps.map { path.state(of: $0, in: Self.cave, progress: QuestProgress()) }

        // Assert
        #expect(states.allSatisfy { $0 == .closed })
    }

    // MARK: - Steps

    @Test func test_state_atTheStart_opensOnlyTheFirstStop() {
        // Arrange / Act
        let states = Self.jungle.steps.map { state($0, QuestProgress()) }

        // Assert
        #expect(states == [.open, .closed, .closed])
    }

    @Test func test_state_afterTheFirstStop_opensTheNext() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 2]])

        // Act
        let states = Self.jungle.steps.map { state($0, progress) }

        // Assert
        #expect(states == [.passed(stars: 2), .open, .closed])
    }

    @Test func test_state_afterEveryStop_opensTheFinale() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 3, .groove: 1]])

        // Act
        let finale = state(.finale, progress)

        // Assert
        #expect(finale == .open)
    }

    @Test func test_state_afterRexWasBeatenBeforeWorlds_opensEveryStopAndPassesTheFinale() {
        // Arrange: a child who beat Rex before F21 has no stops recorded.
        let progress = QuestProgress(beaten: [.dino: 3])

        // Act
        let states = Self.jungle.steps.map { state($0, progress) }

        // Assert
        #expect(states == [.open, .open, .passed(stars: 3)])
    }

    @Test func test_nextStep_walksThePathInOrder() {
        // Arrange
        let progresses = [
            QuestProgress(),
            QuestProgress(stops: [.jungle: [.copy: 1]]),
            QuestProgress(stops: [.jungle: [.copy: 1, .groove: 1]]),
        ]

        // Act
        let next = progresses.map { Self.path.nextStep(in: Self.jungle, progress: $0) }

        // Assert
        #expect(next == [.stop(.copy), .stop(.groove), .finale])
    }

    @Test func test_nextStep_whenEveryStepIsPassed_isNil() {
        // Arrange
        let progress = QuestProgress(beaten: [.dino: 2], stops: [.jungle: [.copy: 1, .groove: 1]])

        // Act
        let next = Self.path.nextStep(in: Self.jungle, progress: progress)

        // Assert
        #expect(next == nil)
    }

    // MARK: - Layers (D20: a world is whole from the start)

    @Test func test_layers_atTheStart_areWhole() {
        // Arrange / Act
        let layers = Self.path.layers(of: Self.jungle, progress: QuestProgress())

        // Assert
        #expect(layers == .all)
    }

    /// Passing stops or dancing the Show wakes nothing: the world was whole already.
    @Test func test_layers_afterTheStopsAndTheShow_stayWhole() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 1, .show: 3]])

        // Act
        let layers = Self.path.layers(of: Self.jungle, progress: progress)

        // Assert
        #expect(layers == .all)
    }

    /// A world not open yet is grey and still: its calm lock (D16).
    @Test func test_layers_ofAWorldNotOpenYet_areAsleep() throws {
        // Arrange
        let ice = try #require(Self.path.world(.ice))

        // Act
        let layers = Self.path.layers(of: ice, progress: QuestProgress())

        // Assert
        #expect(layers == .asleep)
    }

    // MARK: - The Show (F24)

    @Test func test_showState_atTheStart_isOpen() {
        // Arrange / Act
        let state = Self.path.showState(in: Self.jungle, progress: QuestProgress())

        // Assert
        #expect(state == .open)
    }

    @Test func test_showState_onceDanced_isPassed() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.show: 3]])

        // Act
        let state = Self.path.showState(in: Self.jungle, progress: progress)

        // Assert
        #expect(state == .passed(stars: 3))
    }

    @Test func test_showState_inAClosedWorld_isClosed() {
        // Arrange
        let path = WorldPath(worlds: [Self.jungle, Self.caveWithShow])

        // Act
        let state = path.showState(in: Self.caveWithShow, progress: QuestProgress())

        // Assert
        #expect(state == .closed)
    }

    @Test func test_showState_aWorldWithoutAShow_isNil() {
        // Arrange
        let path = WorldPath(worlds: [Self.jungle, Self.cave])

        // Act
        let state = path.showState(in: Self.cave, progress: QuestProgress(beaten: [.dino: 1]))

        // Assert
        #expect(state == nil)
    }

    /// The Show stands beside the path: dancing it opens no stop, and the finale doesn't wait for it.
    @Test func test_state_afterOnlyTheShow_keepsTheFirstStopNext() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.show: 3]])

        // Act
        let next = Self.path.nextStep(in: Self.jungle, progress: progress)

        // Assert
        #expect(next == .stop(.copy))
    }

    @Test func test_showVisit_atTheStart_opensTheWorldsShow() throws {
        // Arrange / Act
        let visit = try #require(Self.path.showVisit(in: Self.jungle, progress: QuestProgress()))

        // Assert
        #expect(visit == ShowVisit(world: .jungle, show: try #require(Self.jungle.show)))
    }

    @Test func test_showVisit_inAClosedWorld_isNil() {
        // Arrange
        let path = WorldPath(worlds: [Self.jungle, Self.caveWithShow])

        // Act
        let visit = path.showVisit(in: Self.caveWithShow, progress: QuestProgress())

        // Assert
        #expect(visit == nil)
    }

    // MARK: - Battles

    @Test func test_battle_forAClosedStep_isNil() {
        // Arrange / Act
        let battle = Self.path.battle(for: .finale, in: Self.jungle, progress: QuestProgress())

        // Assert
        #expect(battle == nil)
    }

    @Test func test_battle_forAnOpenStop_opensThatStop() throws {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 3]])

        // Act
        let battle = try #require(Self.path.battle(for: .stop(.groove), in: Self.jungle, progress: progress))

        // Assert
        #expect(battle.goal == .stop(.groove) && battle.script.world == .jungle)
    }

    @Test func test_battle_forAPassedStop_playsAgain() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 1]])

        // Act
        let battle = Self.path.battle(for: .stop(.copy), in: Self.jungle, progress: progress)

        // Assert
        #expect(battle != nil)
    }

    @Test func test_champions_areTheWorldsChampionsInOrder() {
        // Arrange / Act
        let champions = Self.path.champions

        // Assert
        #expect(champions == [.dino, .penguin, .gingerbread, .unicorn])
    }

    // MARK: - Ice, the second world

    @Test func test_isOpen_ice_opensOnceRexIsBeaten() {
        // Arrange
        let allStops = QuestProgress(stops: [.jungle: [.copy: 3, .groove: 3]])
        let rexBeaten = QuestProgress(beaten: [.dino: 1])

        // Act
        let before = Self.path.isOpen(.ice, in: allStops)
        let after = Self.path.isOpen(.ice, in: rexBeaten)

        // Assert
        #expect(!before && after)
    }

    // MARK: - Candy, the third world

    @Test func test_isOpen_candy_opensOnceThePenguinIsBeaten() {
        // Arrange
        let atIcesFinale = QuestProgress(beaten: [.dino: 3], stops: [.ice: [.copy: 3, .groove: 3]])
        let penguinBeaten = QuestProgress(beaten: [.dino: 3, .penguin: 1])

        // Act
        let before = Self.path.isOpen(.candy, in: atIcesFinale)
        let after = Self.path.isOpen(.candy, in: penguinBeaten)

        // Assert
        #expect(!before && after)
    }

    // MARK: - Clouds, the fourth world

    @Test func test_isOpen_clouds_opensOnceTheGingerbreadManIsBeaten() {
        // Arrange
        let atCandysFinale = QuestProgress(beaten: [.dino: 3, .penguin: 3], stops: [.candy: [.copy: 3, .groove: 3]])
        let gingerbreadManBeaten = QuestProgress(beaten: [.dino: 3, .penguin: 3, .gingerbread: 1])

        // Act
        let before = Self.path.isOpen(.clouds, in: atCandysFinale)
        let after = Self.path.isOpen(.clouds, in: gingerbreadManBeaten)

        // Assert
        #expect(!before && after)
    }

    // MARK: - Walking between worlds

    private static let currentWorlds: [(QuestProgress, WorldID)] = [
        (QuestProgress(), .jungle),
        (QuestProgress(stops: [.jungle: [.copy: 3, .groove: 3]]), .jungle),
        (QuestProgress(beaten: [.dino: 2]), .ice),
        (QuestProgress(beaten: [.dino: 2, .penguin: 1]), .candy),
        (QuestProgress(beaten: [.dino: 2, .penguin: 1, .gingerbread: 3]), .clouds),
        (QuestProgress(beaten: [.dino: 2, .penguin: 1, .gingerbread: 3, .unicorn: 2]), .clouds),
    ]

    /// The child is in the first world whose champion is still to beat, and stays in the last.
    @Test(arguments: currentWorlds)
    func test_currentWorld_followsTheChampionsBeaten(progress: QuestProgress, expected: WorldID) {
        // Arrange / Act
        let world = Self.path.currentWorld(in: progress)

        // Assert
        #expect(world?.world == expected)
    }

    @Test func test_currentWorld_onAnEmptyPath_isNil() {
        // Arrange
        let path = WorldPath(worlds: [])

        // Act
        let world = path.currentWorld(in: QuestProgress())

        // Assert
        #expect(world == nil)
    }

    @Test func test_worldAfter_eachWorld_isTheNextAndTheLastHasNone() {
        // Arrange
        let worlds: [WorldID] = [.jungle, .ice, .candy, .clouds]

        // Act
        let after = worlds.map { Self.path.world(after: $0)?.world }

        // Assert
        #expect(after == [.ice, .candy, .clouds, nil])
    }

    @Test func test_worldBefore_eachWorld_isTheOneBeforeAndTheFirstHasNone() {
        // Arrange
        let worlds: [WorldID] = [.jungle, .ice, .candy, .clouds]

        // Act
        let before = worlds.map { Self.path.world(before: $0)?.world }

        // Assert
        #expect(before == [nil, .jungle, .ice, .candy])
    }

    @Test func test_worldAfter_aWorldThePathLacks_isNil() {
        // Arrange / Act
        let world = Self.path.world(after: WorldID(rawValue: "cave"))

        // Assert
        #expect(world == nil)
    }

    private static let worldsToWin: [(AvatarID, QuestProgress, WorldID)] = [
        (.dino, QuestProgress(), .jungle),
        (.penguin, QuestProgress(), .jungle),
        (.penguin, QuestProgress(beaten: [.dino: 3]), .ice),
        (.gingerbread, QuestProgress(), .jungle),
        (.gingerbread, QuestProgress(beaten: [.dino: 3]), .ice),
        (.gingerbread, QuestProgress(beaten: [.dino: 3, .penguin: 2]), .candy),
        (.unicorn, QuestProgress(), .jungle),
        (.unicorn, QuestProgress(beaten: [.dino: 3, .penguin: 2]), .candy),
        (.unicorn, QuestProgress(beaten: [.dino: 3, .penguin: 2, .gingerbread: 1]), .clouds),
    ]

    /// A locked dancer opens its champion's world once it is open, and the way there before.
    @Test(arguments: worldsToWin)
    func test_worldToWin_opensTheChampionsWorldOrTheWayThere(avatar: AvatarID, progress: QuestProgress, expected: WorldID) {
        // Arrange / Act
        let world = Self.path.world(toWin: avatar, in: progress)

        // Assert
        #expect(world?.world == expected)
    }

    @Test func test_worldToWin_aDancerNoChampionGives_isNil() {
        // Arrange / Act
        let world = Self.path.world(toWin: .bau, in: QuestProgress())

        // Assert
        #expect(world == nil)
    }
}
