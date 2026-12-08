import AVFoundation
import BeatBauCore

/// Reads an `AudioSessionEvent` from one of iOS's audio notifications. Pure: it only looks at
/// the notification's name and user info. iOS-only, so its tests run on the simulator.
extension AudioSessionEvent {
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
}
