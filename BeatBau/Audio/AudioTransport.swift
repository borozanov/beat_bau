import AVFoundation
import BeatBauCore
import os

enum AudioTransportError: Error {
    case formatUnavailable
    case bufferAllocationFailed
    /// The system reported that the session could not be activated, without an error.
    case sessionNotActivated
}

/// Plays the generated music through `AVAudioEngine`.
///
/// The count-in and one bar are rendered once into PCM buffers and queued back to back on a
/// player node, so every beat starts on an exact sample. `currentFrame` is read from the
/// player's own sample clock, which makes the audio the single source of time for the UI.
///
/// It also reacts to what the system does to audio (`AudioSessionEvent`): interruptions and a
/// lost output device stop playback, and a media services reset replaces the engine. Stopping
/// is enough for the store, which sees `isPlaying` turn false on its next frame.
@MainActor
final class AudioTransport: Transport {
    let sampleRate = 44_100.0

    private struct Buffers {
        let framesPerBeat: Int64
        let countIn: AVAudioPCMBuffer
        let bar: AVAudioPCMBuffer
    }

    /// Replaced after a media services reset, when the old objects stop working.
    private var engine = AVAudioEngine()
    private var player = AVAudioPlayerNode()
    private var isPlayerAttached = false
    private let session = AVAudioSession.sharedInstance()
    private let logger = Logger(subsystem: "BeatBau", category: "AudioTransport")
    private var format: AVAudioFormat?
    private var buffers: Buffers?
    private var observers: NotificationObservers?

    init() {
        observers = observeSystemAudio()
    }

    var isPlaying: Bool {
        engine.isRunning && player.isPlaying
    }

    var currentFrame: Int64? {
        guard isPlaying,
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
        do {
            try await Self.activateSession()
            try startEngineIfNeeded()
        } catch {
            logger.error("Could not warm up audio: \(error)")
        }
    }

    func start(clock: BeatClock) throws {
        let buffers = try buffers(for: clock)
        if !engine.isRunning {
            // Normally `prepare()` has already done this in the background. This only happens if
            // play is tapped before that finished; it is logged so device tests can spot it.
            logger.notice("Audio wasn't ready yet; activating the session on the main thread.")
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        }
        try startEngineIfNeeded()
        player.stop()
        if clock.countInBeats > 0 {
            player.scheduleBuffer(buffers.countIn, at: nil, options: [], completionHandler: nil)
        }
        for _ in 0..<clock.repeats {
            player.scheduleBuffer(buffers.bar, at: nil, options: [], completionHandler: nil)
        }
        player.play()
    }

    func stop() {
        player.stop()
    }

    // MARK: - System audio events

    func handle(_ event: AudioSessionEvent) {
        logger.notice("Audio session event: \(String(describing: event))")
        switch event.response {
        case .ignore:
            break
        case .stopPlayback:
            player.stop()
        case .prepareAgain:
            prepareInBackground()
        case .stopAndPrepareAgain:
            player.stop()
            prepareInBackground()
        case .rebuildEngine:
            player.stop()
            engine.stop()
            engine = AVAudioEngine()
            player = AVAudioPlayerNode()
            isPlayerAttached = false
            prepareInBackground()
        }
    }

    private func prepareInBackground() {
        Task { await prepare() }
    }

    /// Sets the category and activates the session. Activation blocks while the system routes
    /// audio (longer with Bluetooth, or when other audio has to stop), so it runs off the main
    /// actor: with the asynchronous API on iOS 27, on a background thread before that.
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
                if event == .engineConfigurationChanged, sender != ObjectIdentifier(self.engine) { return }
                self.handle(event)
            }
        }
    }

    // MARK: - Private

    private func startEngineIfNeeded() throws {
        let format = try playbackFormat()
        if !isPlayerAttached {
            engine.attach(player)
            isPlayerAttached = true
        }
        guard !engine.isRunning else { return }
        // The session is already active here (see `prepare()` and `start(clock:)`), so starting
        // the engine doesn't activate it implicitly on the main thread.
        // Connecting on every start also restores the graph after a configuration change.
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.prepare()
        try engine.start()
    }

    private func playbackFormat() throws -> AVAudioFormat {
        if let format { return format }
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            throw AudioTransportError.formatUnavailable
        }
        self.format = format
        return format
    }

    private func buffers(for clock: BeatClock) throws -> Buffers {
        if let buffers, buffers.framesPerBeat == clock.framesPerBeat { return buffers }
        let format = try playbackFormat()
        let synth = SoundSynth(sampleRate: sampleRate)
        let framesPerBeat = Int(clock.framesPerBeat)
        let rendered = Buffers(
            framesPerBeat: clock.framesPerBeat,
            countIn: try makeBuffer(
                synth.countIn(framesPerBeat: framesPerBeat, beats: BeatClock.countInBeatCount),
                format: format
            ),
            bar: try makeBuffer(
                synth.bar(framesPerBeat: framesPerBeat, counts: BeatClock.countsPerBar),
                format: format
            )
        )
        buffers = rendered
        return rendered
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
