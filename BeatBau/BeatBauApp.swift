import SwiftUI

/// Composition root: the only place where the real audio, disk and display-link
/// implementations are created and handed to the store.
@main
struct BeatBauApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = StudioStore(
        transport: AudioTransport(),
        repository: JSONRoutineRepository(fileURL: JSONRoutineRepository.defaultFileURL),
        ticker: DisplayLinkTicker()
    )

    var body: some Scene {
        WindowGroup {
            StudioView(store: store)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                store.stop()
            }
        }
    }
}
