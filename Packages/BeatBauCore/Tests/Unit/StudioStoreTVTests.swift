import AvatarKit
import Testing
import WorldKit
@testable import BeatBauCore

/// Whether a TV shows the app's own picture (F9), as the screens report it and the TV button
/// shows it.
@MainActor
struct StudioStoreTVTests {
    private let transport = TransportDouble()
    private let ticker = TickerDouble()
    private let repository = RepositoryDouble()

    private func makeStore() -> StudioStore {
        StudioStore(transport: transport, repository: repository, ticker: ticker)
    }

    @Test func test_isTVConnected_atStart_isFalse() {
        // Arrange
        let store = makeStore()

        // Act
        let isConnected = store.isTVConnected

        // Assert
        #expect(isConnected == false)
    }

    @Test func test_tvAvailabilityChanged_whenAvailable_connects() {
        // Arrange
        let store = makeStore()

        // Act
        store.tvAvailabilityChanged(true)

        // Assert
        #expect(store.isTVConnected)
    }

    @Test func test_tvAvailabilityChanged_whenGone_disconnects() {
        // Arrange
        let store = makeStore()
        store.tvAvailabilityChanged(true)

        // Act
        store.tvAvailabilityChanged(false)

        // Assert
        #expect(store.isTVConnected == false)
    }

    /// Mirroring turned off and straight on again: the latest report wins, so the button ends up lit.
    @Test func test_tvAvailabilityChanged_whenReportedFalseThenTrue_staysConnected() {
        // Arrange
        let store = makeStore()
        store.tvAvailabilityChanged(true)

        // Act
        store.tvAvailabilityChanged(false)
        store.tvAvailabilityChanged(true)

        // Assert
        #expect(store.isTVConnected)
    }

    @Test func test_tvAvailabilityChanged_whenGoneMidRoutine_keepsPlaying() {
        // Arrange
        let store = makeStore()
        store.drop(.jump, from: .tray, onSlot: 0)
        store.tvAvailabilityChanged(true)
        store.play(in: .studio)

        // Act
        store.tvAvailabilityChanged(false)

        // Assert
        #expect(store.isPlaying)
    }
}
