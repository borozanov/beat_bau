import Testing
@testable import WorldKit

/// What the jungle's backdrop shows when (D16, F22).
struct JungleSceneTests {
    private static let beatDuration = Duration.milliseconds(667)

    private func beat(_ number: Int, offBeat: Bool = false) -> SceneCue {
        .beat(SceneBeat(number: number, isOffBeat: offBeat, isCountIn: false, beatDuration: Self.beatDuration))
    }

    // MARK: - Waking up

    @Test(arguments: JungleScene.Part.allCases)
    func test_isAwake_asleep_showsNoPart(part: JungleScene.Part) {
        // Arrange / Act
        let isAwake = JungleScene.isAwake(part, in: .asleep)

        // Assert
        #expect(!isAwake)
    }

    @Test(arguments: JungleScene.Part.allCases)
    func test_isAwake_withOnlyItsLayer_showsThePart(part: JungleScene.Part) {
        // Arrange / Act
        let isAwake = JungleScene.isAwake(part, in: part.layer)

        // Assert
        #expect(isAwake)
    }

    @Test func test_parts_eachWakeWithADifferentLayer() {
        // Arrange / Act
        let layers = JungleScene.Part.allCases.map(\.layer.rawValue)

        // Assert
        #expect(Set(layers).count == JungleScene.Part.allCases.count)
    }

    private static let awakenings: [(WorldLayers, Double)] = [(.asleep, 0), ([.bass, .drums], 0.5), (.all, 1)]

    @Test(arguments: awakenings)
    func test_awakeness_growsWithTheLayers(layers: WorldLayers, expected: Double) {
        // Arrange / Act
        let awakeness = JungleScene.awakeness(of: layers)

        // Assert
        #expect(awakeness == expected)
    }

    // MARK: - Moving on the beat

    @Test func test_sway_whileStill_isUpright() {
        // Arrange / Act
        let sway = JungleScene.sway(at: .still)

        // Assert
        #expect(sway == 0)
    }

    @Test func test_sway_onTwoBeatsInARow_leansOneWayThenTheOther() {
        // Arrange / Act
        let first = JungleScene.sway(at: beat(4))
        let second = JungleScene.sway(at: beat(5))

        // Assert
        #expect(first == -second && first != 0)
    }

    @Test func test_sway_throughTheOffBeat_holdsItsSide() {
        // Arrange / Act
        let onBeat = JungleScene.sway(at: beat(6))
        let offBeat = JungleScene.sway(at: beat(6, offBeat: true))

        // Assert
        #expect(onBeat == offBeat)
    }

    @Test func test_puffs_asTheBeatLands_isTrue() {
        // Arrange / Act
        let puffs = JungleScene.puffs(at: beat(3))

        // Assert
        #expect(puffs)
    }

    @Test func test_puffs_onTheOffBeatOrStill_isFalse() {
        // Arrange / Act
        let offBeat = JungleScene.puffs(at: beat(3, offBeat: true))
        let still = JungleScene.puffs(at: .still)

        // Assert
        #expect(!offBeat && !still)
    }

    @Test func test_bobs_onTheOffBeat_isTrue() {
        // Arrange / Act
        let bobs = JungleScene.bobs(at: beat(3, offBeat: true))

        // Assert
        #expect(bobs)
    }

    @Test func test_isLit_whileStill_lightsEveryFirefly() {
        // Arrange / Act
        let lit = (0..<JungleScene.fireflyCount).filter { JungleScene.isLit(firefly: $0, at: .still) }

        // Assert
        #expect(lit.count == JungleScene.fireflyCount)
    }

    @Test func test_isLit_onTheNextBeat_swapsWhichFirefliesGlow() {
        // Arrange
        let fireflies = 0..<JungleScene.fireflyCount

        // Act
        let first = Set(fireflies.filter { JungleScene.isLit(firefly: $0, at: beat(8)) })
        let second = Set(fireflies.filter { JungleScene.isLit(firefly: $0, at: beat(9)) })

        // Assert
        #expect(first.isDisjoint(with: second) && first.union(second) == Set(fireflies))
    }

    // MARK: - Colours

    @Test func test_mixed_halfway_isBetweenBothColours() {
        // Arrange
        let black = RGB(0, 0, 0)

        // Act
        let grey = black.mixed(with: RGB(1, 1, 1), by: 0.5)

        // Assert
        #expect(grey == RGB(0.5, 0.5, 0.5))
    }

    @Test func test_mixed_pastTheEnd_staysAtTheOtherColour() {
        // Arrange
        let black = RGB(0, 0, 0)

        // Act
        let white = black.mixed(with: RGB(1, 1, 1), by: 3)

        // Assert
        #expect(white == RGB(1, 1, 1))
    }
}
