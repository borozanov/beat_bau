import AvatarKit
import SwiftUI

/// A big picture card for one move.
struct MoveCardView: View {
    let move: MoveInfo
    var showsLabel = true
    var emojiSize: CGFloat = Theme.emojiSize
    var labelSize: CGFloat = Theme.labelSize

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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(move.label))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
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
    @ViewBuilder let cell: (Item) -> Cell

    var body: some View {
        VStack(spacing: rowSpacing) {
            ForEach(Array(stride(from: 0, to: items.count, by: columns)), id: \.self) { rowStart in
                HStack(spacing: Theme.spacing) {
                    ForEach(items[rowStart..<min(rowStart + columns, items.count)]) { item in
                        cell(item)
                    }
                }
            }
        }
    }
}
