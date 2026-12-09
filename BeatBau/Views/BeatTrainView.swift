import AvatarKit
import BeatBauCore
import SwiftUI

/// The 8-count timeline, drawn as a train: each count is a wagon on a track that carries at most
/// one move card. An empty wagon has a dashed outline, so it reads as "a card goes here"; the
/// tray below looks like a shelf of raised cards instead (I-015).
struct BeatTrainView: View {
    let store: StudioStore
    /// Who dances: a special card of another avatar shows that avatar's badge.
    let dancer: DancerSelection
    let dragState: CardDragState
    let columns: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct Slot: Identifiable {
        let id: Int
    }

    var body: some View {
        CardGrid(items: (0..<Routine.slotCount).map(Slot.init), columns: columns, rowSpacing: Wagon.rowSpacing) { slot in
            slotView(slot.id)
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.top, Theme.spacing)
        .padding(.bottom, Wagon.bottomPadding)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .animation(.snappy(duration: 0.2), value: store.routine)
        .fullTrainShake(trigger: store.fullTrainTaps, reduceMotion: reduceMotion)
    }

    private func slotView(_ index: Int) -> some View {
        let move = store.routine.move(at: index).map(store.card(for:))
        let isLit = store.playhead?.section == .routine && store.playhead?.count == index
        let isHovered = dragState.hoveredSlot == index
        let shape = RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)

        return ZStack {
            if move == nil {
                shape.fill(Theme.emptyWagon)
                shape.strokeBorder(
                    Theme.emptyWagonOutline,
                    style: StrokeStyle(lineWidth: Wagon.outlineWidth, dash: Wagon.outlineDash)
                )
            } else {
                shape.fill(Theme.wagon)
            }
            if let move {
                // Sits inside the wagon, flat: carried, not something to pick up.
                MoveCardView(move: move, showsLabel: false, badge: move.badge(for: dancer.avatar), badgeSkin: dancer.skin)
                    .padding(Wagon.cardInset)
                    .opacity(cardOpacity(at: index))
                    .transition(.scale.combined(with: .opacity))
            }
            Text(verbatim: "\(index + 1)")
                .font(Theme.label(18))
                .foregroundStyle(Theme.ink.opacity(move == nil ? 0.45 : 0.8))
                .padding(.leading, 8)
                .padding(.top, 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .overlay {
            shape.strokeBorder(
                isLit ? Theme.highlight : (isHovered ? Theme.accent : .clear),
                lineWidth: 6
            )
        }
        .cardCell()
        .background(alignment: .bottom) { Undercarriage() }
        .scaleEffect(isLit ? 1.08 : (isHovered ? 1.05 : 1))
        .animation(.spring(response: 0.18, dampingFraction: 0.6), value: isLit)
        .animation(.snappy(duration: 0.15), value: isHovered)
        .contentShape(shape)
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(CardDragState.coordinateSpace))
        } action: { frame in
            dragState.setFrame(frame, forSlot: index)
        }
        .onTapGesture {
            store.tapSlot(index)
        }
        .modifier(SlotDrag(move: move?.id, index: index, dragState: dragState, store: store))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("slot.count \(index + 1)"))
        .accessibilityValue(spokenValue(for: move))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("slot-\(index + 1)")
    }
}

extension BeatTrainView {
    /// The card's name for VoiceOver, and whose own move it is when another dancer dances it.
    private func spokenValue(for move: MoveInfo?) -> Text {
        guard let move else { return Text(verbatim: "") }
        guard let owner = move.badge(for: dancer.avatar).flatMap(AvatarCatalog.info(for:)) else {
            return Text(move.label)
        }
        return Text("slot.otherDancersMove \(Text(move.label)) \(Text(owner.label))")
    }

    /// How far a card sits inside its wagon on every side. A tapped tray card flies to exactly
    /// that spot (I-021).
    nonisolated static let cardInset: CGFloat = 5

    /// A card being dragged away shows faintly; a card still flying here is hidden until it lands.
    private func cardOpacity(at index: Int) -> Double {
        if dragState.isFlying(toSlot: index) { return 0 }
        return dragState.isDragging(fromSlot: index) ? Self.draggedAwayOpacity : 1
    }

    private static let draggedAwayOpacity = 0.25
}

private extension View {
    /// A short side-to-side shake when a tapped card finds no free count. Nothing moves with
    /// Reduce Motion on; the soft haptic still says "no room".
    func fullTrainShake(trigger: Int, reduceMotion: Bool) -> some View {
        modifier(FullTrainShakeModifier(trigger: trigger, reduceMotion: reduceMotion))
    }
}

/// A concrete modifier rather than a generic `View` extension, so the keyframe closures don't
/// capture the generic view type (Swift 6 `SendableMetatypes` warning).
private struct FullTrainShakeModifier: ViewModifier {
    let trigger: Int
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: CGFloat.zero, trigger: trigger) { [reduceMotion] content, offset in
            content.offset(x: reduceMotion ? 0 : offset)
        } keyframes: { _ in
            KeyframeTrack {
                LinearKeyframe(-FullTrainShake.distance, duration: 0.05)
                LinearKeyframe(FullTrainShake.distance, duration: 0.08)
                LinearKeyframe(-FullTrainShake.distance / 2, duration: 0.08)
                LinearKeyframe(FullTrainShake.distance / 2, duration: 0.08)
                SpringKeyframe(0, duration: 0.15)
            }
        }
    }
}

private enum FullTrainShake {
    /// How far the train moves each way, in points.
    static let distance: CGFloat = 10
}

/// The sizes that make a count look like a wagon.
private enum Wagon {
    static let cardInset = BeatTrainView.cardInset
    static let outlineWidth: CGFloat = 3
    static let outlineDash: [CGFloat] = [9, 6]
    static let wheelRadius: CGFloat = 7
    static let wheelInset: CGFloat = 12
    static let trackHeight: CGFloat = 3
    /// How far the wheels and the track reach below the wagon.
    static let undercarriageDrop: CGFloat = 9
    /// Room between rows (and under the last one) for the wheels and the track.
    static let rowSpacing: CGFloat = Theme.spacing + undercarriageDrop
    static let bottomPadding: CGFloat = Theme.spacing + undercarriageDrop
}

/// Two wheels peeking out under the wagon, on a track that runs on under the next wagon, so a
/// row of counts reads as one train. Drawn behind the wagon, so only the lower half of each
/// wheel shows.
private struct Undercarriage: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .fill(Theme.track)
                .frame(height: Wagon.trackHeight)
                .padding(.horizontal, -Theme.spacing / 2)
            HStack {
                wheel
                Spacer(minLength: 0)
                wheel
            }
            .padding(.horizontal, Wagon.wheelInset)
            .padding(.bottom, Wagon.trackHeight)
        }
        .frame(height: Wagon.wheelRadius * 2 + Wagon.trackHeight)
        .offset(y: Wagon.undercarriageDrop)
        .accessibilityHidden(true)
    }

    private var wheel: some View {
        Circle()
            .fill(Theme.wheel)
            .frame(width: Wagon.wheelRadius * 2, height: Wagon.wheelRadius * 2)
    }
}

/// Only a filled slot can be dragged.
private struct SlotDrag: ViewModifier {
    let move: MoveID?
    let index: Int
    let dragState: CardDragState
    let store: StudioStore

    func body(content: Content) -> some View {
        if let move {
            content.cardDrag(move, from: .slot(index), dragState: dragState, store: store)
        } else {
            content
        }
    }
}
