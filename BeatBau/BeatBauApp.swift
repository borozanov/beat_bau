import BeatBauCore
import os
import SwiftUI

/// Composition root: the only place where the real audio, disk and display-link
/// implementations are created and handed to the stores.
@main
struct BeatBauApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var store: StudioStore
    @State private var dancerStore: DancerStore
    @State private var splash = SplashStore(clock: ContinuousClock())

    init() {
        // `Application Support/`, or an empty folder of its own for each UI test.
        let directory = StorageDirectory.resolve(
            base: .applicationSupportDirectory,
            arguments: ProcessInfo.processInfo.arguments
        )
        let routineURL = directory.appending(path: JSONRoutineRepository.fileName)
        let dancerURL = directory.appending(path: JSONDancerRepository.fileName)
        do {
            try StorageBootstrap(routineURL: routineURL, dancerURL: dancerURL).run()
        } catch {
            Logger(subsystem: "BeatBau", category: "BeatBauApp")
                .error("Could not migrate saved files; they are left as they were: \(error)")
        }
        _store = State(initialValue: StudioStore(
            transport: AudioTransport(),
            repository: JSONRoutineRepository(fileURL: routineURL),
            ticker: DisplayLinkTicker()
        ))
        _dancerStore = State(initialValue: DancerStore(
            repository: JSONDancerRepository(fileURL: dancerURL)
        ))
    }

    var body: some Scene {
        WindowGroup {
            SplashContainer(splash: splash) {
                StudioView(store: store, dancerStore: dancerStore)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                store.stop()
            }
        }
    }
}
