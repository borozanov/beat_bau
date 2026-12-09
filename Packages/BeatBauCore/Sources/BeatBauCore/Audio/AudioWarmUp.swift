import Foundation

/// Whether the audio engine is ready to play, and what happens to a play that comes before it is.
///
/// Warming up (activating the session, building the engine's output and starting it) can wait for
/// the audio server, so `AudioTransport` does it off the main thread (I-014, I-022). These rules
/// decide when a warm-up starts, what a play does meanwhile, and which result counts; the engine
/// work itself stays in the app target. Every rule is unit-tested without iOS.
public struct AudioWarmUp: Equatable, Sendable {
    /// One warm-up. A result is only used if its ticket is still the current one, so a warm-up
    /// that finishes after a media services reset can be recognised and thrown away.
    public struct Ticket: Hashable, Sendable {
        let number: Int
    }

    public enum Phase: Equatable, Sendable {
        /// No engine is ready and no warm-up is running: at launch, or after a failed warm-up.
        case cold
        /// A warm-up is running; while it does, it owns the engine.
        case warming(Ticket)
        /// The engine was warmed up. It may have stopped since (an interruption, a route change).
        case ready
    }

    /// What `play(_:engineRunning:)` asks the transport to do.
    public enum PlayStep: Equatable, Sendable {
        /// Schedule the music and start the player now.
        case playNow(BeatClock)
        /// A warm-up is already running; the play starts when it succeeds.
        case waitForWarmUp
        /// Start this warm-up; the play starts when it succeeds.
        case warmUp(Ticket)
    }

    /// What to do with the engine a successful warm-up hands back.
    public enum Outcome: Equatable, Sendable {
        /// Keep it; nothing is waiting to play.
        case keep
        /// Keep it and start this play, which was waiting for the warm-up.
        case keepAndPlay(BeatClock)
        /// Throw it away: a newer warm-up replaced this one (after a media services reset).
        case discard
    }

    public private(set) var phase = Phase.cold
    /// The play that waits for the running warm-up, if any.
    public private(set) var waitingPlay: BeatClock?
    private var ticketsIssued = 0

    public init() {}

    /// `true` while a play waits for the audio to be ready. The transport reports itself as
    /// playing then, with no frame heard yet, so the store waits for the first frame.
    public var isWaitingToPlay: Bool {
        waitingPlay != nil
    }

    /// Gets the audio ready without playing anything: at launch, after an interruption ends, after
    /// a configuration change. A running engine is left alone and a running warm-up is joined.
    /// Returns the warm-up to start, or `nil` when there is nothing to do.
    public mutating func prepare(engineRunning: Bool) -> Ticket? {
        switch phase {
        case .warming:
            nil
        case .ready where engineRunning:
            nil
        case .cold, .ready:
            beginWarmUp()
        }
    }

    /// A play was requested. It starts now if the engine is running; otherwise it waits for the
    /// running warm-up, or starts one. A later play replaces an earlier one that is still waiting.
    public mutating func play(_ clock: BeatClock, engineRunning: Bool) -> PlayStep {
        switch phase {
        case .ready where engineRunning:
            waitingPlay = nil
            return .playNow(clock)
        case .warming:
            waitingPlay = clock
            return .waitForWarmUp
        case .cold, .ready:
            waitingPlay = clock
            return .warmUp(beginWarmUp())
        }
    }

    /// Playback was stopped: by the child, an interruption or a lost output. A play that was still
    /// waiting never starts, so music doesn't begin by surprise, for example after a call.
    public mutating func cancelPlay() {
        waitingPlay = nil
    }

    /// The warm-up with this ticket finished and handed back a running engine.
    public mutating func warmUpSucceeded(_ ticket: Ticket) -> Outcome {
        guard phase == .warming(ticket) else { return .discard }
        phase = .ready
        defer { waitingPlay = nil }
        return waitingPlay.map(Outcome.keepAndPlay) ?? .keep
    }

    /// The warm-up with this ticket failed. A waiting play is dropped (the store sees that nothing
    /// plays and stops); the next play or prepare tries again. A stale failure changes nothing.
    public mutating func warmUpFailed(_ ticket: Ticket) {
        guard phase == .warming(ticket) else { return }
        phase = .cold
        waitingPlay = nil
    }

    /// The system's audio services restarted, so every engine is invalid. Starts a warm-up with a
    /// new engine; a warm-up that is still running becomes stale, and a waiting play is dropped.
    public mutating func reset() -> Ticket {
        waitingPlay = nil
        return beginWarmUp()
    }

    // MARK: - Private

    private mutating func beginWarmUp() -> Ticket {
        ticketsIssued += 1
        let ticket = Ticket(number: ticketsIssued)
        phase = .warming(ticket)
        return ticket
    }
}
