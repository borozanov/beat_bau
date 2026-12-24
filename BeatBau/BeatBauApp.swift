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
    @State private var questBook: QuestBook
    @State private var overworld: OverworldStore
    @State private var splash = SplashStore(clock: ContinuousClock())
    /// A fresh battle each time a step on a world's path opens (F18, F21).
    private let makeBattle: @MainActor (WorldBattle) -> BattleStore?
    /// A world's map, reading the shared quest book (F21).
    private let makeWorldMap: @MainActor (WorldScript) -> WorldMapStore
    /// A fresh visit each time a world's Show opens (F24).
    private let makeShow: @MainActor (ShowVisit) -> ShowStore

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        let logger = Logger(subsystem: "BeatBau", category: "BeatBauApp")
        // `Application Support/`, or an empty folder of its own for each UI test.
        let directory = StorageDirectory.resolve(base: .applicationSupportDirectory, arguments: arguments)
        let routineURL = directory.appending(path: JSONRoutineRepository.fileName)
        let dancerURL = directory.appending(path: JSONDancerRepository.fileName)
        let questURL = directory.appending(path: JSONQuestProgressRepository.fileName)
        do {
            try StorageBootstrap(routineURL: routineURL, dancerURL: dancerURL, questURL: questURL).run()
        } catch {
            logger.error("Could not migrate saved files; they are left as they were: \(error)")
        }
        // One audio engine for the whole app: the studio and every battle play through it, one
        // performance at a time (the studio stops before a battle opens, and when the child goes
        // home to the overworld).
        let transport = AudioTransport()
        _store = State(initialValue: StudioStore(
            transport: transport,
            repository: JSONRoutineRepository(fileURL: routineURL),
            ticker: DisplayLinkTicker()
        ))
        // One quest book for the whole app: the battle records wins in it (F18), and the dancer
        // picker's ownership and places read it, so a champion unlocks and the next world opens the
        // moment it is beaten (F21).
        let questBook = QuestBook(repository: JSONQuestProgressRepository(fileURL: questURL))
        // UI tests can't win Groove: `-questSeed penguin` counts Rex and the penguin as beaten, in a
        // test's own folder only.
        for rival in QuestSeed.rivals(in: arguments) {
            questBook.recordWin(rival, stars: Stars.fewest)
        }
        _questBook = State(initialValue: questBook)
        // The first screen (F23): the islands read the same book, so a champion beaten shows there.
        _overworld = State(initialValue: OverworldStore(book: questBook))
        _dancerStore = State(initialValue: DancerStore(
            repository: JSONDancerRepository(fileURL: dancerURL),
            ownership: OwnedAvatars(book: questBook),
            places: OpenPlaces(book: questBook)
        ))
        // What this launch remembers and the next forgets: the first battle shows Rex's intro (F18).
        let questSession = QuestSession()
        makeWorldMap = { world in
            WorldMapStore(world: world, book: questBook)
        }
        makeBattle = { worldBattle in
            do {
                return try BattleStore(
                    script: worldBattle.script,
                    goal: worldBattle.goal,
                    player: PerformancePlayer(transport: transport, ticker: DisplayLinkTicker()),
                    questBook: questBook,
                    session: questSession,
                    clock: ContinuousClock()
                )
            } catch {
                logger.error("Could not open the battle against \(worldBattle.script.rival.rawValue): \(error)")
                return nil
            }
        }
        // The Show plays through the same audio engine, one performance at a time, and records its
        // first dance in the same quest book.
        makeShow = { visit in
            ShowStore(
                visit: visit,
                player: PerformancePlayer(transport: transport, ticker: DisplayLinkTicker()),
                questBook: questBook
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            SplashContainer(splash: splash) {
                OverworldView(
                    store: overworld,
                    dancerStore: dancerStore,
                    makeWorldMap: makeWorldMap,
                    makeBattle: makeBattle,
                    makeShow: makeShow,
                    onTVAvailabilityChange: store.tvAvailabilityChanged
                ) {
                    StudioView(
                        store: store,
                        dancerStore: dancerStore,
                        questBook: questBook,
                        makeWorldMap: makeWorldMap,
                        makeBattle: makeBattle,
                        makeShow: makeShow
                    )
                }
                // The audio engine warms up under the splash, on the first screen, so the studio or
                // the first battle starts on time.
                .task {
                    await store.prepareAudio()
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                store.stop()
            } else if questBook.restoreIfNeeded() {
                // The saved wins couldn't be read at launch and are back (I-046). They aren't new,
                // so the overworld shows them as they are, without its path growing.
                overworld.show()
            }
        }
    }
}
