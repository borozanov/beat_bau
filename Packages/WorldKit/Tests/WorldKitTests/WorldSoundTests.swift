import Testing
@testable import WorldKit

struct WorldSoundTests {
    private static let sampleRate = 44_100.0
    /// 90 BPM, the studio's tempo (D11).
    private static let framesPerBeat = 29_400
    /// Float maths may differ in the last bits between optimised and debug builds.
    private static let tolerance: Float = 1e-5

    /// Samples of the studio's bar and count-in as BeatBauCore's `SoundSynth` rendered them
    /// before it moved into WorldKit (F22, step 1). The move must not change a sound.
    private static let studioBarBefore: [Int: Float] = [
        0: 0.019871151, 100: 0.678797185, 1_000: -0.528037429, 14_700: -0.005019020,
        29_400: 0.002934425, 29_500: 0.533530831, 44_100: -0.005019020, 100_000: -0.021210101,
        176_400: 0.019871151, 235_199: 0,
    ]
    private static let countInBefore: [Int: Float] = [
        0: 0, 50: -0.018630154, 500: -0.099335164, 29_400: 0, 29_450: 0.013974150, 88_200: 0,
    ]

    @Test func test_bar_studio_soundsAsBeforeTheMove() {
        // Arrange / Act
        let bar = WorldSound.bar(
            for: .studio, sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, counts: 8
        )

        // Assert
        let changed = Self.studioBarBefore.filter { index, sample in abs(bar[index] - sample) > Self.tolerance }
        #expect(bar.count == 235_200 && changed.isEmpty)
    }

    @Test func test_countIn_soundsAsBeforeTheMove() {
        // Arrange / Act
        let countIn = WorldSound.countIn(sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, beats: 4)

        // Assert
        let changed = Self.countInBefore.filter { index, sample in abs(countIn[index] - sample) > Self.tolerance }
        #expect(countIn.count == 117_600 && changed.isEmpty)
    }

    @Test func test_bar_unknownWorld_soundsLikeTheStudio() {
        // Arrange
        let unknown = WorldMusic(world: WorldID(rawValue: "volcanoIsland"), layers: .all)
        let studio = WorldSound.bar(
            for: .studio, sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, counts: 8
        )

        // Act
        let bar = WorldSound.bar(
            for: unknown, sampleRate: Self.sampleRate, framesPerBeat: Self.framesPerBeat, counts: 8
        )

        // Assert
        #expect(bar == studio)
    }
}
