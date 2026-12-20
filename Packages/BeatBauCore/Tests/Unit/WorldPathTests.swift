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
            stops: [WorldStop(id: .copy, round: .copy([.clap, .stomp]), wakes: .bass)]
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

    // MARK: - Layers

    @Test func test_layers_atTheStart_areAsleep() {
        // Arrange / Act
        let layers = Self.path.layers(of: Self.jungle, progress: QuestProgress())

        // Assert
        #expect(layers == .asleep)
    }

    @Test func test_layers_growWithEachStopPassed() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 2, .groove: 1]])

        // Act
        let layers = Self.path.layers(of: Self.jungle, progress: progress)

        // Assert
        #expect(layers == [.bass, .drums])
    }

    @Test func test_layers_onceTheChampionIsBeaten_areAll() {
        // Arrange
        let progress = QuestProgress(beaten: [.dino: 1])

        // Act
        let layers = Self.path.layers(of: Self.jungle, progress: progress)

        // Assert
        #expect(layers == .all)
    }

    @Test func test_layers_afterTheShowWasDanced_wakeTheMelody() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.show: 3]])

        // Act
        let layers = Self.path.layers(of: Self.jungle, progress: progress)

        // Assert
        #expect(layers == .melody)
    }

    @Test func test_layers_afterTheStopsAndTheShow_areTheBassTheDrumsAndTheMelody() {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 1, .groove: 2, .show: 3]])

        // Act
        let layers = Self.path.layers(of: Self.jungle, progress: progress)

        // Assert
        #expect(layers == [.bass, .drums, .melody])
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

    @Test func test_showVisit_opensTheShowAsAwakeAsTheWorldIs() throws {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 2]])

        // Act
        let visit = try #require(Self.path.showVisit(in: Self.jungle, progress: progress))

        // Assert
        #expect(visit == ShowVisit(world: .jungle, show: try #require(Self.jungle.show), layers: .bass))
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

    @Test func test_battle_forAnOpenStop_opensInTheWorldAsAwakeAsItIs() throws {
        // Arrange
        let progress = QuestProgress(stops: [.jungle: [.copy: 3]])

        // Act
        let battle = try #require(Self.path.battle(for: .stop(.groove), in: Self.jungle, progress: progress))

        // Assert
        #expect(battle.layers == .bass && battle.goal == .stop(.groove, wakes: .drums))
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
        #expect(champions == [.dino, .penguin])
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

    // MARK: - Walking between worlds

    private static let currentWorlds: [(QuestProgress, WorldID)] = [
        (QuestProgress(), .jungle),
        (QuestProgress(stops: [.jungle: [.copy: 3, .groove: 3]]), .jungle),
        (QuestProgress(beaten: [.dino: 2]), .ice),
        (QuestProgress(beaten: [.dino: 2, .penguin: 1]), .ice),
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

    @Test func test_worldAfter_jungle_isIceAndIceHasNone() {
        // Arrange / Act
        let afterJungle = Self.path.world(after: .jungle)
        let afterIce = Self.path.world(after: .ice)

        // Assert
        #expect(afterJungle == .ice && afterIce == nil)
    }

    @Test func test_worldBefore_ice_isTheJungleAndTheJungleHasNone() {
        // Arrange / Act
        let beforeIce = Self.path.world(before: .ice)
        let beforeJungle = Self.path.world(before: .jungle)

        // Assert
        #expect(beforeIce == .jungle && beforeJungle == nil)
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
