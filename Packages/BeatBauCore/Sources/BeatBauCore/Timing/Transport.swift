import Foundation
import WorldKit

/// Plays the music for one performance and reports where the audible playhead is.
@MainActor
public protocol Transport: AnyObject {
    /// Sample rate of the clock that `currentFrame` is measured on.
    var sampleRate: Double { get }
    /// `true` from `start(clock:music:)` until the music ends, is stopped or the system stops it.
    /// This includes a play that waits for the audio to be ready; `currentFrame` is `nil` then.
    var isPlaying: Bool { get }
    /// Frames heard since playback started, or `nil` before the first frame is rendered.
    /// May be negative while the first frames are still travelling to the speaker.
    var currentFrame: Int64? { get }

    /// Warms up the audio hardware so the first play starts without delay. Activating the
    /// audio session and starting the engine can block, so implementations must do neither
    /// on the main thread.
    func prepare() async
    /// Plays the music from the top: the count-in and the bars `clock` asks for, in the world
    /// `music` names (D16). If the audio isn't ready yet, playback starts as soon as it is; it
    /// never waits on the main thread.
    func start(clock: BeatClock, music: WorldMusic) throws
    func stop()
}

/// Calls back once per display frame while running.
@MainActor
public protocol FrameTicker: AnyObject {
    func start(onFrame: @escaping @MainActor () -> Void)
    func stop()
}
