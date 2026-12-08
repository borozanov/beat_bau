import Testing
@testable import BeatBauCore

struct AudioSessionResponseTests {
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
