import Testing
@testable import WorldKit

/// What the ice world's backdrop shows when (D16, F21).
struct IceSceneTests {
    private static let beatDuration = Duration.milliseconds(667)

    private func beat(_ number: Int, offBeat: Bool = false) -> SceneCue {
        .beat(SceneBeat(number: number, isOffBeat: offBeat, isCountIn: false, beatDuration: Self.beatDuration))
    }

    // MARK: - Waking up

    @Test(arguments: IceScene.Part.allCases)
    func test_isAwake_asleep_showsNoPart(part: IceScene.Part) {
        // Arrange / Act
        let isAwake = IceScene.isAwake(part, in: .asleep)

        // Assert
        #expect(!isAwake)
    }

    @Test(arguments: IceScene.Part.allCases)
    func test_isAwake_withOnlyItsLayer_showsThePart(part: IceScene.Part) {
        // Arrange / Act
        let isAwake = IceScene.isAwake(part, in: part.layer)

        // Assert
        #expect(isAwake)
    }

    @Test func test_parts_eachWakeWithADifferentLayer() {
        // Arrange / Act
        let layers = IceScene.Part.allCases.map(\.layer.rawValue)

        // Assert
        #expect(Set(layers).count == IceScene.Part.allCases.count)
    }

    /// The Groove stop wakes the drums, and with them the northern lights the story is about.
    @Test func test_isAwake_withTheDrums_showsTheNorthernLights() {
        // Arrange / Act
        let isAwake = IceScene.isAwake(.aurora, in: .drums)

        // Assert
        #expect(isAwake)
    }

    private static let awakenings: [(WorldLayers, Double)] = [(.asleep, 0), ([.bass, .drums], 0.5), (.all, 1)]

    @Test(arguments: awakenings)
    func test_awakeness_growsWithTheLayers(layers: WorldLayers, expected: Double) {
        // Arrange / Act
        let awakeness = IceScene.awakeness(of: layers)

        // Assert
        #expect(awakeness == expected)
    }

    // MARK: - Moving on the beat

    @Test func test_bobs_onTheOffBeat_isTrue() {
        // Arrange / Act
        let bobs = IceScene.bobs(at: beat(3, offBeat: true))

        // Assert
        #expect(bobs)
    }

    @Test func test_bobs_asTheBeatLandsOrStill_isFalse() {
        // Arrange / Act
        let onBeat = IceScene.bobs(at: beat(3))
        let still = IceScene.bobs(at: .still)

        // Assert
        #expect(!onBeat && !still)
    }

    @Test func test_flares_asTheBeatLands_isTrue() {
        // Arrange / Act
        let flares = IceScene.flares(at: beat(5))

        // Assert
        #expect(flares)
    }

    @Test func test_flares_onTheOffBeatOrStill_isFalse() {
        // Arrange / Act
        let offBeat = IceScene.flares(at: beat(5, offBeat: true))
        let still = IceScene.flares(at: .still)

        // Assert
        #expect(!offBeat && !still)
    }

    @Test func test_twinkles_whileStill_twinklesNoStar() {
        // Arrange / Act
        let twinkling = (0..<IceScene.starCount).filter { IceScene.twinkles(star: $0, at: .still) }

        // Assert
        #expect(twinkling.isEmpty)
    }

    @Test func test_twinkles_overAsManyBeatsAsGroups_twinklesEveryStarOnce() {
        // Arrange
        let stars = 0..<IceScene.starCount
        let beats = 10..<(10 + IceScene.starGroups)

        // Act
        let twinkled = beats.flatMap { number in stars.filter { IceScene.twinkles(star: $0, at: beat(number)) } }

        // Assert
        #expect(twinkled.sorted() == Array(stars))
    }

    @Test func test_twinkles_throughTheOffBeat_keepsTheSameStars() {
        // Arrange
        let stars = 0..<IceScene.starCount

        // Act
        let onBeat = stars.filter { IceScene.twinkles(star: $0, at: beat(7)) }
        let offBeat = stars.filter { IceScene.twinkles(star: $0, at: beat(7, offBeat: true)) }

        // Assert
        #expect(onBeat == offBeat)
    }

    @Test func test_drift_whileStill_fallsStraight() {
        // Arrange / Act
        let drift = IceScene.drift(at: .still)

        // Assert
        #expect(drift == 0)
    }

    @Test func test_drift_onTwoBeatsInARow_driftsOneWayThenTheOther() {
        // Arrange / Act
        let first = IceScene.drift(at: beat(4))
        let second = IceScene.drift(at: beat(5))

        // Assert
        #expect(first == -second && first != 0)
    }
}
