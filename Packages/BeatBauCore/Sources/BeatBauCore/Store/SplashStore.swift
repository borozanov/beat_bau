import Foundation
import Observation
import os

/// The launch splash (F10): Bau and the app's name, shown for at least `minimumDuration` while
/// the studio gets ready underneath (the audio session is prepared by then), then gone for the
/// rest of the session. The clock is injected, so tests don't wait.
@MainActor
@Observable
public final class SplashStore {
    public static let minimumDuration = Duration.seconds(3)

    public private(set) var isShowing = true

    @ObservationIgnored private let clock: any Clock<Duration>
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "SplashStore")

    public init(clock: any Clock<Duration>) {
        self.clock = clock
    }

    /// Waits out the minimum time, then hides the splash. If the wait ends early (the task is
    /// cancelled), the splash still goes, so the studio is never stuck behind it. Once hidden,
    /// it stays hidden.
    public func run() async {
        guard isShowing else { return }
        do {
            try await clock.sleep(for: Self.minimumDuration)
        } catch {
            logger.notice("The splash wait ended early, hiding it now: \(error)")
        }
        isShowing = false
    }
}
