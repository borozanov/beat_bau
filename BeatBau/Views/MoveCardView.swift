import AvatarKit
import SwiftUI

/// A big picture card for one move. A special move of another avatar shows that avatar's face
/// as a small badge in the corner (docs/ARCHITECTURE.md §4.7).
struct MoveCardView: View {
    let move: MoveInfo
    var showsLabel = true
    var emojiSize: CGFloat = Theme.emojiSize
    var labelSize: CGFloat = Theme.labelSize
    /// The avatar whose face the badge shows; `nil` for no badge.
    var badge: AvatarID?
    /// The colour the badge's avatar wears: the dancer's, so it looks as it would if chosen.
    var badgeSkin: SkinID = .sunny
    /// On the tray: a long move (F20) shows two small coupled wagons, so a child sees before
    /// tapping that it takes two counts. In the train the wagon itself shows it.
    var showsLength = false

    private static let badgeSize: CGFloat = 24
    private static let badgeInset: CGFloat = 3
    private static let badgeRimWidth: CGFloat = 2

    var body: some View {
        VStack(spacing: 0) {
            Text(verbatim: move.emoji)
                .font(.system(size: emojiSize))
            if showsLabel {
                Text(move.label)
                    .font(Theme.label(labelSize))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(move.tint, in: shape)
        .overlay {
            shape.strokeBorder(.white.opacity(0.7), lineWidth: 2)
        }
        .overlay(alignment: .topTrailing) {
            if let badge {
                AvatarPortrait(avatar: badge, skin: badgeSkin)
                    .frame(width: Self.badgeSize, height: Self.badgeSize)
                    .background(.white)
                    .clipShape(Circle())
                    .overlay {
                        Circle().strokeBorder(.white, lineWidth: Self.badgeRimWidth)
                    }
                    .padding(Self.badgeInset)
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .topLeading) {
            if showsLength, move.length.counts > 1 {
                LengthMark(counts: move.length.counts)
                    .padding(Self.badgeInset)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(move.label))
        .accessibilityValue(showsLength && move.length.counts > 1 ? Text("tray.longMove") : Text(verbatim: ""))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
    }
}

/// Small coupled wagons on a tray card, one per count a long move takes (F20). No text: it has to
/// read for children who can't read yet.
private struct LengthMark: View {
    let counts: Int

    private static let wagonWidth: CGFloat = 9
    private static let wagonHeight: CGFloat = 7
    private static let coupling: CGFloat = 2
    private static let corner: CGFloat = 2
    private static let padding: CGFloat = 3

    var body: some View {
        HStack(spacing: Self.coupling) {
            ForEach(0..<counts, id: \.self) { _ in
                RoundedRectangle(cornerRadius: Self.corner, style: .continuous)
                    .fill(Theme.ink)
                    .frame(width: Self.wagonWidth, height: Self.wagonHeight)
            }
        }
        .padding(Self.padding)
        .background(.white, in: RoundedRectangle(cornerRadius: Self.corner * 2, style: .continuous))
        .accessibilityHidden(true)
    }
}

extension View {
    /// Sizes a card or slot so it always stays a comfortable touch target.
    func cardCell() -> some View {
        frame(maxWidth: .infinity, minHeight: Theme.minTouch, maxHeight: Theme.maxCardHeight)
    }
}

/// Lays items out in rows of `columns`, every cell the same width.
struct CardGrid<Item: Identifiable, Cell: View>: View {
    let items: [Item]
    let columns: Int
    /// Space between rows; the train needs more, for its wheels and track.
    var rowSpacing: CGFloat = Theme.spacing
    /// Space between the cards in a row; a crowded tray sets them closer.
    var columnSpacing: CGFloat = Theme.spacing
    @ViewBuilder let cell: (Item) -> Cell

    var body: some View {
        VStack(spacing: rowSpacing) {
            ForEach(Array(stride(from: 0, to: items.count, by: columns)), id: \.self) { rowStart in
                HStack(spacing: columnSpacing) {
                    ForEach(items[rowStart..<min(rowStart + columns, items.count)]) { item in
                        cell(item)
                    }
                }
            }
        }
    }
}
