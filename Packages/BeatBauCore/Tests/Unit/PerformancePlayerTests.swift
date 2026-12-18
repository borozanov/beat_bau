import Testing
import WorldKit
@testable import BeatBauCore

@MainActor
struct PerformancePlayerTests {
    /// The test transport's sample rate (`TransportDouble`).
    private static let sampleRate = 44_100.0
    /// Derived from the player's tempo, so these tests follow a tempo change.
    private static let framesPerBeat = Int64(sampleRate * 60 / PerformancePlayer.tempoBPM)
    /// Every performance counts in for four beats before count 1.
    private static let countInFrames = 4 * framesPerBeat
    /// One bar danced once, after the count-in.
    private static let endFrame = countInFrames + Int64(BeatClock.countsPerBar) * framesPerBeat

    private let transport = TransportDouble()
    private let ticker = TickerDouble()

    private func makePlayer() -> PerformancePlayer {
        PerformancePlayer(transport: transport, ticker: ticker)
    }

    /// Plays one bar and records how it ended.
    private func playRecordingEnds(_ player: PerformancePlayer) throws -> EndRecorder {
        let recorder = EndRecorder()
        try player.play(repeats: 1) { recorder.ends.append($0) }
        return recorder
    }

    // MARK: - Preparing

    @Test func test_prepare_whenCalled_preparesTransport() async {
        // Arrange
        let player = makePlayer()

        // Act
        await player.prepare()

        // Assert
        #expect(transport.prepareCount == 1)
    }

    // MARK: - Playing

    @Test func test_play_whenStarted_isPlaying() throws {
        // Arrange
        let player = makePlayer()

        // Act
        try player.play(repeats: 1)

        // Assert
        #expect(player.isPlaying)
    }

    @Test func test_play_whenStarted_alwaysCountsIn() throws {
        // Arrange
        let player = makePlayer()

        // Act
        try player.play(repeats: 1)

        // Assert
        #expect(transport.startedClocks.last?.countInBeats == BeatClock.countInBeatCount)
    }

    @Test func test_play_withoutCountIn_startsOnCountOne() throws {
        // Arrange: a replay the child asked for starts at once (the battle's watch again).
        let player = makePlayer()

        // Act
        try player.play(repeats: 1, countsIn: false)

        // Assert
        #expect(transport.startedClocks.last?.countInBeats == 0)
    }

    @Test func test_tick_withoutCountIn_isOnCountOneFromTheFirstFrame() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1, countsIn: false)
        transport.currentFrame = 0

        // Act
        player.tick()

        // Assert
        #expect(player.playhead?.section == .routine && player.playhead?.count == 0)
    }

    @Test func test_play_whenRepeatsIsFour_startsTransportWithMatchingClock() throws {
        // Arrange
        let player = makePlayer()

        // Act
        try player.play(repeats: 4)

        // Assert
        let expected = BeatClock(sampleRate: Self.sampleRate, tempoBPM: PerformancePlayer.tempoBPM, hasCountIn: true, repeats: 4)
        #expect(transport.startedClocks == [expected])
    }

    @Test func test_play_withoutMusic_playsTheStudiosBeat() throws {
        // Arrange
        let player = makePlayer()

        // Act
        try player.play(repeats: 1)

        // Assert
        #expect(transport.startedMusic == [.studio])
    }

    @Test func test_play_inAWorld_startsTransportWithThatWorldsMusic() throws {
        // Arrange
        let player = makePlayer()
        let music = WorldMusic(world: WorldID(rawValue: "jungle"), layers: [.bass, .drums])

        // Act
        try player.play(repeats: 1, music: music)

        // Assert
        #expect(transport.startedMusic == [music])
    }

    @Test func test_play_whenStarted_runsTicker() throws {
        // Arrange
        let player = makePlayer()

        // Act
        try player.play(repeats: 1)

        // Assert
        #expect(ticker.isRunning)
    }

    @Test func test_play_whenTransportFails_throws() {
        // Arrange
        transport.startError = StubError()
        let player = makePlayer()

        // Act & Assert
        #expect(throws: StubError.self) { try player.play(repeats: 1) }
    }

    @Test func test_play_whenTransportFails_staysStopped() {
        // Arrange
        transport.startError = StubError()
        let player = makePlayer()

        // Act
        try? player.play(repeats: 1)

        // Assert
        #expect(!player.isPlaying && !ticker.isRunning)
    }

    @Test func test_play_whenAlreadyPlaying_doesNotReportTheFirstPerformanceEnded() throws {
        // Arrange: a new play stops the one before, which is not an end of its own.
        let player = makePlayer()
        let recorder = try playRecordingEnds(player)

        // Act
        try player.play(repeats: 1)

        // Assert
        #expect(recorder.ends.isEmpty)
    }

    @Test func test_play_whenAlreadyPlaying_startsFromTheTop() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.countInFrames + Self.framesPerBeat
        player.tick()

        // Act
        try player.play(repeats: 1)

        // Assert
        #expect(player.playhead == nil && transport.startedClocks.count == 2)
    }

    // MARK: - Following the music

    @Test func test_tick_whenAudioReachesSecondRoutineBeat_movesPlayheadThere() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.countInFrames + Self.framesPerBeat

        // Act
        player.tick()

        // Assert
        #expect(player.playhead?.count == 1)
    }

    @Test func test_tick_whenAudioHasNotBeenHeardYet_keepsPlayheadEmpty() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = -500

        // Act
        player.tick()

        // Assert
        #expect(player.playhead == nil)
    }

    @Test func test_tick_whenTransportWaitsForAudioToBeReady_staysPlaying() throws {
        // Arrange: a play that waits for the warm-up reports playing, with no frame yet (I-022).
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = nil

        // Act
        player.tick()

        // Assert
        #expect(player.isPlaying)
    }

    @Test func test_tick_whenStopped_leavesTransportAlone() {
        // Arrange
        let player = makePlayer()
        transport.currentFrame = Self.countInFrames

        // Act
        player.tick()

        // Assert
        #expect(player.playhead == nil && transport.stopCount == 0)
    }

    // MARK: - Ending by itself

    @Test func test_tick_whenPerformanceIsOver_stopsPlayback() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.endFrame

        // Act
        player.tick()

        // Assert
        #expect(!player.isPlaying && player.playhead == nil)
    }

    @Test func test_tick_whenPerformanceIsOver_reportsFinished() throws {
        // Arrange
        let player = makePlayer()
        let recorder = try playRecordingEnds(player)
        transport.currentFrame = Self.endFrame

        // Act
        player.tick()

        // Assert
        #expect(recorder.ends == [.finished])
    }

    @Test func test_tick_whenAudioWasInterrupted_stopsPlayback() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.isPlaying = false

        // Act
        player.tick()

        // Assert
        #expect(!player.isPlaying && !ticker.isRunning)
    }

    @Test func test_tick_whenAudioWasInterrupted_reportsInterrupted() throws {
        // Arrange
        let player = makePlayer()
        let recorder = try playRecordingEnds(player)
        transport.isPlaying = false

        // Act
        player.tick()

        // Assert
        #expect(recorder.ends == [.interrupted])
    }

    @Test func test_tick_afterPerformanceEnded_doesNotReportAgain() throws {
        // Arrange
        let player = makePlayer()
        let recorder = try playRecordingEnds(player)
        transport.currentFrame = Self.endFrame
        player.tick()

        // Act
        player.tick()

        // Assert
        #expect(recorder.ends.count == 1)
    }

    @Test func test_tick_whenEndStartsTheNextPerformance_keepsItPlaying() throws {
        // Arrange: the battle may start the next phrase as soon as one ends.
        let player = makePlayer()
        try player.play(repeats: 1) { _ in _ = try? player.play(repeats: 1) }
        transport.currentFrame = Self.endFrame

        // Act
        player.tick()

        // Assert
        #expect(player.isPlaying && transport.startedClocks.count == 2)
    }

    // MARK: - Stopping

    @Test func test_stop_whenPlaying_clearsPlayhead() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.countInFrames
        player.tick()

        // Act
        player.stop()

        // Assert
        #expect(player.playhead == nil && !player.isPlaying)
    }

    @Test func test_stop_whenPlaying_stopsTransportAndTicker() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)

        // Act
        player.stop()

        // Assert
        #expect(transport.stopCount == 1 && !ticker.isRunning)
    }

    @Test func test_stop_whenPlaying_doesNotReportAnEnd() throws {
        // Arrange: whoever stops a performance already knows it stopped.
        let player = makePlayer()
        let recorder = try playRecordingEnds(player)

        // Act
        player.stop()

        // Assert
        #expect(recorder.ends.isEmpty)
    }

    @Test func test_stop_whenStopped_leavesTransportAlone() {
        // Arrange
        let player = makePlayer()

        // Act
        player.stop()

        // Assert
        #expect(transport.stopCount == 0)
    }

    // MARK: - The next beat

    @Test func test_positionBeatsAhead_whenTwoBeatsFromCountOne_isCountThree() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.countInFrames
        player.tick()

        // Act
        let position = player.position(beatsAhead: 2)

        // Assert
        #expect(position?.section == .routine && position?.count == 2)
    }

    @Test func test_positionBeatsAhead_whenStopped_isNil() {
        // Arrange
        let player = makePlayer()

        // Act
        let position = player.position(beatsAhead: 2)

        // Assert
        #expect(position == nil)
    }

    @Test func test_upcomingPosition_whenCountingInOnEight_isFirstRoutineCount() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.countInFrames - Self.framesPerBeat
        player.tick()

        // Act
        let upcoming = player.upcomingPosition

        // Assert
        #expect(upcoming?.section == .routine && upcoming?.count == 0)
    }

    @Test func test_upcomingPosition_whenOnLastBeat_isNil() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.endFrame - Self.framesPerBeat
        player.tick()

        // Act
        let upcoming = player.upcomingPosition

        // Assert
        #expect(player.playhead?.count == 7 && upcoming == nil)
    }

    @Test func test_upcomingPosition_whenStopped_isNil() {
        // Arrange
        let player = makePlayer()

        // Act
        let upcoming = player.upcomingPosition

        // Assert
        #expect(upcoming == nil)
    }

    // MARK: - The frame heard now (Groove)

    @Test func test_heardBeatFrame_whenPlaying_isTheFrameBeingHeard() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = Self.countInFrames + 1_234

        // Act
        let frame = player.heardBeatFrame()

        // Assert
        #expect(frame == Self.countInFrames + 1_234)
    }

    @Test func test_heardBeatFrame_whenAudioIsNotReadyYet_isNil() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)
        transport.currentFrame = nil

        // Act
        let frame = player.heardBeatFrame()

        // Assert
        #expect(frame == nil)
    }

    @Test func test_heardBeatFrame_whenStopped_isNil() {
        // Arrange: a transport left with a frame must not count once the performance is over.
        let player = makePlayer()
        transport.currentFrame = Self.countInFrames

        // Act
        let frame = player.heardBeatFrame()

        // Assert
        #expect(frame == nil)
    }

    // MARK: - The performance's clock (Groove)

    @Test func test_clock_whenPlaying_isThePerformancesClock() throws {
        // Arrange
        let player = makePlayer()

        // Act
        try player.play(repeats: 2)

        // Assert
        #expect(player.clock == transport.startedClocks.last)
    }

    @Test func test_clock_whenStopped_isNil() throws {
        // Arrange
        let player = makePlayer()
        try player.play(repeats: 1)

        // Act
        player.stop()

        // Assert
        #expect(player.clock == nil)
    }

    @Test func test_sampleRate_whenAsked_isTheTransports() {
        // Arrange
        let player = makePlayer()

        // Act
        let sampleRate = player.sampleRate

        // Assert
        #expect(sampleRate == transport.sampleRate)
    }
}

/// Records how performances ended, in order.
@MainActor
private final class EndRecorder {
    var ends: [PerformanceEnd] = []
}
