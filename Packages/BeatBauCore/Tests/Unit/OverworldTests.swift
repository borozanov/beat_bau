import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// The overworld's islands (F23): their order, where each stands, and what a tap opens.
struct OverworldTests {
    private static let overworld = Overworld.alpha
    private static let firstLaunch = QuestProgress()
    private static let afterRex = QuestProgress(beaten: [.dino: 2])
    private static let afterThePenguin = QuestProgress(beaten: [.dino: 2, .penguin: 3])
    private static let afterTheGingerbreadMan = QuestProgress(beaten: [.dino: 2, .penguin: 3, .gingerbread: 1])
    private static let afterEveryChampion = QuestProgress(beaten: [.dino: 2, .penguin: 3, .gingerbread: 1, .unicorn: 2])

    private func states(_ progress: QuestProgress) -> [IslandState] {
        Self.overworld.islands(in: progress).map(\.state)
    }

    private func current(_ progress: QuestProgress) -> [IslandID] {
        Self.overworld.islands(in: progress).filter(\.isCurrent).map(\.id)
    }

    // MARK: - The islands

    @Test func test_islands_inPathOrder_areTheStudioEachWorldThenTheFog() {
        // Arrange / Act
        let ids = Self.overworld.islands(in: Self.firstLaunch).map(\.id)

        // Assert
        #expect(ids == [.studio, .world(.jungle), .world(.ice), .world(.candy), .world(.clouds), .fog])
    }

    @Test func test_islands_atFirstLaunch_openTheJungleOnly() {
        // Arrange / Act
        let states = states(Self.firstLaunch)

        // Assert
        #expect(states == [.open, .open, .closed, .closed, .closed, .closed])
    }

    @Test func test_islands_afterRex_beatTheJungleWithItsStarsAndOpenIce() {
        // Arrange / Act
        let states = states(Self.afterRex)

        // Assert
        #expect(states == [.open, .beaten(stars: 2), .open, .closed, .closed, .closed])
    }

    @Test func test_islands_afterThePenguin_openCandy() {
        // Arrange / Act
        let states = states(Self.afterThePenguin)

        // Assert
        #expect(states == [.open, .beaten(stars: 2), .beaten(stars: 3), .open, .closed, .closed])
    }

    @Test func test_islands_afterTheGingerbreadMan_openClouds() {
        // Arrange / Act
        let states = states(Self.afterTheGingerbreadMan)

        // Assert
        #expect(states == [.open, .beaten(stars: 2), .beaten(stars: 3), .beaten(stars: 1), .open, .closed])
    }

    @Test func test_islands_afterEveryChampion_beatEveryWorld() {
        // Arrange / Act
        let states = states(Self.afterEveryChampion)

        // Assert
        #expect(states == [.open, .beaten(stars: 2), .beaten(stars: 3), .beaten(stars: 1), .beaten(stars: 2), .closed])
    }

    /// The penguin counted as beaten while Ice is still closed (only a seeded or broken file could
    /// say so): the path's order wins, so Ice stays closed.
    @Test func test_islands_aChampionBeatenInAClosedWorld_keepItClosed() {
        // Arrange / Act
        let states = states(QuestProgress(beaten: [.penguin: 3]))

        // Assert
        #expect(states[2] == .closed)
    }

    @Test(arguments: [firstLaunch, afterRex, afterEveryChampion])
    func test_islands_theFog_isNeverOpen(progress: QuestProgress) {
        // Arrange / Act
        let fog = Self.overworld.islands(in: progress).last

        // Assert
        #expect(fog?.id == .fog && fog?.state == .closed)
    }

    @Test(arguments: [firstLaunch, afterRex, afterEveryChampion])
    func test_islands_theStudio_isAlwaysOpen(progress: QuestProgress) {
        // Arrange / Act
        let studio = Self.overworld.islands(in: progress).first

        // Assert
        #expect(studio?.id == .studio && studio?.state == .open)
    }

    /// An open world's window is whole from the start (D20); one not open yet is grey (D16).
    @Test func test_islands_atTheStart_showTheJungleWholeAndIceAsleep() {
        // Arrange / Act
        let islands = Self.overworld.islands(in: QuestProgress())

        // Assert
        #expect(islands[1].layers == .all && islands[2].layers == .asleep)
    }

    @Test func test_islands_aPathWithoutWorlds_isTheStudioAndTheFog() {
        // Arrange
        let overworld = Overworld(path: WorldPath(worlds: []))

        // Act
        let ids = overworld.islands(in: Self.firstLaunch).map(\.id)

        // Assert
        #expect(ids == [.studio, .fog])
    }

    // MARK: - Where the dancer stands

    @Test func test_islands_atFirstLaunch_putTheDancerOnTheJungle() {
        // Arrange / Act
        let current = current(Self.firstLaunch)

        // Assert
        #expect(current == [.world(.jungle)])
    }

    @Test func test_islands_afterRex_putTheDancerOnIce() {
        // Arrange / Act
        let current = current(Self.afterRex)

        // Assert
        #expect(current == [.world(.ice)])
    }

    @Test func test_islands_afterEveryChampion_keepTheDancerOnTheLastWorld() {
        // Arrange / Act
        let current = current(Self.afterEveryChampion)

        // Assert
        #expect(current == [.world(.clouds)])
    }

    // MARK: - What a tap opens

    @Test func test_destination_ofTheStudio_isTheStudio() {
        // Arrange / Act
        let destination = Self.overworld.destination(of: .studio, in: Self.firstLaunch)

        // Assert
        #expect(destination == .studio)
    }

    @Test func test_destination_ofAnOpenWorld_isItsMap() {
        // Arrange / Act
        let destination = Self.overworld.destination(of: .world(.ice), in: Self.afterRex)

        // Assert
        #expect(destination == .world(.ice))
    }

    @Test func test_destination_ofABeatenWorld_isItsMap() {
        // Arrange / Act
        let destination = Self.overworld.destination(of: .world(.jungle), in: Self.afterEveryChampion)

        // Assert
        #expect(destination == .world(.jungle))
    }

    @Test func test_destination_ofAClosedWorld_isNothing() {
        // Arrange / Act
        let destination = Self.overworld.destination(of: .world(.ice), in: Self.firstLaunch)

        // Assert
        #expect(destination == nil)
    }

    @Test func test_destination_ofTheFog_isNothing() {
        // Arrange / Act
        let destination = Self.overworld.destination(of: .fog, in: Self.afterEveryChampion)

        // Assert
        #expect(destination == nil)
    }

    @Test func test_destination_ofAWorldHeldBack_isNothing() {
        // Arrange / Act
        let destination = Self.overworld.destination(of: .world(.ice), in: Self.afterRex, holdingBack: .ice)

        // Assert
        #expect(destination == nil)
    }

    @Test func test_destination_ofAWorldThePathLacks_isNothing() {
        // Arrange / Act
        let destination = Self.overworld.destination(of: .world(WorldID(rawValue: "cave")), in: Self.afterEveryChampion)

        // Assert
        #expect(destination == nil)
    }

    // MARK: - The path growing after a new win

    @Test func test_arrival_beforeTheOverworldEverShowed_isNothing() {
        // Arrange / Act
        let arrival = Self.overworld.arrival(since: nil, in: Self.afterRex)

        // Assert
        #expect(arrival == nil)
    }

    @Test func test_arrival_afterRexsFirstWin_isIce() {
        // Arrange / Act
        let arrival = Self.overworld.arrival(since: [], in: Self.afterRex)

        // Assert
        #expect(arrival == .ice)
    }

    @Test func test_arrival_afterThePenguinsFirstWin_isCandy() {
        // Arrange / Act
        let arrival = Self.overworld.arrival(since: [.dino], in: Self.afterThePenguin)

        // Assert
        #expect(arrival == .candy)
    }

    @Test func test_arrival_afterTheGingerbreadMansFirstWin_isClouds() {
        // Arrange / Act
        let arrival = Self.overworld.arrival(since: [.dino, .penguin], in: Self.afterTheGingerbreadMan)

        // Assert
        #expect(arrival == .clouds)
    }

    @Test func test_arrival_afterARematch_isNothing() {
        // Arrange / Act
        let arrival = Self.overworld.arrival(since: [.dino], in: QuestProgress(beaten: [.dino: 3]))

        // Assert
        #expect(arrival == nil)
    }

    /// The fog never opens, so beating the last world's champion grows no path.
    @Test func test_arrival_afterTheLastChampion_isNothing() {
        // Arrange / Act
        let arrival = Self.overworld.arrival(since: [.dino, .penguin, .gingerbread], in: Self.afterEveryChampion)

        // Assert
        #expect(arrival == nil)
    }

    @Test func test_championsBeaten_leaveOutRivalsThePathDoesNotHave() {
        // Arrange
        let progress = QuestProgress(beaten: [.dino: 1, RivalID(rawValue: "bat"): 2])

        // Act
        let beaten = Self.overworld.championsBeaten(in: progress)

        // Assert
        #expect(beaten == [.dino])
    }

    @Test func test_islands_holdingBackIce_keepItClosed() {
        // Arrange / Act
        let states = Self.overworld.islands(in: Self.afterRex, holdingBack: .ice).map(\.state)

        // Assert
        #expect(states == [.open, .beaten(stars: 2), .closed, .closed, .closed, .closed])
    }

    @Test func test_islands_holdingBackIce_keepTheDancerOnTheJungle() {
        // Arrange / Act
        let current = Self.overworld.islands(in: Self.afterRex, holdingBack: .ice).filter(\.isCurrent).map(\.id)

        // Assert
        #expect(current == [.world(.jungle)])
    }
}
