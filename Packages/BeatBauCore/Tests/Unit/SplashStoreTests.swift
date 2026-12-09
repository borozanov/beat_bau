import Testing
@testable import BeatBauCore

@MainActor
struct SplashStoreTests {
    private let clock = ClockDouble()

    @Test func test_init_whenCreated_showsSplash() {
        // Act
        let store = SplashStore(clock: clock)

        // Assert
        #expect(store.isShowing)
    }

    @Test func test_run_whenWaitIsOver_hidesSplash() async {
        // Arrange
        let store = SplashStore(clock: clock)

        // Act
        await store.run()

        // Assert
        #expect(!store.isShowing)
    }

    @Test func test_run_whenStarted_waitsThreeSeconds() async {
        // Arrange
        let store = SplashStore(clock: clock)

        // Act
        await store.run()

        // Assert
        #expect(clock.sleeps == [.seconds(3)])
    }

    @Test func test_run_whenWaitIsCancelled_stillHidesSplash() async {
        // Arrange
        clock.sleepError = CancellationError()
        let store = SplashStore(clock: clock)

        // Act
        await store.run()

        // Assert
        #expect(!store.isShowing)
    }

    @Test func test_run_whenAlreadyHidden_doesNotWaitAgain() async {
        // Arrange
        let store = SplashStore(clock: clock)
        await store.run()

        // Act
        await store.run()

        // Assert
        #expect(clock.sleeps == [.seconds(3)])
    }
}
