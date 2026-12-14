import AvatarKit
import BeatBauCore
import SwiftUI

/// The 8-count timeline, drawn as a train: each count is a wagon on a track that carries at most
/// one move card. An empty wagon has a dashed outline, so it reads as "a card goes here"; the
/// tray below looks like a shelf of raised cards instead (I-015). A long card (F20) is one wagon
/// over its pair of counts (`TrainLayout`).
struct BeatTrainView: View {
    let store: StudioStore
    /// Who dances: a special card of another avatar shows that avatar's badge.
    let dancer: DancerSelection
    let dragState: CardDragState
    let columns: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let rows = TrainLayout.rows(for: store.routine, columns: columns)
        Grid(horizontalSpacing: Theme.spacing, verticalSpacing: Wagon.rowSpacing) {
            ForEach(rows.indices, id: \.self) { row in
                GridRow {
                    ForEach(rows[row]) { wagon in
                        wagonView(wagon)
                            .gridCellColumns(wagon.counts.count)
                    }
                }
            }
        }
        .padding(.horizontal, Theme.spacing)
        .padding(.top, Theme.spacing)
        .padding(.bottom, Wagon.bottomPadding)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .animation(.snappy(duration: 0.2), value: store.routine)
        .fullTrainShake(trigger: store.fullTrainTaps, reduceMotion: reduceMotion)
    }

    private func wagonView(_ wagon: TrainLayout.Wagon) -> some View {
        let first = wagon.counts.lowerBound
        let move = wagon.move.map(store.card(for:))
        let isLit = store.litCounts == wagon.counts
        return WagonSlot(
            number: first + 1,
            card: move,
            span: wagon.counts.count,
            litCountInMove: isLit ? store.countInLitMove : nil,
            badge: move?.badge(for: dancer.avatar),
            badgeSkin: dancer.skin,
            isLit: isLit,
            isHovered: hoveredCounts?.overlaps(wagon.counts) == true,
            cardOpacity: cardOpacity(at: first)
        )
        .contentShape(WagonSlot.shape)
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(CardDragState.coordinateSpace))
        } action: { frame in
            register(frame, for: wagon.counts)
        }
        .onTapGesture {
            store.tapSlot(first)
        }
        .modifier(SlotDrag(move: move?.id, index: first, dragState: dragState, store: store))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenCounts(wagon.counts))
        .accessibilityValue(spokenValue(for: move))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("slot-\(first + 1)")
    }
}

extension BeatTrainView {
    /// The counts a dragged card would land on: its pair for a long card, so the whole pair lifts.
    private var hoveredCounts: Range<Int>? {
        guard let session = dragState.session else { return nil }
        return store.dropTarget(for: session.move, hovering: dragState.hoveredSlot)
    }

    /// Each count gets its part of the wagon's frame, so dragging over either half of a long wagon
    /// finds its count. The halves leave out the gap a grid column would have between them.
    private func register(_ frame: CGRect, for counts: Range<Int>) {
        let span = CGFloat(counts.count)
        let width = (frame.width - Theme.spacing * (span - 1)) / span
        for (offset, count) in counts.enumerated() {
            let x = frame.minX + CGFloat(offset) * (width + Theme.spacing)
            dragState.setFrame(CGRect(x: x, y: frame.minY, width: width, height: frame.height), forSlot: count)
        }
    }

    /// "Count 3", or "Counts 1 and 2" for a long wagon.
    private func spokenCounts(_ counts: Range<Int>) -> Text {
        guard counts.count > 1 else { return Text("slot.count \(counts.lowerBound + 1)") }
        return Text("slot.countPair \(counts.lowerBound + 1) \(counts.upperBound)")
    }

    /// The card's name for VoiceOver, and whose own move it is when another dancer dances it.
    private func spokenValue(for move: MoveInfo?) -> Text {
        guard let move else { return Text(verbatim: "") }
        guard let owner = move.badge(for: dancer.avatar).flatMap(AvatarCatalog.info(for:)) else {
            return Text(move.label)
        }
        return Text("slot.otherDancersMove \(Text(move.label)) \(Text(owner.label))")
    }

    /// A card being dragged away shows faintly; a card still flying here is hidden until it lands.
    private func cardOpacity(at index: Int) -> Double {
        if dragState.isFlying(toSlot: index) { return 0 }
        return dragState.isDragging(fromSlot: index) ? Self.draggedAwayOpacity : 1
    }

    private static let draggedAwayOpacity = 0.25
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
