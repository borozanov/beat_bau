import AVFoundation
import BeatBauCore
import os
import WorldKit

enum AudioTransportError: Error {
    case formatUnavailable
    case bufferAllocationFailed
    /// The system reported that the session could not be activated, without an error.
    case sessionNotActivated
    /// Play reached the player while a warm-up owned the engine. `AudioWarmUp` only lets a play
    /// start on a running engine, so this means the transport broke that rule.
    case engineNotReady
}

/// Plays the generated music through `AVAudioEngine`.
///
/// The count-in and one bar are rendered once into PCM buffers and queued back to back on a
/// player node, so every beat starts on an exact sample. A bar is rendered once for each world's
/// music (`WorldSound`, D16) and kept, so switching places doesn't render it again. `currentFrame` is read from the
/// player's own sample clock, which makes the audio the single source of time for the UI.
///
/// Getting the audio ready (activating the session, building the engine's output, starting it)
/// can wait for the audio server, so it never runs on the main thread (I-014, I-022). The
/// transport hands its engine to a background warm-up and doesn't touch it until the warm-up
/// hands it back. `AudioWarmUp` decides when a warm-up starts, what a play does meanwhile and
/// which result counts.
///
/// It also reacts to what the system does to audio (`AudioSessionEvent`): interruptions and a
/// lost output device stop playback, and a media services reset replaces the engine. Stopping
/// is enough for the store, which sees `isPlaying` turn false on its next frame.
@MainActor
final class AudioTransport: Transport {
    let sampleRate = 44_100.0

    private struct Buffers {
        let countIn: AVAudioPCMBuffer
        let bar: AVAudioPCMBuffer
    }

    /// What a bar's samples depend on: the tempo and the world's music.
    private struct BarKey: Hashable {
        let framesPerBeat: Int64
        let music: WorldMusic
    }

    /// The engine and its player. Both are `Sendable` in the iOS 27 SDK, so a warm-up can own
    /// them off the main actor; the transport and a warm-up never use them at the same time.
    private struct Graph: Sendable {
        let engine: AVAudioEngine
        let player: AVAudioPlayerNode
    }

    /// `nil` while a warm-up owns the engine, and before the first warm-up finished.
    private var graph: Graph?
    private var warmUp = AudioWarmUp()
    /// The engine whose configuration changes concern us. Changes from an engine the transport
    /// has let go (after a media services reset) are ignored.
    private var currentEngine: ObjectIdentifier?
    private let session = AVAudioSession.sharedInstance()
    private let logger = Logger(subsystem: "BeatBau", category: "AudioTransport")
    private var format: AVAudioFormat?
    /// The count-in clicks for each tempo; they sound the same in every world.
    private var countIns: [Int64: AVAudioPCMBuffer] = [:]
    private var bars: [BarKey: AVAudioPCMBuffer] = [:]
    /// The music of the latest play, so a play that waits for the warm-up starts with it.
    private var music = WorldMusic.studio
    private var observers: NotificationObservers?

    init() {
        observers = observeSystemAudio()
    }

    /// Also `true` while a play waits for the warm-up; `currentFrame` is `nil` then.
    var isPlaying: Bool {
        warmUp.isWaitingToPlay || isGraphPlaying
    }

    var currentFrame: Int64? {
        guard isGraphPlaying,
              let player = graph?.player,
              let renderTime = player.lastRenderTime,
              renderTime.isSampleTimeValid,
              renderTime.isHostTimeValid,
              let playerTime = player.playerTime(forNodeTime: renderTime)
        else { return nil }
        // The render time is only refreshed once per audio buffer, so advance it by the
        // host time that has passed since, then step back by the time the sound needs
        // to reach the speaker.
        let now = AVAudioTime.seconds(forHostTime: mach_absolute_time())
        let sinceRender = now - AVAudioTime.seconds(forHostTime: renderTime.hostTime)
        let heardOffset = sinceRender - session.outputLatency
        let frame = Double(playerTime.sampleTime) + heardOffset * playerTime.sampleRate
        return Int64(frame.rounded(.down))
    }

    func prepare() async {
        guard let ticket = warmUp.prepare(engineRunning: isEngineRunning) else { return }
        await runWarmUp(ticket)
    }

    func start(clock: BeatClock, music: WorldMusic) throws {
        // Render the music first, so a play that waits for the warm-up can't fail later on this.
        _ = try buffers(for: clock, music: music)
        self.music = music
        switch warmUp.play(clock, engineRunning: isEngineRunning) {
        case let .playNow(clock):
            try schedule(clock)
        case .waitForWarmUp:
            logger.notice("Audio is still warming up; play starts as soon as it is ready.")
        case let .warmUp(ticket):
            // Logged so device tests can spot a play that had to wait for the audio.
            logger.notice("Audio wasn't ready; warming up in the background, then play starts.")
            warmUpInBackground(ticket)
        }
    }

    func stop() {
        warmUp.cancelPlay()
        graph?.player.stop()
    }

    // MARK: - System audio events

    func handle(_ event: AudioSessionEvent) {
        logger.notice("Audio session event: \(String(describing: event))")
        switch event.response {
        case .ignore:
            break
        case .stopPlayback:
            stop()
        case .prepareAgain:
            prepareInBackground()
        case .stopAndPrepareAgain:
            stop()
            prepareInBackground()
        case .rebuildEngine:
            stop()
            if let invalid = graph.take() {
                Self.discard(invalid)
            }
            warmUpInBackground(warmUp.reset())
        }
    }

    private func prepareInBackground() {
        guard let ticket = warmUp.prepare(engineRunning: isEngineRunning) else { return }
        warmUpInBackground(ticket)
    }

    private func warmUpInBackground(_ ticket: AudioWarmUp.Ticket) {
        Task { await runWarmUp(ticket) }
    }

    private func observeSystemAudio() -> NotificationObservers {
        NotificationObservers(
            names: [
                AVAudioSession.interruptionNotification,
                AVAudioSession.routeChangeNotification,
                AVAudioSession.mediaServicesWereResetNotification,
                .AVAudioEngineConfigurationChange,
            ]
        ) { [weak self] notification in
            guard let event = AudioSessionEvent(name: notification.name, userInfo: notification.userInfo) else { return }
            let sender = (notification.object as AnyObject?).map(ObjectIdentifier.init)
            MainActor.assumeIsolated {
                guard let self else { return }
                // An old engine's configuration change (from before a rebuild) is not ours.
                if event == .engineConfigurationChanged, sender != self.currentEngine { return }
                self.handle(event)
            }
        }
    }

    // MARK: - Warming up

    /// Hands the engine (if there is one) to a background warm-up and takes it back when it is
    /// done. Until then `graph` is `nil`, so nothing on the main actor touches the engine.
    private func runWarmUp(_ ticket: AudioWarmUp.Ticket) async {
        do {
            let warmed = try await Self.warmUp(graph.take(), sampleRate: sampleRate)
            accept(warmed, from: ticket)
        } catch {
            logger.error("Could not warm up audio: \(error)")
            warmUp.warmUpFailed(ticket)
        }
    }

    private func accept(_ warmed: Graph, from ticket: AudioWarmUp.Ticket) {
        switch warmUp.warmUpSucceeded(ticket) {
        case .discard:
            logger.notice("A warm-up finished after the engine was replaced; letting its engine go.")
            Self.discard(warmed)
        case .keep:
            install(warmed)
        case let .keepAndPlay(clock):
            install(warmed)
            do {
                try schedule(clock)
            } catch {
                // Nothing plays, so the store sees `isPlaying` turn false on its next frame and stops.
                logger.error("Could not start the play that waited for the audio: \(error)")
            }
        }
    }

    private func install(_ warmed: Graph) {
        graph = warmed
        currentEngine = ObjectIdentifier(warmed.engine)
    }

    /// Activates the session, then builds the engine's output, connects the player and starts the
    /// engine. Every step can wait for the audio server (for seconds when it stalls, I-022), so
    /// all of it runs off the main actor. Builds a new engine when there is none: at launch, after
    /// a media services reset or after a failed warm-up. If the warm-up fails, the engine is let
    /// go here, off the main actor too.
    @concurrent
    private nonisolated static func warmUp(_ existing: consuming Graph?, sampleRate: Double) async throws -> Graph {
        try await activateSession()
        let graph = (consume existing) ?? Graph(engine: AVAudioEngine(), player: AVAudioPlayerNode())
        let format = try makeFormat(sampleRate: sampleRate)
        if graph.player.engine == nil {
            graph.engine.attach(graph.player)
        }
        if !graph.engine.isRunning {
            // Connecting on every start also restores the graph after a configuration change.
            // `mainMixerNode` creates the output and asks the audio server for its format.
            graph.engine.connect(graph.player, to: graph.engine.mainMixerNode, format: format)
            graph.engine.prepare()
            try graph.engine.start()
        }
        return graph
    }

    /// Sets the category and activates the session. Activation blocks while the system routes
    /// audio (longer with Bluetooth, or when other audio has to stop): with the asynchronous API
    /// on iOS 27, on the warm-up's background thread before that.
    @concurrent
    private nonisolated static func activateSession() async throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default)
        if #available(iOS 27.0, *) {
            guard try await session.activate(options: []) else {
                throw AudioTransportError.sessionNotActivated
            }
        } else {
            try session.setActive(true)
        }
    }

    /// Stops an engine the transport no longer uses and lets it go in the background: tearing
    /// down its output waits for the audio server too (the abort in I-022 came from there). The
    /// task normally holds the last reference, so the engine is released off the main actor.
    private nonisolated static func discard(_ graph: Graph) {
        Task.detached(priority: .utility) {
            graph.player.stop()
            graph.engine.stop()
        }
    }

    // MARK: - Playing

    private var isEngineRunning: Bool {
        graph?.engine.isRunning ?? false
    }

    private var isGraphPlaying: Bool {
        guard let graph else { return false }
        return graph.engine.isRunning && graph.player.isPlaying
    }

    /// Queues the count-in and the bars on the player and starts it, on a running engine.
    private func schedule(_ clock: BeatClock) throws {
        guard let player = graph?.player else {
            throw AudioTransportError.engineNotReady
        }
        let buffers = try buffers(for: clock, music: music)
        player.stop()
        if clock.countInBeats > 0 {
            player.scheduleBuffer(buffers.countIn, at: nil, options: [], completionHandler: nil)
        }
        for _ in 0..<clock.repeats {
            player.scheduleBuffer(buffers.bar, at: nil, options: [], completionHandler: nil)
        }
        player.play()
    }

    private func playbackFormat() throws -> AVAudioFormat {
        if let format { return format }
        let format = try Self.makeFormat(sampleRate: sampleRate)
        self.format = format
        return format
    }

    private nonisolated static func makeFormat(sampleRate: Double) throws -> AVAudioFormat {
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            throw AudioTransportError.formatUnavailable
        }
        return format
    }

    /// The count-in and the bar for a clock's tempo and a world's music, rendered the first time
    /// they are needed and kept.
    private func buffers(for clock: BeatClock, music: WorldMusic) throws -> Buffers {
        let format = try playbackFormat()
        let framesPerBeat = Int(clock.framesPerBeat)
        let countIn = try countIns[clock.framesPerBeat] ?? makeBuffer(
            WorldSound.countIn(sampleRate: sampleRate, framesPerBeat: framesPerBeat, beats: BeatClock.countInBeatCount),
            format: format
        )
        countIns[clock.framesPerBeat] = countIn
        let key = BarKey(framesPerBeat: clock.framesPerBeat, music: music)
        let bar = try bars[key] ?? makeBuffer(
            WorldSound.bar(for: music, sampleRate: sampleRate, framesPerBeat: framesPerBeat, counts: BeatClock.countsPerBar),
            format: format
        )
        bars[key] = bar
        return Buffers(countIn: countIn, bar: bar)
    }

    private func makeBuffer(_ samples: [Float], format: AVAudioFormat) throws -> AVAudioPCMBuffer {
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)),
              let channel = buffer.floatChannelData?[0]
        else {
            throw AudioTransportError.bufferAllocationFailed
        }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        for (index, sample) in samples.enumerated() {
            channel[index] = sample
        }
        return buffer
    }
}

/// Keeps block-based notification observers alive and removes them when released.
/// Callbacks arrive on the main queue.
private final class NotificationObservers {
    private let tokens: [any NSObjectProtocol]

    init(names: [Notification.Name], handler: @escaping @Sendable (Notification) -> Void) {
        tokens = names.map { name in
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main, using: handler)
        }
    }

    deinit {
        tokens.forEach(NotificationCenter.default.removeObserver)
    }
}
