import AVFoundation
import Testing
@testable import BeatBau

struct AudioSessionEventTests {
    private static func interruption(type: AVAudioSession.InterruptionType?, options: AVAudioSession.InterruptionOptions? = nil) -> AudioSessionEvent? {
        var userInfo: [AnyHashable: Any] = [:]
        if let type { userInfo[AVAudioSessionInterruptionTypeKey] = type.rawValue }
        if let options { userInfo[AVAudioSessionInterruptionOptionKey] = options.rawValue }
        return AudioSessionEvent(name: AVAudioSession.interruptionNotification, userInfo: userInfo)
    }

    private static func routeChange(reason: AVAudioSession.RouteChangeReason) -> AudioSessionEvent? {
        AudioSessionEvent(
            name: AVAudioSession.routeChangeNotification,
            userInfo: [AVAudioSessionRouteChangeReasonKey: reason.rawValue]
        )
    }

    // MARK: - Reading notifications

    @Test func test_init_whenInterruptionBegins_isInterruptionBegan() {
        // Arrange / Act
        let event = Self.interruption(type: .began)

        // Assert
        #expect(event == .interruptionBegan)
    }

    @Test func test_init_whenInterruptionEndsWithShouldResume_saysSo() {
        // Arrange / Act
        let event = Self.interruption(type: .ended, options: .shouldResume)

        // Assert
        #expect(event == .interruptionEnded(shouldResume: true))
    }

    @Test func test_init_whenInterruptionEndsWithoutOptions_doesNotResume() {
        // Arrange / Act
        let event = Self.interruption(type: .ended)

        // Assert
        #expect(event == .interruptionEnded(shouldResume: false))
    }

    @Test func test_init_whenInterruptionHasNoType_isNil() {
        // Arrange / Act
        let event = Self.interruption(type: nil)

        // Assert
        #expect(event == nil)
    }

    @Test func test_init_whenHeadphonesAreUnplugged_isOutputDeviceLost() {
        // Arrange / Act
        let event = Self.routeChange(reason: .oldDeviceUnavailable)

        // Assert
        #expect(event == .outputDeviceLost)
    }

    @Test func test_init_whenHeadphonesArePluggedIn_isOtherRouteChange() {
        // Arrange / Act
        let event = Self.routeChange(reason: .newDeviceAvailable)

        // Assert
        #expect(event == .otherRouteChange)
    }

    @Test func test_init_whenRouteChangeReasonIsMissing_isNil() {
        // Arrange / Act
        let event = AudioSessionEvent(name: AVAudioSession.routeChangeNotification, userInfo: [:])

        // Assert
        #expect(event == nil)
    }

    @Test func test_init_whenEngineConfigurationChanges_isEngineConfigurationChanged() {
        // Arrange / Act
        let event = AudioSessionEvent(name: .AVAudioEngineConfigurationChange, userInfo: nil)

        // Assert
        #expect(event == .engineConfigurationChanged)
    }

    @Test func test_init_whenMediaServicesWereReset_isMediaServicesReset() {
        // Arrange / Act
        let event = AudioSessionEvent(name: AVAudioSession.mediaServicesWereResetNotification, userInfo: nil)

        // Assert
        #expect(event == .mediaServicesReset)
    }

    @Test func test_init_whenNotificationIsUnrelated_isNil() {
        // Arrange / Act
        let event = AudioSessionEvent(name: Notification.Name("SomethingElse"), userInfo: nil)

        // Assert
        #expect(event == nil)
    }

    // MARK: - What the transport does about each event

    @Test(arguments: [
        (AudioSessionEvent.interruptionBegan, AudioSessionResponse.stopPlayback),
        (.interruptionEnded(shouldResume: true), .prepareAgain),
        (.interruptionEnded(shouldResume: false), .prepareAgain),
        (.outputDeviceLost, .stopPlayback),
        (.otherRouteChange, .ignore),
        (.engineConfigurationChanged, .stopAndPrepareAgain),
        (.mediaServicesReset, .rebuildEngine),
    ])
    func test_response_forEachEvent_matchesPolicy(event: AudioSessionEvent, expected: AudioSessionResponse) {
        // Arrange / Act
        let response = event.response

        // Assert
        #expect(response == expected)
    }
}
