import AvatarKit
import BeatBauCore
import SwiftUI

/// The main screen: stage on top, then controls, the beat train and the card tray.
struct StudioView: View {
    let store: StudioStore
    let dancerStore: DancerStore
    /// What the child has won (F18): the rival button shows its best stars.
    let questBook: QuestBook
    /// Creates a fresh battle against a rival; `nil` if it can't (logged by the composition root).
    let makeBattle: @MainActor (RivalScript) -> BattleStore?

    @State private var dragState = CardDragState()
    @State private var isNowYouPresented = false
    @State private var isDancerPickerPresented = false
    @State private var isTVGuidePresented = false
    @State private var battle: BattleSession?
    /// A battle chosen in the dancer picker opens once the picker has gone.
    @State private var battleAfterPicker: RivalScript?

    /// The rival the stage's button battles: today the only one, Rex.
    private static let rival = RivalScript.dino

    private static let padding: CGFloat = 12
    private static let wideStageFraction = 0.4
    private static let singleRowMinimumWidth: CGFloat = 600
    private static let floatingCardSize: CGFloat = 92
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
            .overlay(alignment: .topLeading) { floatingCard }
            .overlay(alignment: .topLeading) { flyingCard }
        }
        .background(Theme.background.ignoresSafeArea())
        // The TV (F9) follows the screen on top: each one registers what the TV shows meanwhile.
        // The studio's registration stays under the others, so it tells the store when the TV
        // comes and goes.
        .tvStage(.studio, onAvailabilityChange: store.tvAvailabilityChanged) { tvStage }
        // A new place while the routine plays starts it again in that place's music (F22).
        .onChange(of: dancerStore.dancer.place) { _, place in
            store.changePlace(to: place)
        }
        .fullScreenCover(isPresented: $isNowYouPresented) {
            NowYouView(store: store, place: dancerStore.dancer.place)
                .tvStage(.nowYou) { TVNowYouView(store: store, dancerStore: dancerStore) }
        }
        .fullScreenCover(item: $battle) { session in
            BattleView(store: session.store, dancerStore: dancerStore)
                .tvStage(.battle) { TVBattleView(store: session.store, dancerStore: dancerStore) }
        }
        .sheet(isPresented: $isDancerPickerPresented, onDismiss: openBattleChosenInPicker) {
            DancerPickerView(dancerStore: dancerStore, onLockedAvatar: chooseBattle(toWin:))
                .tvStage(.dancerPicker) { tvStage }
        }
        .sheet(isPresented: $isTVGuidePresented) {
            TVGuideView(store: store)
                .tvStage(.tvGuide) { tvStage }
        }
        .task {
            await store.prepareAudio()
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
            rival: Self.rival,
            rivalStars: questBook.stars(for: Self.rival.rival),
            onChooseDancer: { isDancerPickerPresented = true },
            onNowYou: { isNowYouPresented = true },
            onShowTVGuide: { isTVGuidePresented = true },
            onBattle: { openBattle(Self.rival) }
        )
    }

    /// The studio stops first: one audio engine, one performance at a time.
    private func openBattle(_ rival: RivalScript) {
        store.stop()
        guard let store = makeBattle(rival) else { return }
        battle = BattleSession(store: store)
    }

    /// A locked dancer was tapped in the picker: close it, then battle the rival who gives it.
    private func chooseBattle(toWin avatar: AvatarID) {
        guard let rival = OwnedAvatars.rivals.first(where: { $0.reward == avatar }) else { return }
        battleAfterPicker = rival
        isDancerPickerPresented = false
    }

    private func openBattleChosenInPicker() {
        guard let rival = battleAfterPicker else { return }
        battleAfterPicker = nil
        openBattle(rival)
    }

    private func board(columns: Int) -> some View {
        VStack(spacing: Self.padding) {
            BeatTrainView(store: store, dancer: dancerStore.dancer, dragState: dragState, columns: columns)
            MoveTrayView(store: store, dancer: dancerStore.dancer.avatar, dragState: dragState, columns: columns)
        }
    }

    /// A tapped tray card on its way to the count it was added to.
    @ViewBuilder
    private var flyingCard: some View {
        if let flight = dragState.flight {
            FlyingCard(flight: flight, card: store.card(for: flight.move)) {
                dragState.land(flight)
            }
            .id(flight.id)
        }
    }

    /// The card under the finger while dragging.
    @ViewBuilder
    private var floatingCard: some View {
        if let session = dragState.session {
            MoveCardView(move: store.card(for: session.move), showsLabel: false, emojiSize: 44)
                .frame(width: Self.floatingCardSize, height: Self.floatingCardSize)
                .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
                .rotationEffect(.degrees(-4))
                .position(session.location)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// One open battle: the cover shows it while it is set, and a new one each time.
private struct BattleSession: Identifiable {
    let id = UUID()
    let store: BattleStore
}

/// Lifts off exactly over the tapped tray card and glides to exactly where its count shows
/// the card, matching its size, then hands over to the card in the slot (I-021). The label
/// fades as it goes, since cards ride in the train without one.
private struct FlyingCard: View {
    let flight: CardDragState.Flight
    let card: MoveInfo
    let onLand: () -> Void

    @State private var hasLanded = false

    /// Smooth, with no overshoot, so the landing matches the card in the slot without a pop.
    private static let flightAnimation = Animation.smooth(duration: 0.24)
    private static let shadowRadius: CGFloat = 6
    private static let shadowDrop: CGFloat = 4

    var body: some View {
        let frame = hasLanded ? flight.destination : flight.start
        MoveCardView(move: card, showsLabel: !hasLanded)
            .frame(width: frame.width, height: frame.height)
            .shadow(
                color: hasLanded ? .clear : Theme.raisedCardShadow,
                radius: Self.shadowRadius,
                y: Self.shadowDrop
            )
            .position(x: frame.midX, y: frame.midY)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear {
                withAnimation(Self.flightAnimation) {
                    hasLanded = true
                } completion: {
                    onLand()
                }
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
            ownership: OwnedAvatars(book: questBook)
        ),
        questBook: questBook,
        makeBattle: { rival in
            try? BattleStore(
                script: rival,
                player: PerformancePlayer(transport: transport, ticker: DisplayLinkTicker()),
                questBook: questBook,
                session: questSession,
                clock: ContinuousClock()
            )
        }
    )
}
