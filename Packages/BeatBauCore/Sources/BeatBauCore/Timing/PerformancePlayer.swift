import Foundation
import Observation
import os
import WorldKit

/// How a performance ended by itself.
public enum PerformanceEnd: Equatable, Sendable {
    /// The music played to the end.
    case finished
    /// The audio stopped underneath it: a call, Siri, a lost output device (docs/ARCHITECTURE.md §7).
    case interrupted
}

/// Plays one performance on the audio clock: the 5-6-7-8 count-in, then the 8-count bar as
/// often as asked. Every display frame it reads the frame being heard and turns it into the
/// playhead, so everything that must line up with the music derives from one clock.
///
/// The studio plays the child's routine with it, and the battle (F18) plays the rival's phrase and
/// the child's answer with its own. Both get the same transport from the composition root: there
/// is one audio engine, and only one performance plays at a time.
@MainActor
@Observable
public final class PerformancePlayer {
    /// Today's music. A tempo must give a whole number of frames per beat at 44.1 kHz.
    nonisolated public static let tempoBPM = 90.0
    nonisolated public static let beatDuration = Duration.seconds(60 / tempoBPM)
    /// A performance starts with the 5-6-7-8 count-in, so the child can get ready. Only a replay
    /// the child asked for (the battle's watch again, F18) starts at once.
    nonisolated public static let countsIn = true

    /// The musical position that is audible right now; `nil` while stopped.
    public private(set) var playhead: PlayheadPosition?
    public private(set) var isPlaying = false

    @ObservationIgnored private let transport: any Transport
    @ObservationIgnored private let ticker: any FrameTicker
    @ObservationIgnored private var activeClock: BeatClock?
    @ObservationIgnored private var onEnd: (@MainActor (PerformanceEnd) -> Void)?
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "PerformancePlayer")

    public init(transport: any Transport, ticker: any FrameTicker) {
        self.transport = transport
        self.ticker = ticker
    }

    /// The clock of the performance that is playing, so taps can be judged against its beats
    /// (Groove, F18); `nil` while stopped.
    public var clock: BeatClock? {
        activeClock
    }

    /// The sample rate the frames are measured on.
    public var sampleRate: Double {
        transport.sampleRate
    }

    /// The position one beat after the playhead, or `nil` when stopped or on the last beat.
    public var upcomingPosition: PlayheadPosition? {
        position(beatsAhead: 1)
    }

    /// The position `beats` beats after the playhead, or `nil` when stopped or past the last beat.
    public func position(beatsAhead beats: Int) -> PlayheadPosition? {
        guard let playhead, let activeClock else { return nil }
        return activeClock.position(atBeat: playhead.absoluteBeat + beats)
    }

    /// Warms up the audio, so the first play starts without delay.
    public func prepare() async {
        await transport.prepare()
    }

    /// Plays from the top, stopping a performance that is playing first. `onEnd` hears when this
    /// performance ends by itself (`stop()` and the next `play` don't call it). If the transport
    /// can't start, it throws and nothing plays.
    /// - Parameters:
    ///   - repeats: how often the bar is danced, at least once.
    ///   - countsIn: whether the 5-6-7-8 count-in comes first; without it, count 1 is heard at once.
    ///   - music: the world the performance sounds like (D16); the studio's beat unless a caller
    ///     plays in another place.
    public func play(
        repeats: Int,
        countsIn: Bool = PerformancePlayer.countsIn,
        music: WorldMusic = .studio,
        onEnd: (@MainActor (PerformanceEnd) -> Void)? = nil
    ) throws {
        stop()
        let clock = BeatClock(
            sampleRate: transport.sampleRate,
            tempoBPM: Self.tempoBPM,
            hasCountIn: countsIn,
            repeats: repeats
        )
        try transport.start(clock: clock, music: music)
        activeClock = clock
        self.onEnd = onEnd
        isPlaying = true
        ticker.start { [weak self] in
            self?.tick()
        }
    }

    /// Stops the performance. It doesn't count as an end: `onEnd` isn't called.
    public func stop() {
        guard isPlaying else { return }
        ticker.stop()
        transport.stop()
        activeClock = nil
        onEnd = nil
        isPlaying = false
        playhead = nil
    }

    /// Reads the audio clock and moves the playhead to match what is being heard.
    public func tick() {
        guard let activeClock else { return }
        guard transport.isPlaying else {
            logger.notice("Audio stopped underneath us (interruption or route change); stopping playback.")
            end(.interrupted)
            return
        }
        guard let frame = transport.currentFrame else { return }
        switch activeClock.playhead(atFrame: frame) {
        case .waiting:
            break
        case let .active(position):
            if playhead != position {
                playhead = position
            }
        case .finished:
            end(.finished)
        }
    }

    /// The frame being heard right now, on the clock of the performance that is playing, to judge
    /// a tap against the beat (Groove, F18). The transport has already taken off the output
    /// latency. `nil` while stopped and before the first frame is heard.
    public func heardBeatFrame() -> Int64? {
        guard activeClock != nil else { return nil }
        return transport.currentFrame
    }

    // MARK: - Private

    /// Stops first, so `onEnd` sees the player stopped and may start the next performance.
    private func end(_ reason: PerformanceEnd) {
        let onEnd = self.onEnd
        stop()
        onEnd?(reason)
    }
}
