import AvatarKit
import BeatBauCore
import SwiftUI

/// The main screen: stage on top, then controls, the beat train and the card tray.
struct StudioView: View {
    let store: StudioStore
    let dancerStore: DancerStore

    @State private var dragState = CardDragState()
    @State private var isNowYouPresented = false
    @State private var isDancerPickerPresented = false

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
                            ControlsBar(store: store)
                        }
                        .frame(width: proxy.size.width * Self.wideStageFraction)
                        board(columns: columns)
                    }
                } else {
                    VStack(spacing: Self.padding) {
                        stage
                            .frame(minHeight: Self.minimumStageHeight)
                        ControlsBar(store: store)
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
        .fullScreenCover(isPresented: $isNowYouPresented) {
            NowYouView(store: store)
        }
        .sheet(isPresented: $isDancerPickerPresented) {
            DancerPickerView(dancerStore: dancerStore)
        }
        .task {
            await store.prepareAudio()
        }
    }

    private var stage: some View {
        StageView(
            store: store,
            dancerStore: dancerStore,
            onChooseDancer: { isDancerPickerPresented = true },
            onNowYou: { isNowYouPresented = true }
        )
    }

    private func board(columns: Int) -> some View {
        VStack(spacing: Self.padding) {
            BeatTrainView(store: store, dragState: dragState, columns: columns)
            MoveTrayView(store: store, dancer: dancerStore.dancer.avatar, dragState: dragState, columns: columns)
                .padding(.horizontal, Theme.spacing)
        }
    }

    /// A tapped tray card on its way to the count it was added to.
    @ViewBuilder
    private var flyingCard: some View {
        if let flight = dragState.flight {
            FlyingCard(flight: flight, card: store.card(for: flight.move), size: Self.floatingCardSize) {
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

/// Flies from where the finger tapped to the middle of its count, shrinking a little to
/// land, then hands over to the card in the slot.
private struct FlyingCard: View {
    let flight: CardDragState.Flight
    let card: MoveInfo
    let size: CGFloat
    let onLand: () -> Void

    @State private var hasLanded = false

    private static let flightAnimation = Animation.snappy(duration: 0.3)
    private static let landingScale = 0.8

    var body: some View {
        MoveCardView(move: card, showsLabel: false, emojiSize: 44)
            .frame(width: size, height: size)
            .scaleEffect(hasLanded ? Self.landingScale : 1)
            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            .position(hasLanded ? flight.destination : flight.start)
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
    StudioView(
        store: StudioStore(
            transport: AudioTransport(),
            repository: JSONRoutineRepository(fileURL: JSONRoutineRepository.defaultFileURL),
            ticker: DisplayLinkTicker()
        ),
        dancerStore: DancerStore(repository: JSONDancerRepository(fileURL: JSONDancerRepository.defaultFileURL))
    )
}
