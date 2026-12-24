import Testing
@testable import WorldKit

/// What the backdrop of Clouds shows when (D16, F16).
struct CloudsSceneTests {
    private static let beatDuration = Duration.milliseconds(667)

    private func beat(_ number: Int, offBeat: Bool = false) -> SceneCue {
        .beat(SceneBeat(number: number, isOffBeat: offBeat, isCountIn: false, beatDuration: Self.beatDuration))
    }

    // MARK: - In colour or grey

    @Test(arguments: CloudsScene.Part.allCases)
    func test_isAwake_asleep_showsNoPart(part: CloudsScene.Part) {
        // Arrange / Act
        let isAwake = CloudsScene.isAwake(part, in: .asleep)

        // Assert
        #expect(!isAwake)
    }

    @Test(arguments: CloudsScene.Part.allCases)
    func test_isAwake_withOnlyItsLayer_showsThePart(part: CloudsScene.Part) {
        // Arrange / Act
        let isAwake = CloudsScene.isAwake(part, in: part.layer)

        // Assert
        #expect(isAwake)
    }

    @Test func test_parts_eachBelongToADifferentLayer() {
        // Arrange / Act
        let layers = CloudsScene.Part.allCases.map(\.layer.rawValue)

        // Assert
        #expect(Set(layers).count == CloudsScene.Part.allCases.count)
    }

    private static let awakenings: [(WorldLayers, Double)] = [(.asleep, 0), ([.bass, .drums], 0.5), (.all, 1)]

    @Test(arguments: awakenings)
    func test_awakeness_growsWithTheLayers(layers: WorldLayers, expected: Double) {
        // Arrange / Act
        let awakeness = CloudsScene.awakeness(of: layers)

        // Assert
        #expect(awakeness == expected)
    }

    // MARK: - The clouds

    @Test func test_sinks_asTheBeatLands_isTrue() {
        // Arrange / Act
        let sinks = CloudsScene.sinks(at: beat(5))

        // Assert
        #expect(sinks)
    }

    @Test func test_sinks_onTheOffBeatOrStill_isFalse() {
        // Arrange / Act
        let offBeat = CloudsScene.sinks(at: beat(5, offBeat: true))
        let still = CloudsScene.sinks(at: .still)

        // Assert
        #expect(!offBeat && !still)
    }

    // MARK: - The rainbow

    @Test func test_lights_onEachBeat_oneColourAfterTheOther() {
        // Arrange
        let bands = 0..<CloudsScene.bandCount
        let beats = 12..<(12 + CloudsScene.bandCount)

        // Act
        let lit = beats.map { number in bands.filter { CloudsScene.lights(band: $0, at: beat(number)) } }

        // Assert
        #expect(lit == bands.map { [$0] })
    }

    @Test func test_lights_onTheOffBeatOrStill_noColour() {
        // Arrange
        let bands = 0..<CloudsScene.bandCount

        // Act
        let lit = bands.filter {
            CloudsScene.lights(band: $0, at: beat($0, offBeat: true)) || CloudsScene.lights(band: $0, at: .still)
        }

        // Assert
        #expect(lit.isEmpty)
    }

    // MARK: - The sun

    @Test func test_turns_fromBeatToBeat_isOneStepMore() {
        // Arrange
        let first = CloudsScene.turns(at: beat(8))

        // Act
        let second = CloudsScene.turns(at: beat(9))

        // Assert
        #expect(second == first + 1)
    }

    /// It rests between two beats, so the step on the beat is easy to see.
    @Test func test_turns_onTheOffBeat_holdsStill() {
        // Arrange
        let onBeat = CloudsScene.turns(at: beat(8))

        // Act
        let offBeat = CloudsScene.turns(at: beat(8, offBeat: true))

        // Assert
        #expect(offBeat == onBeat)
    }

    // MARK: - The raindrops

    @Test func test_glints_overAsManyBeatsAsGroups_glintsEveryRaindropOnce() {
        // Arrange
        let raindrops = 0..<CloudsScene.raindropCount
        let beats = 10..<(10 + CloudsScene.raindropGroups)

        // Act
        let glinted = beats.flatMap { number in raindrops.filter { CloudsScene.glints(raindrop: $0, at: beat(number)) } }

        // Assert
        #expect(glinted.sorted() == Array(raindrops))
    }

    @Test func test_glints_onTheOffBeatOrStill_noRaindrop() {
        // Arrange
        let raindrops = 0..<CloudsScene.raindropCount

        // Act
        let glinted = raindrops.filter {
            CloudsScene.glints(raindrop: $0, at: beat($0, offBeat: true)) || CloudsScene.glints(raindrop: $0, at: .still)
        }

        // Assert
        #expect(glinted.isEmpty)
    }
}
