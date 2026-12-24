import Testing
@testable import WorldKit

/// The voices with a pitch that moves, where a mistake would put a tune out of key (F25), and the
/// harp, whose long ring must not end with a click (F16).
struct VoicesTests {
    private static let sampleRate = 44_100.0
    private static let note = 1_000.0
    private let voices = Voices(sampleRate: sampleRate)

    /// How long each wave of a voice lasts, in seconds, in order: the higher the pitch, the shorter.
    private func waveLengths(_ samples: [Float]) -> [Double] {
        let crossings = samples.indices.dropFirst().filter { samples[$0 - 1] <= 0 && samples[$0] > 0 }
        return zip(crossings, crossings.dropFirst()).map { Double($1 - $0) / Self.sampleRate }
    }

    @Test func test_pop_atItsStart_isLowerThanItsNote() throws {
        // Arrange / Act
        let first = try #require(waveLengths(voices.pop(frequency: Self.note)).first)

        // Assert
        #expect(first > 1.2 / Self.note)
    }

    @Test func test_pop_onceItHasSprungUp_isInTune() {
        // Arrange
        let settled = 60..<100
        let tolerance = 0.01

        // Act
        let waves = waveLengths(voices.pop(frequency: Self.note))[settled]

        // Assert
        let pitch = Double(waves.count) / waves.reduce(0, +)
        #expect(abs(pitch / Self.note - 1) < tolerance)
    }

    @Test func test_harp_isInTune() {
        // Arrange
        let settled = 60..<100
        let tolerance = 0.01

        // Act
        let waves = waveLengths(voices.harp(frequency: Self.note))[settled]

        // Assert
        let pitch = Double(waves.count) / waves.reduce(0, +)
        #expect(abs(pitch / Self.note - 1) < tolerance)
    }

    @Test func test_harp_atItsEnd_isSilent() throws {
        // Arrange / Act
        let last = try #require(voices.harp(frequency: Self.note).last)

        // Assert
        #expect(abs(last) < 0.001)
    }

    @Test func test_swish_staysWithinFullScale() {
        // Arrange / Act
        let swish = voices.swish()

        // Assert
        #expect(swish.allSatisfy { abs($0) <= 1 })
    }

    @Test func test_crunch_staysWithinFullScale() {
        // Arrange / Act
        let crunch = voices.crunch()

        // Assert
        #expect(crunch.allSatisfy { abs($0) <= 1 })
    }
}
