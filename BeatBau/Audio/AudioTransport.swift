import AVFoundation
import os

enum AudioTransportError: Error {
    case formatUnavailable
    case bufferAllocationFailed
}

/// Plays the generated music through `AVAudioEngine`.
///
/// The count-in and one bar are rendered once into PCM buffers and queued back to back on a
/// player node, so every beat starts on an exact sample. `currentFrame` is read from the
/// player's own sample clock, which makes the audio the single source of time for the UI.
@MainActor
final class AudioTransport: Transport {
    let sampleRate = 44_100.0

    private struct Buffers {
        let framesPerBeat: Int64
        let countIn: AVAudioPCMBuffer
        let bar: AVAudioPCMBuffer
    }

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let session = AVAudioSession.sharedInstance()
    private let logger = Logger(subsystem: "BeatBau", category: "AudioTransport")
    private var format: AVAudioFormat?
    private var buffers: Buffers?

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

    func prepare() {
        do {
            try startEngineIfNeeded()
        } catch {
            logger.error("Could not warm up audio: \(error)")
        }
    }

    func start(clock: BeatClock) throws {
        let buffers = try buffers(for: clock)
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

    // MARK: - Private

    private func startEngineIfNeeded() throws {
        let format = try connectedFormat()
        guard !engine.isRunning else { return }
        try session.setCategory(.playback, mode: .default)
        try session.setActive(true)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        engine.prepare()
        try engine.start()
    }

    private func connectedFormat() throws -> AVAudioFormat {
        if let format { return format }
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
            throw AudioTransportError.formatUnavailable
        }
        engine.attach(player)
        self.format = format
        return format
    }

    private func buffers(for clock: BeatClock) throws -> Buffers {
        if let buffers, buffers.framesPerBeat == clock.framesPerBeat { return buffers }
        let format = try connectedFormat()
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
