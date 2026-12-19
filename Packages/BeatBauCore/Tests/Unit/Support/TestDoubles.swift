import AvatarKit
import Foundation
import WorldKit
@testable import BeatBauCore

struct StubError: Error {}

/// Transport whose clock is set by the test and which records how it was driven.
@MainActor
final class TransportDouble: Transport {
    let sampleRate = 44_100.0
    var isPlaying = false
    var currentFrame: Int64?
    var startError: (any Error)?

    private(set) var startedClocks: [BeatClock] = []
    /// The world each start asked for, in order.
    private(set) var startedMusic: [WorldMusic] = []
    private(set) var stopCount = 0
    private(set) var prepareCount = 0

    func prepare() async {
        prepareCount += 1
    }

    func start(clock: BeatClock, music: WorldMusic) throws {
        if let startError { throw startError }
        startedClocks.append(clock)
        startedMusic.append(music)
        isPlaying = true
        currentFrame = 0
    }

    func stop() {
        stopCount += 1
        isPlaying = false
        currentFrame = nil
    }
}

/// Ticker that only records whether it is running; tests call `store.tick()` themselves.
@MainActor
final class TickerDouble: FrameTicker {
    private(set) var isRunning = false

    func start(onFrame: @escaping @MainActor () -> Void) {
        isRunning = true
    }

    func stop() {
        isRunning = false
    }
}

/// In-memory repository that returns a canned routine and records every save.
final class RepositoryDouble: RoutineRepository {
    var stored: Routine?
    var loadError: (any Error)?
    var saveError: (any Error)?
    private(set) var saved: [Routine] = []

    init(stored: Routine? = nil) {
        self.stored = stored
    }

    func load() throws -> Routine? {
        if let loadError { throw loadError }
        return stored
    }

    func save(_ routine: Routine) throws {
        if let saveError { throw saveError }
        saved.append(routine)
    }
}

/// In-memory dancer repository that returns a canned dancer and records every save.
final class DancerRepositoryDouble: DancerRepository {
    var stored: DancerSelection?
    var loadError: (any Error)?
    var saveError: (any Error)?
    private(set) var saved: [DancerSelection] = []

    func load() throws -> DancerSelection? {
        if let loadError { throw loadError }
        return stored
    }

    func save(_ dancer: DancerSelection) throws {
        if let saveError { throw saveError }
        saved.append(dancer)
    }
}

/// In-memory quest progress repository that returns canned progress and records every save.
final class QuestProgressRepositoryDouble: QuestProgressRepository {
    var stored: QuestProgress?
    var loadError: (any Error)?
    var saveError: (any Error)?
    private(set) var saved: [QuestProgress] = []

    func load() throws -> QuestProgress? {
        if let loadError { throw loadError }
        return stored
    }

    func save(_ progress: QuestProgress) throws {
        if let saveError { throw saveError }
        saved.append(progress)
    }
}

/// Ownership the test sets: by default every avatar this version knows is owned.
@MainActor
final class OwnershipDouble: AvatarOwnership {
    var owned: Set<AvatarID>

    init(owned: Set<AvatarID> = Set(AvatarCatalog.all.map(\.id))) {
        self.owned = owned
    }

    func owns(_ avatar: AvatarID) -> Bool {
        owned.contains(avatar)
    }
}

/// Places the test opens: by default every place this version knows is open.
@MainActor
final class PlaceAccessDouble: PlaceAccess {
    var open: Set<WorldID>

    init(open: Set<WorldID> = Set(WorldCatalog.all.map(\.id))) {
        self.open = open
    }

    func isOpen(_ place: WorldID) -> Bool {
        open.contains(place)
    }
}

/// A clock that never really waits: `sleep` moves its time to the deadline at once and records
/// how long it was asked to wait, or throws `sleepError`.
final class ClockDouble: Clock, @unchecked Sendable {
    struct Instant: InstantProtocol {
        var offset: Duration

        func advanced(by duration: Duration) -> Instant {
            Instant(offset: offset + duration)
        }

        func duration(to other: Instant) -> Duration {
            other.offset - offset
        }

        static func < (lhs: Instant, rhs: Instant) -> Bool {
            lhs.offset < rhs.offset
        }
    }

    private(set) var now = Instant(offset: .zero)
    let minimumResolution = Duration.zero
    var sleepError: (any Error)?
    private(set) var sleeps: [Duration] = []

    func sleep(until deadline: Instant, tolerance: Duration?) async throws {
        if let sleepError { throw sleepError }
        sleeps.append(now.duration(to: deadline))
        now = deadline
    }
}
