import AvatarKit
import BeatBauCore
import SwiftUI

/// The studio, the home island (F23): stage on top, then controls, the beat train and the card
/// tray. Opened from its island on the overworld; the stage's home button goes back there.
struct StudioView: View {
    let store: StudioStore
    let dancerStore: DancerStore
    /// What the child has won (F18): which world a locked dancer in the picker opens.
    let questBook: QuestBook
    /// Creates the map of a world (F21).
    let makeWorldMap: @MainActor (WorldScript) -> WorldMapStore
    /// Creates a fresh battle for a step on a world's path; `nil` if it can't (logged by the
    /// composition root).
    let makeBattle: @MainActor (WorldBattle) -> BattleStore?
    /// Creates a fresh visit to a world's Show (F24).
    let makeShow: @MainActor (ShowVisit) -> ShowStore

    @Environment(\.dismiss) private var dismiss
    @State private var dragState = CardDragState()
    @State private var isNowYouPresented = false
    @State private var isDancerPickerPresented = false
    @State private var isTVGuidePresented = false
    @State private var worldMap: MapSession?
    /// A world chosen in the dancer picker opens once the picker has gone.
    @State private var worldAfterPicker: WorldScript?

    private static let padding: CGFloat = 12
    private static let wideStageFraction = 0.4
    private static let singleRowMinimumWidth: CGFloat = 600
    private static let minimumStageHeight: CGFloat = 170

    var body: some View {
        GeometryReader { proxy in
            let isWide = proxy.size.width > proxy.size.height
            let boardWidth = isWide ? proxy.size.width * (1 - Self.wideStageFraction) : proxy.size.width
            let columns = boardWidth >= Self.singleRowMinimumWidth ? Routine.slotCount : Routine.slotCount / 2

            Group {
                if isWide {
                    HStack(spacing: Self.padding) {
                        VStack(spacing: Self.padding) {
                            stage
                            ControlsBar(store: store, place: dancerStore.dancer.place)
                        }
                        .frame(width: proxy.size.width * Self.wideStageFraction)
                        board(columns: columns)
                    }
                } else {
                    VStack(spacing: Self.padding) {
                        stage
                            .frame(minHeight: Self.minimumStageHeight)
                        ControlsBar(store: store, place: dancerStore.dancer.place)
                        board(columns: columns)
                    }
                }
            }
            .padding(Self.padding)
            .frame(width: proxy.size.width, height: proxy.size.height)
            .coordinateSpace(name: CardDragState.coordinateSpace)
            .cardDragOverlays(dragState: dragState, card: store.card(for:))
        }
        .background(Theme.background.ignoresSafeArea())
        // The TV (F9) follows the screen on top: each one registers what the TV shows meanwhile.
        // The overworld's registration, under the studio, tells the store when the TV comes and
        // goes (F23).
        .tvStage(.studio) { tvStage }
        // A new place while the routine plays starts it again in that place's music (F22).
        .onChange(of: dancerStore.dancer.place) { _, place in
            store.changePlace(to: place)
        }
        .fullScreenCover(isPresented: $isNowYouPresented) {
            NowYouView(store: store, place: dancerStore.dancer.place)
                .tvStage(.nowYou) { TVNowYouView(store: store, dancerStore: dancerStore) }
        }
        .fullScreenCover(item: $worldMap) { session in
            WorldMapView(store: session.store, dancerStore: dancerStore, makeBattle: makeBattle, makeShow: makeShow)
                .tvStage(.worldMap) { TVWorldMapView(store: session.store) }
        }
        .sheet(isPresented: $isDancerPickerPresented, onDismiss: openWorldChosenInPicker) {
            DancerPickerView(dancerStore: dancerStore, onLockedAvatar: chooseWorld(toWin:))
                .tvStage(.dancerPicker) { tvStage }
        }
        .sheet(isPresented: $isTVGuidePresented) {
            TVGuideView(store: store)
                .tvStage(.tvGuide) { tvStage }
        }
    }

    /// The studio's picture on a TV connected by AirPlay: the dancer and the eight counts.
    private var tvStage: TVStageView {
        TVStageView(store: store, dancerStore: dancerStore)
    }

    private var stage: some View {
        StageView(
            store: store,
            dancerStore: dancerStore,
            onChooseDancer: { isDancerPickerPresented = true },
            onNowYou: { isNowYouPresented = true },
            onShowTVGuide: { isTVGuidePresented = true },
            onHome: goHome
        )
    }

    /// Back to the overworld. The studio stops first: one audio engine, and the overworld is quiet.
    private func goHome() {
        store.stop()
        dismiss()
    }

    /// The studio stops first: one audio engine, one performance at a time.
    private func openWorld(_ world: WorldScript) {
        store.stop()
        worldMap = MapSession(store: makeWorldMap(world))
    }

    /// A locked dancer was tapped in the picker: close it, then open the world whose champion
    /// gives it, or the world on the way there while that one is still closed.
    private func chooseWorld(toWin avatar: AvatarID) {
        guard let world = WorldPath.alpha.world(toWin: avatar, in: questBook.progress) else { return }
        worldAfterPicker = world
        isDancerPickerPresented = false
    }

    private func openWorldChosenInPicker() {
        guard let world = worldAfterPicker else { return }
        worldAfterPicker = nil
        openWorld(world)
    }

    private func board(columns: Int) -> some View {
        VStack(spacing: Self.padding) {
            BeatTrainView(store: store, dancer: dancerStore.dancer, dragState: dragState, columns: columns)
            MoveTrayView(
                store: store,
                moves: store.trayMoves(for: dancerStore.dancer.avatar),
                dragState: dragState,
                columns: columns
            )
        }
    }
}

#Preview {
    let transport = AudioTransport()
    let questBook = QuestBook(
        repository: JSONQuestProgressRepository(fileURL: JSONQuestProgressRepository.defaultFileURL)
    )
    let questSession = QuestSession()
    StudioView(
        store: StudioStore(
            transport: transport,
            repository: JSONRoutineRepository(fileURL: JSONRoutineRepository.defaultFileURL),
            ticker: DisplayLinkTicker()
        ),
        dancerStore: DancerStore(
            repository: JSONDancerRepository(fileURL: JSONDancerRepository.defaultFileURL),
            ownership: OwnedAvatars(book: questBook),
            places: OpenPlaces(book: questBook)
        ),
        questBook: questBook,
        makeWorldMap: { world in WorldMapStore(world: world, book: questBook) },
        makeBattle: { worldBattle in
            try? BattleStore(
                script: worldBattle.script,
                goal: worldBattle.goal,
                layers: worldBattle.layers,
                player: PerformancePlayer(transport: transport, ticker: DisplayLinkTicker()),
                questBook: questBook,
                session: questSession,
                clock: ContinuousClock()
            )
        },
        makeShow: { visit in
            ShowStore(
                visit: visit,
                player: PerformancePlayer(transport: transport, ticker: DisplayLinkTicker()),
                questBook: questBook
            )
        }
    )
}
