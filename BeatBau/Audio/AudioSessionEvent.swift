import AVFoundation

/// Something the system did to audio, read from one of its notifications. Pure: it only
/// looks at the notification's name and user info, so every case is unit-tested.
enum AudioSessionEvent: Equatable, Sendable {
    /// A phone call, Siri, an alarm, … took the audio. The system has stopped the engine.
    case interruptionBegan
    /// The interruption is over. BeatBau never resumes by itself: music must not start by
    /// surprise after a call, so the child presses play again.
    case interruptionEnded(shouldResume: Bool)
    /// The device that was playing went away, for example headphones were unplugged.
    /// Without action the engine keeps playing, out of the loudspeaker.
    case outputDeviceLost
    /// Any other route change, for example headphones plugged in. Playback continues.
    case otherRouteChange
    /// The output format changed. The engine has stopped and must be reconnected.
    case engineConfigurationChanged
    /// The system's audio services restarted. Every engine and node object is now invalid.
    case mediaServicesReset

    /// - Returns: `nil` for a notification this type doesn't handle, or one whose
    ///   user info is missing or malformed.
    init?(name: Notification.Name, userInfo: [AnyHashable: Any]?) {
        switch name {
        case AVAudioSession.interruptionNotification:
            guard let rawType = userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: rawType)
            else { return nil }
            switch type {
            case .began:
                self = .interruptionBegan
            case .ended:
                let rawOptions = userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
                self = .interruptionEnded(shouldResume: options.contains(.shouldResume))
            @unknown default:
                return nil
            }
        case AVAudioSession.routeChangeNotification:
            guard let rawReason = userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
                  let reason = AVAudioSession.RouteChangeReason(rawValue: rawReason)
            else { return nil }
            self = reason == .oldDeviceUnavailable ? .outputDeviceLost : .otherRouteChange
        case .AVAudioEngineConfigurationChange:
            self = .engineConfigurationChanged
        case AVAudioSession.mediaServicesWereResetNotification:
            self = .mediaServicesReset
        default:
            return nil
        }
    }

    /// What `AudioTransport` does about the event.
    var response: AudioSessionResponse {
        switch self {
        case .interruptionBegan, .outputDeviceLost, .engineConfigurationChanged:
            .stopPlayback
        case .interruptionEnded, .otherRouteChange:
            .ignore
        case .mediaServicesReset:
            .rebuildEngine
        }
    }
}

/// How the transport reacts to an audio session event.
enum AudioSessionResponse: Equatable, Sendable {
    case ignore
    /// Stop the player. The store notices on its next frame and shows the play button.
    case stopPlayback
    /// Stop, and replace the engine and player before the next play.
    case rebuildEngine
}
