import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// A world's Show (F24): its practice field, beside the path, opened from its stone on the map.
/// The stage in the world's whole backdrop (D20), with the child's own dancer; ▶ under it once a
/// card is on the train; then the studio's train and a tray of the world's cards. Nothing is
/// judged. The first dance danced to its end gives the stone its tick: sparkles over the stage,
/// and VoiceOver says it is done. The X goes back to the map. The dancer's face opens the
/// picker, without places (the world is the place); a dancer still to be won stays as it is. A TV
/// on AirPlay shows `TVShowView` meanwhile.
struct ShowView: View {
    let store: ShowStore
    let dancerStore: DancerStore

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var dragState = CardDragState()
    @State private var isDancerPickerPresented = false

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
                            DanceButton(store: store)
                        }
                        .frame(width: proxy.size.width * Self.wideStageFraction)
                        board(columns: columns)
                    }
                } else {
                    VStack(spacing: Self.padding) {
                        stage
                            .frame(minHeight: Self.minimumStageHeight)
                        DanceButton(store: store)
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
        .onDisappear(perform: store.stop)
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                store.stop()
            }
        }
        .onChange(of: store.isDanced) { _, isDanced in
            if isDanced {
                AccessibilityNotification.Announcement(String(localized: "level.done")).post()
            }
        }
        .sheet(isPresented: $isDancerPickerPresented) {
            DancerPickerView(dancerStore: dancerStore, onLockedAvatar: { _ in }, showsPlaces: false)
                // The TV keeps the Show while the picker is open, as the studio's does.
                .tvStage(.dancerPicker) { TVShowView(store: store, dancerStore: dancerStore) }
        }
    }

    private var stage: some View {
        ShowStage(store: store, dancer: dancerStore.dancer)
            .overlay(alignment: .topLeading) { closeButton.padding(8) }
            .overlay(alignment: .topTrailing) {
                DancerButton(dancerStore: dancerStore, action: { isDancerPickerPresented = true }, identifier: "showDancer")
                    .padding(8)
            }
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 26, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.minTouch, height: Theme.minTouch)
                .background(Theme.emptySlot, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("control.close")
        .accessibilityIdentifier("showClose")
    }

    private func board(columns: Int) -> some View {
        VStack(spacing: Self.padding) {
            BeatTrainView(store: store, dancer: dancerStore.dancer, dragState: dragState, columns: columns)
            MoveTrayView(store: store, moves: store.trayMoves, dragState: dragState, columns: columns)
        }
    }
}

/// The Show's stage: the world's whole backdrop, with the child's dancer dancing the train; the
/// count-in over it, and sparkles the moment the first dance is done. Also the TV's picture of
/// the Show, larger (`TVShowView`). With Reduce Motion the sparkles only fade.
struct ShowStage: View {
    let store: ShowStore
    let dancer: DancerSelection
    /// The 5-6-7-8 over the stage; the TV draws it bigger.
    var countInSize: CGFloat = 120
    var sparkleSize: CGFloat = 140

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            BackdropView(world: store.world, cue: store.sceneCue)
                .clipShape(RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))

            // The dancer's face above names who dances, as on the studio's stage.
            AvatarView(avatar: dancer.avatar, skin: dancer.skin, cue: store.stageCue)
                .padding(.vertical, 8)
                .accessibilityHidden(true)

            if let playhead = store.playhead, playhead.section == .countIn {
                Text(verbatim: "\(playhead.displayNumber)")
                    .font(.system(size: countInSize, weight: .black, design: .rounded))
                    .minimumScaleFactor(0.3)
                    .foregroundStyle(Theme.accent.opacity(0.85))
                    .id(playhead.absoluteBeat)
                    .transition(.scale(scale: 1.6).combined(with: .opacity))
                    .accessibilityIdentifier("countInNumber")
            }

            // Once, when the first dance is done: the stone's tick.
            SparkleBurst(trigger: store.isDanced ? 1 : 0, reduceMotion: reduceMotion, size: sparkleSize)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: store.playhead?.absoluteBeat)
    }
}

/// ▶ under the stage: it shows once a card is on the train, and while the dancer dances it stops
/// the dance. The row keeps its height, so the train doesn't jump when ▶ appears.
private struct DanceButton: View {
    let store: ShowStore

    private static let size: CGFloat = 76

    var body: some View {
        let isPlaying = store.isPlaying
        Button(action: store.toggleDance) {
            Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: Self.size, height: Self.size)
                .background(isPlaying ? Color.red : Color.green, in: Circle())
                .overlay { Circle().strokeBorder(.white.opacity(0.8), lineWidth: 3) }
        }
        .buttonStyle(.plain)
        .opacity(store.canDance ? 1 : 0)
        .disabled(!store.canDance)
        .accessibilityHidden(!store.canDance)
        .animation(.snappy(duration: 0.2), value: store.canDance)
        .accessibilityLabel(isPlaying ? "control.stop" : "show.play")
        .accessibilityIdentifier("showPlay")
        .frame(maxWidth: .infinity)
        .frame(height: Self.size)
    }
}
