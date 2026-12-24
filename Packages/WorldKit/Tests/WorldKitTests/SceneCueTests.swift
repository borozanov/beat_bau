import Testing
@testable import WorldKit

/// What a backdrop is told to do (F22), and that it stands still with Reduce Motion (I-042).
struct SceneCueTests {
    private static let beat = SceneCue.beat(
        SceneBeat(number: 3, isOffBeat: false, isCountIn: false, beatDuration: .milliseconds(667))
    )

    @Test func test_calmed_withReduceMotion_isStill() {
        // Arrange / Act
        let cue = Self.beat.calmed(byReduceMotion: true)

        // Assert
        #expect(cue == .still)
    }

    @Test func test_calmed_withoutReduceMotion_keepsTheBeat() {
        // Arrange / Act
        let cue = Self.beat.calmed(byReduceMotion: false)

        // Assert
        #expect(cue == Self.beat)
    }
}
