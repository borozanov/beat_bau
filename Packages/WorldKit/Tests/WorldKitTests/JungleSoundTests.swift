import Testing
import WorldKit

/// The jungle's bar (D16, F22), through `WorldSound` as the transport asks for it.
struct JungleSoundTests {
    private static let sampleRate = 44_100.0
    /// 90 BPM, the studio's tempo (D11).
    private static let framesPerBeat = 29_400
    private static let counts = 8
    private static let layers: [WorldLayers] = [.bass, .drums, .melody, .sparkle]

    private func bar(_ layers: WorldLayers) -> [Float] {
        WorldSound.bar(
            for: WorldMusic(world: .jungle, layers: layers),
            sampleRate: Self.sampleRate,
            framesPerBeat: Self.framesPerBeat,
            counts: Self.counts
        )
    }

    private func energy(_ samples: [Float]) -> Double {
        samples.reduce(0.0) { $0 + Double($1) * Double($1) }
    }

    @Test(arguments: [WorldLayers.asleep, .all])
    func test_bar_jungle_isExactlyTheBarLong(layers: WorldLayers) {
        // Arrange / Act
        let bar = bar(layers)

        // Assert
        #expect(bar.count == Self.counts * Self.framesPerBeat)
    }

    @Test func test_bar_jungleAwake_staysWithinFullScale() {
        // Arrange / Act
        let bar = bar(.all)

        // Assert
        #expect(bar.allSatisfy { abs($0) <= 1 })
    }

    @Test func test_bar_jungleRenderedTwice_isIdentical() {
        // Arrange
        let first = bar(.all)

        // Act
        let second = bar(.all)

        // Assert
        #expect(first == second)
    }

    /// The pulse never sleeps, so a child can find the beat in a world that hasn't woken up.
    @Test func test_bar_jungleAsleep_hasSoundRightAfterEveryBeat() {
        // Arrange
        let audibleLevel: Float = 0.05
        let window = 2_000

        // Act
        let bar = bar(.asleep)

        // Assert
        let silentBeats = (0..<Self.counts).filter { beat in
            let start = beat * Self.framesPerBeat
            return !bar[start..<start + window].contains { abs($0) > audibleLevel }
        }
        #expect(silentBeats.isEmpty)
    }

    @Test(arguments: layers)
    func test_bar_jungle_eachLayerAddsSound(layer: WorldLayers) {
        // Arrange
        let asleep = energy(bar(.asleep))

        // Act
        let withLayer = energy(bar(layer))

        // Assert
        #expect(withLayer > asleep)
    }

    @Test func test_bar_jungleAwake_soundsDifferentFromTheStudio() {
        // Arrange
        let studio = WorldSound.bar(
            for: .studio, sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, counts: Self.counts
        )

        // Act
        let jungle = bar(.all)

        // Assert
        #expect(jungle != studio)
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
