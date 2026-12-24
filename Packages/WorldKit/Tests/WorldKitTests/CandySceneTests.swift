import Testing
@testable import WorldKit

/// What Candy's backdrop shows when (D16, F25).
struct CandySceneTests {
    private static let beatDuration = Duration.milliseconds(667)

    private func beat(_ number: Int, offBeat: Bool = false) -> SceneCue {
        .beat(SceneBeat(number: number, isOffBeat: offBeat, isCountIn: false, beatDuration: Self.beatDuration))
    }

    // MARK: - In colour or grey

    @Test(arguments: CandyScene.Part.allCases)
    func test_isAwake_asleep_showsNoPart(part: CandyScene.Part) {
        // Arrange / Act
        let isAwake = CandyScene.isAwake(part, in: .asleep)

        // Assert
        #expect(!isAwake)
    }

    @Test(arguments: CandyScene.Part.allCases)
    func test_isAwake_withOnlyItsLayer_showsThePart(part: CandyScene.Part) {
        // Arrange / Act
        let isAwake = CandyScene.isAwake(part, in: part.layer)

        // Assert
        #expect(isAwake)
    }

    @Test func test_parts_eachBelongToADifferentLayer() {
        // Arrange / Act
        let layers = CandyScene.Part.allCases.map(\.layer.rawValue)

        // Assert
        #expect(Set(layers).count == CandyScene.Part.allCases.count)
    }

    private static let awakenings: [(WorldLayers, Double)] = [(.asleep, 0), ([.bass, .drums], 0.5), (.all, 1)]

    @Test(arguments: awakenings)
    func test_awakeness_growsWithTheLayers(layers: WorldLayers, expected: Double) {
        // Arrange / Act
        let awakeness = CandyScene.awakeness(of: layers)

        // Assert
        #expect(awakeness == expected)
    }

    // MARK: - The lollipops

    @Test func test_dips_asTheBeatLands_isTrue() {
        // Arrange / Act
        let dips = CandyScene.dips(at: beat(5))

        // Assert
        #expect(dips)
    }

    @Test func test_dips_onTheOffBeatOrStill_isFalse() {
        // Arrange / Act
        let offBeat = CandyScene.dips(at: beat(5, offBeat: true))
        let still = CandyScene.dips(at: .still)

        // Assert
        #expect(!offBeat && !still)
    }

    @Test func test_lean_whileStill_isUpright() {
        // Arrange / Act
        let lean = CandyScene.lean(at: .still)

        // Assert
        #expect(lean == 0)
    }

    @Test func test_lean_onTwoBeatsInARow_goesOneWayThenTheOther() {
        // Arrange / Act
        let first = CandyScene.lean(at: beat(4))
        let second = CandyScene.lean(at: beat(5))

        // Assert
        #expect(first == -second && first != 0)
    }

    // MARK: - The gumdrops

    @Test func test_hops_onEachBeat_oneGumdropAfterTheOther() {
        // Arrange
        let gumdrops = 0..<CandyScene.gumdropCount
        let beats = 8..<(8 + CandyScene.gumdropCount)

        // Act
        let hopping = beats.map { number in gumdrops.filter { CandyScene.hops(gumdrop: $0, at: beat(number)) } }

        // Assert
        #expect(hopping == gumdrops.map { [$0] })
    }

    @Test func test_hops_onTheOffBeatOrStill_everyGumdropStands() {
        // Arrange
        let gumdrops = 0..<CandyScene.gumdropCount

        // Act
        let hopping = gumdrops.filter {
            CandyScene.hops(gumdrop: $0, at: beat($0, offBeat: true)) || CandyScene.hops(gumdrop: $0, at: .still)
        }

        // Assert
        #expect(hopping.isEmpty)
    }

    // MARK: - The sprinkles

    @Test func test_pops_overAsManyBeatsAsGroups_popsEverySprinkleOnce() {
        // Arrange
        let sprinkles = 0..<CandyScene.sprinkleCount
        let beats = 10..<(10 + CandyScene.sprinkleGroups)

        // Act
        let popped = beats.flatMap { number in sprinkles.filter { CandyScene.pops(sprinkle: $0, at: beat(number)) } }

        // Assert
        #expect(popped.sorted() == Array(sprinkles))
    }

    @Test func test_pops_onTheOffBeatOrStill_popsNoSprinkle() {
        // Arrange
        let sprinkles = 0..<CandyScene.sprinkleCount

        // Act
        let popped = sprinkles.filter {
            CandyScene.pops(sprinkle: $0, at: beat($0, offBeat: true)) || CandyScene.pops(sprinkle: $0, at: .still)
        }

        // Assert
        #expect(popped.isEmpty)
    }
}
