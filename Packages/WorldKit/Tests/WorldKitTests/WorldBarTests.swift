import Testing
import WorldKit

/// The rules every world's bar keeps (D16, F21, F22), through `WorldSound` as the transport asks
/// for it: the jungle's, the ice world's, Candy's and Clouds'.
struct WorldBarTests {
    private static let sampleRate = 44_100.0
    /// 90 BPM, the studio's tempo (D11).
    private static let framesPerBeat = 29_400
    private static let counts = 8
    private static let layers: [WorldLayers] = [.bass, .drums, .melody, .sparkle]
    /// Every world with a sound of its own.
    private static let worlds: [WorldID] = [.jungle, .ice, .candy, .clouds]

    private func bar(_ world: WorldID, _ layers: WorldLayers) -> [Float] {
        WorldSound.bar(
            for: WorldMusic(world: world, layers: layers),
            sampleRate: Self.sampleRate,
            framesPerBeat: Self.framesPerBeat,
            counts: Self.counts
        )
    }

    private func energy(_ samples: [Float]) -> Double {
        samples.reduce(0.0) { $0 + Double($1) * Double($1) }
    }

    @Test(arguments: worlds, [WorldLayers.asleep, .all])
    func test_bar_world_isExactlyTheBarLong(world: WorldID, layers: WorldLayers) {
        // Arrange / Act
        let bar = bar(world, layers)

        // Assert
        #expect(bar.count == Self.counts * Self.framesPerBeat)
    }

    @Test(arguments: worlds)
    func test_bar_worldAwake_staysWithinFullScale(world: WorldID) {
        // Arrange / Act
        let bar = bar(world, .all)

        // Assert
        #expect(bar.allSatisfy { abs($0) <= 1 })
    }

    @Test(arguments: worlds)
    func test_bar_worldRenderedTwice_isIdentical(world: WorldID) {
        // Arrange
        let first = bar(world, .all)

        // Act
        let second = bar(world, .all)

        // Assert
        #expect(first == second)
    }

    /// The pulse never sleeps, so a child can find the beat in a world that hasn't woken up.
    @Test(arguments: worlds)
    func test_bar_worldAsleep_hasSoundRightAfterEveryBeat(world: WorldID) {
        // Arrange
        let audibleLevel: Float = 0.05
        let window = 2_000

        // Act
        let bar = bar(world, .asleep)

        // Assert
        let silentBeats = (0..<Self.counts).filter { beat in
            let start = beat * Self.framesPerBeat
            return !bar[start..<start + window].contains { abs($0) > audibleLevel }
        }
        #expect(silentBeats.isEmpty)
    }

    @Test(arguments: worlds, layers)
    func test_bar_world_eachLayerAddsSound(world: WorldID, layer: WorldLayers) {
        // Arrange
        let asleep = energy(bar(world, .asleep))

        // Act
        let withLayer = energy(bar(world, layer))

        // Assert
        #expect(withLayer > asleep)
    }

    @Test(arguments: worlds)
    func test_bar_worldAwake_soundsDifferentFromTheStudio(world: WorldID) {
        // Arrange
        let studio = WorldSound.bar(
            for: .studio, sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, counts: Self.counts
        )

        // Act
        let bar = bar(world, .all)

        // Assert
        #expect(bar != studio)
    }

    @Test(arguments: [WorldLayers.asleep, .all])
    func test_bar_ice_soundsDifferentFromTheJungle(layers: WorldLayers) {
        // Arrange
        let jungle = bar(.jungle, layers)

        // Act
        let ice = bar(.ice, layers)

        // Assert
        #expect(ice != jungle)
    }

    @Test(arguments: [WorldID.studio, .jungle, .ice], [WorldLayers.asleep, .all])
    func test_bar_candy_soundsDifferentFromEveryOtherWorld(other: WorldID, layers: WorldLayers) {
        // Arrange
        let otherBar = bar(other, layers)

        // Act
        let candy = bar(.candy, layers)

        // Assert
        #expect(candy != otherBar)
    }

    @Test(arguments: [WorldID.studio, .jungle, .ice, .candy], [WorldLayers.asleep, .all])
    func test_bar_clouds_soundsDifferentFromEveryOtherWorld(other: WorldID, layers: WorldLayers) {
        // Arrange
        let otherBar = bar(other, layers)

        // Act
        let clouds = bar(.clouds, layers)

        // Assert
        #expect(clouds != otherBar)
    }

    /// The bar is played back to back: a string still ringing at its end would click as it is cut off.
    @Test(arguments: worlds)
    func test_bar_worldAwake_hasAlmostFadedAtItsEnd(world: WorldID) {
        // Arrange
        let quietLevel: Float = 0.04
        let lastMoment = 220

        // Act
        let bar = bar(world, .all)

        // Assert
        #expect(bar.suffix(lastMoment).allSatisfy { abs($0) < quietLevel })
    }

    @Test func test_bar_studio_ignoresLayers() {
        // Arrange
        let asleepStudio = WorldMusic(world: .studio, layers: .asleep)

        // Act
        let bar = WorldSound.bar(
            for: asleepStudio, sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, counts: Self.counts
        )

        // Assert
        let awake = WorldSound.bar(
            for: .studio, sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, counts: Self.counts
        )
        #expect(bar == awake)
    }
}
