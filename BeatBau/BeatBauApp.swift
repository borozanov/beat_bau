import SwiftUI

/// Composition root: the only place where the real audio, disk and display-link
/// implementations are created and handed to the stores.
@main
struct BeatBauApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = StudioStore(
        transport: AudioTransport(),
        repository: JSONRoutineRepository(fileURL: JSONRoutineRepository.defaultFileURL),
        ticker: DisplayLinkTicker()
    )
    @State private var dancerStore = DancerStore(
        repository: JSONDancerRepository(fileURL: JSONDancerRepository.defaultFileURL)
    )

    var body: some Scene {
        WindowGroup {
            StudioView(store: store, dancerStore: dancerStore)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                store.stop()
            }
        }
    }
}
