import AvatarKit
import BeatBauCore
import SwiftUI

/// Who dances, and in which colour. Opened from the dancer button on the stage. Every tap
/// changes the dancer straight away and saves it, so the stage behind shows the result.
/// Pictures only: the avatar and colour names are for VoiceOver.
struct DancerPickerView: View {
    let dancerStore: DancerStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    private static let edgePadding: CGFloat = 20
    /// Cards are smaller where the sheet is short (iPhone in landscape).
    private static let cardHeight: CGFloat = 140
    private static let compactCardHeight: CGFloat = 100
    private static let cardAspectRatio: CGFloat = 0.75
    private static let swatchSize: CGFloat = Theme.minTouch
    /// Close enough that, on an iPhone in portrait, the last colour peeks in at the edge.
    private static let swatchSpacing: CGFloat = Theme.spacing
    private static let closeSize: CGFloat = 60

    /// The chosen dancer waves, so the child sees who they picked. A still pose: nothing here
    /// plays music, so there is no beat to follow.
    private static let wave = StageCue.dance(
        DanceBeat(move: .wave, beat: 0, isOffBeat: false, beatDuration: .milliseconds(600))
    )

    var body: some View {
        VStack(spacing: Self.edgePadding) {
            HStack {
                Spacer()
                closeButton
            }
            .padding(.horizontal, Self.edgePadding)
            avatarRow
            colorRow
            Spacer(minLength: 0)
        }
        .padding(.vertical, Self.edgePadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Avatars

    /// One card per avatar, shown in the colour it would wear if chosen. The row scrolls
    /// sideways, so it has room for more avatars; the next card peeks in at the edge.
    private var avatarRow: some View {
        pickerRow(selection: dancerStore.dancer.avatar, spacing: Theme.spacing) {
            ForEach(dancerStore.avatars) { avatar in
                avatarCard(avatar)
                    .id(avatar.id)
            }
        }
    }

    private var cardHeight: CGFloat {
        verticalSizeClass == .compact ? Self.compactCardHeight : Self.cardHeight
    }

    /// A sideways scrolling row that snaps to whole items and opens with the chosen one in view.
    /// A plain `HStack`, not a lazy one: the rows are short, and every item stays reachable for
    /// VoiceOver and the UI tests.
    private func pickerRow<ID: Hashable, Content: View>(
        selection: ID,
        spacing: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let items = content()
        return ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: spacing) {
                    items
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.horizontal, Self.edgePadding, for: .scrollContent)
            .onAppear {
                proxy.scrollTo(selection, anchor: .center)
            }
        }
    }

    private func avatarCard(_ avatar: AvatarInfo) -> some View {
        let isSelected = dancerStore.dancer.avatar == avatar.id
        let preview = dancerStore.selection(as: avatar.id)
        let shape = RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
        return Button {
            dancerStore.setAvatar(avatar.id)
        } label: {
            AvatarView(avatar: preview.avatar, skin: preview.skin, cue: isSelected ? Self.wave : .idle)
                .padding(.vertical, 10)
                .padding(.horizontal, 4)
                .frame(width: cardHeight * Self.cardAspectRatio, height: cardHeight)
                .background(isSelected ? Color.white : Theme.panel, in: shape)
                .overlay {
                    shape.strokeBorder(isSelected ? Theme.accent : .white.opacity(0.7), lineWidth: isSelected ? 5 : 2)
                }
                .contentShape(shape)
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.15), value: isSelected)
        .accessibilityLabel(Text(avatar.label))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("avatar-\(avatar.id.rawValue)")
    }

    // MARK: - Colours

    /// The current avatar's colours. Scrolls sideways like the avatars, so more colours fit.
    private var colorRow: some View {
        pickerRow(selection: dancerStore.dancer.skin, spacing: Self.swatchSpacing) {
            ForEach(dancerStore.skins) { skin in
                let isSelected = dancerStore.dancer.skin == skin.id
                Button {
                    dancerStore.setSkin(skin.id)
                } label: {
                    Circle()
                        .fill(skin.swatch)
                        .padding(isSelected ? 4 : 10)
                        .overlay { Circle().strokeBorder(Theme.accent, lineWidth: isSelected ? 5 : 0) }
                        .frame(width: Self.swatchSize, height: Self.swatchSize)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .animation(.snappy(duration: 0.15), value: isSelected)
                .accessibilityLabel(Text(skin.label))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("color-\(skin.id.rawValue)")
                .id(skin.id)
            }
        }
    }

    // MARK: - Close

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 26, weight: .heavy))
                .foregroundStyle(Theme.ink)
                .frame(width: Self.closeSize, height: Self.closeSize)
                .background(Theme.emptySlot, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("control.close")
        .accessibilityIdentifier("dancerPickerClose")
    }
}
