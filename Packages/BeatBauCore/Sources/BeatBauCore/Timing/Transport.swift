import Foundation

/// Plays the music for one performance and reports where the audible playhead is.
@MainActor
public protocol Transport: AnyObject {
    /// Sample rate of the clock that `currentFrame` is measured on.
    var sampleRate: Double { get }
    /// `true` while audio is actually running.
    var isPlaying: Bool { get }
    /// Frames heard since playback started, or `nil` before the first frame is rendered.
    /// May be negative while the first frames are still travelling to the speaker.
    var currentFrame: Int64? { get }

    /// Warms up the audio hardware so the first play starts without delay. Activating the
    /// audio session can block, so implementations must not do it on the main thread.
    func prepare() async
    func start(clock: BeatClock) throws
    func stop()
}

/// Calls back once per display frame while running.
@MainActor
public protocol FrameTicker: AnyObject {
    func start(onFrame: @escaping @MainActor () -> Void)
    func stop()
}
