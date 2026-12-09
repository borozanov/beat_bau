import Testing
@testable import BeatBauCore

struct AudioWarmUpTests {
    private static let clock = BeatClock(sampleRate: 44_100, tempoBPM: 90, hasCountIn: true, repeats: 1)
    private static let laterClock = BeatClock(sampleRate: 44_100, tempoBPM: 90, hasCountIn: true, repeats: 4)

    /// A warm-up that has started and not finished yet.
    private func warming() throws -> (AudioWarmUp, AudioWarmUp.Ticket) {
        var warmUp = AudioWarmUp()
        let ticket = warmUp.prepare(engineRunning: false)
        return (warmUp, try #require(ticket))
    }

    /// A warm-up that has finished: the engine is ready.
    private func ready() throws -> AudioWarmUp {
        var (warmUp, ticket) = try warming()
        _ = warmUp.warmUpSucceeded(ticket)
        return warmUp
    }

    private func startsWarmUp(_ step: AudioWarmUp.PlayStep) -> Bool {
        if case .warmUp = step { true } else { false }
    }

    // MARK: - Preparing

    @Test func test_prepare_whenCold_startsWarmUp() {
        // Arrange
        var warmUp = AudioWarmUp()

        // Act
        let ticket = warmUp.prepare(engineRunning: false)

        // Assert
        #expect(ticket != nil)
    }

    @Test func test_prepare_whenWarmUpIsRunning_joinsIt() throws {
        // Arrange
        var (warmUp, _) = try warming()

        // Act
        let ticket = warmUp.prepare(engineRunning: false)

        // Assert
        #expect(ticket == nil)
    }

    @Test func test_prepare_whenEngineIsRunning_leavesItAlone() throws {
        // Arrange
        var warmUp = try ready()

        // Act
        let ticket = warmUp.prepare(engineRunning: true)

        // Assert
        #expect(ticket == nil)
    }

    @Test func test_prepare_whenEngineHasStopped_warmsUpAgain() throws {
        // Arrange
        var warmUp = try ready()

        // Act
        let ticket = warmUp.prepare(engineRunning: false)

        // Assert
        #expect(ticket != nil)
    }

    // MARK: - Playing

    @Test func test_play_whenEngineIsRunning_playsNow() throws {
        // Arrange
        var warmUp = try ready()

        // Act
        let step = warmUp.play(Self.clock, engineRunning: true)

        // Assert
        #expect(step == .playNow(Self.clock))
    }

    @Test func test_play_whenWarmUpIsRunning_waitsForIt() throws {
        // Arrange
        var (warmUp, _) = try warming()

        // Act
        let step = warmUp.play(Self.clock, engineRunning: false)

        // Assert
        #expect(step == .waitForWarmUp)
    }

    @Test func test_play_whenWarmUpIsRunning_isWaitingToPlay() throws {
        // Arrange
        var (warmUp, _) = try warming()

        // Act
        _ = warmUp.play(Self.clock, engineRunning: false)

        // Assert
        #expect(warmUp.isWaitingToPlay)
    }

    @Test func test_play_whenCold_startsWarmUp() {
        // Arrange
        var warmUp = AudioWarmUp()

        // Act
        let step = warmUp.play(Self.clock, engineRunning: false)

        // Assert
        #expect(startsWarmUp(step))
    }

    @Test func test_play_whenEngineHasStopped_startsWarmUp() throws {
        // Arrange
        var warmUp = try ready()

        // Act
        let step = warmUp.play(Self.clock, engineRunning: false)

        // Assert
        #expect(startsWarmUp(step))
    }

    @Test func test_play_whenEngineIsRunning_isNotWaitingToPlay() throws {
        // Arrange
        var warmUp = try ready()

        // Act
        _ = warmUp.play(Self.clock, engineRunning: true)

        // Assert
        #expect(!warmUp.isWaitingToPlay)
    }

    // MARK: - A warm-up succeeds

    @Test func test_warmUpSucceeded_whenPlayIsWaiting_startsThatPlay() throws {
        // Arrange
        var (warmUp, ticket) = try warming()
        _ = warmUp.play(Self.clock, engineRunning: false)

        // Act
        let outcome = warmUp.warmUpSucceeded(ticket)

        // Assert
        #expect(outcome == .keepAndPlay(Self.clock))
    }

    @Test func test_warmUpSucceeded_whenPlayIsWaiting_noLongerWaits() throws {
        // Arrange
        var (warmUp, ticket) = try warming()
        _ = warmUp.play(Self.clock, engineRunning: false)

        // Act
        _ = warmUp.warmUpSucceeded(ticket)

        // Assert
        #expect(!warmUp.isWaitingToPlay)
    }

    @Test func test_warmUpSucceeded_whenNothingWaits_keepsEngine() throws {
        // Arrange
        var (warmUp, ticket) = try warming()

        // Act
        let outcome = warmUp.warmUpSucceeded(ticket)

        // Assert
        #expect(outcome == .keep)
    }

    @Test func test_warmUpSucceeded_whenTwoPlaysWaited_startsTheLatest() throws {
        // Arrange
        var (warmUp, ticket) = try warming()
        _ = warmUp.play(Self.clock, engineRunning: false)
        _ = warmUp.play(Self.laterClock, engineRunning: false)

        // Act
        let outcome = warmUp.warmUpSucceeded(ticket)

        // Assert
        #expect(outcome == .keepAndPlay(Self.laterClock))
    }

    @Test func test_warmUpSucceeded_whenWaitingPlayWasCancelled_startsNothing() throws {
        // Arrange: play, then an interruption (or the child's stop) before the audio was ready.
        var (warmUp, ticket) = try warming()
        _ = warmUp.play(Self.clock, engineRunning: false)
        warmUp.cancelPlay()

        // Act
        let outcome = warmUp.warmUpSucceeded(ticket)

        // Assert
        #expect(outcome == .keep)
    }

    @Test func test_warmUpSucceeded_afterReset_discardsEngine() throws {
        // Arrange
        var (warmUp, staleTicket) = try warming()
        _ = warmUp.reset()

        // Act
        let outcome = warmUp.warmUpSucceeded(staleTicket)

        // Assert
        #expect(outcome == .discard)
    }

    @Test func test_warmUpSucceeded_afterReset_keepsNewWarmUpRunning() throws {
        // Arrange
        var (warmUp, staleTicket) = try warming()
        let newTicket = warmUp.reset()

        // Act
        _ = warmUp.warmUpSucceeded(staleTicket)

        // Assert
        #expect(warmUp.phase == .warming(newTicket))
    }

    // MARK: - A warm-up fails

    @Test func test_warmUpFailed_whenPlayIsWaiting_dropsIt() throws {
        // Arrange
        var (warmUp, ticket) = try warming()
        _ = warmUp.play(Self.clock, engineRunning: false)

        // Act
        warmUp.warmUpFailed(ticket)

        // Assert
        #expect(!warmUp.isWaitingToPlay)
    }

    @Test func test_warmUpFailed_whenCalled_nextPlayWarmsUpAgain() throws {
        // Arrange
        var (warmUp, ticket) = try warming()
        warmUp.warmUpFailed(ticket)

        // Act
        let step = warmUp.play(Self.clock, engineRunning: false)

        // Assert
        #expect(startsWarmUp(step))
    }

    @Test func test_warmUpFailed_whenStale_keepsNewWarmUpRunning() throws {
        // Arrange
        var (warmUp, staleTicket) = try warming()
        let newTicket = warmUp.reset()

        // Act
        warmUp.warmUpFailed(staleTicket)

        // Assert
        #expect(warmUp.phase == .warming(newTicket))
    }

    // MARK: - Media services reset

    @Test func test_reset_whenPlayIsWaiting_dropsIt() throws {
        // Arrange
        var (warmUp, _) = try warming()
        _ = warmUp.play(Self.clock, engineRunning: false)

        // Act
        _ = warmUp.reset()

        // Assert
        #expect(!warmUp.isWaitingToPlay)
    }

    @Test func test_reset_whenWarmUpIsRunning_issuesNewTicket() throws {
        // Arrange
        var (warmUp, runningTicket) = try warming()

        // Act
        let newTicket = warmUp.reset()

        // Assert
        #expect(newTicket != runningTicket)
    }
}
