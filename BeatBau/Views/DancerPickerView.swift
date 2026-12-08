import AvatarKit
import BeatBauCore
import SwiftUI

/// Who dances, and in which colour. Opened from the dancer button on the stage. Every tap
/// changes the dancer straight away and saves it, so the stage behind shows the result.
/// Pictures only: the avatar and colour names are for VoiceOver.
struct DancerPickerView: View {
    let dancerStore: DancerStore
    @Environment(\.dismiss) private var dismiss

    private static let cardMaxWidth: CGFloat = 120
    /// The cards shrink towards the minimum where the sheet is short (iPhone in landscape).
    private static let cardMinHeight: CGFloat = 100
    private static let cardMaxHeight: CGFloat = 150
    private static let swatchSize: CGFloat = Theme.minTouch
    private static let closeSize: CGFloat = 60

    /// The chosen dancer waves, so the child sees who they picked. A still pose: nothing here
    /// plays music, so there is no beat to follow.
    private static let wave = StageCue.dance(
        DanceBeat(move: .wave, beat: 0, isOffBeat: false, beatDuration: .milliseconds(600))
    )

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Spacer()
                closeButton
            }
            avatarRow
            colorRow
            Spacer(minLength: 0)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Avatars

    /// One card per avatar, shown in the colour it would wear if chosen. The cards share the
    /// width, so a fourth avatar (the dog) still fits on an iPhone.
    private var avatarRow: some View {
        HStack(spacing: Theme.spacing) {
            ForEach(dancerStore.avatars) { avatar in
                avatarCard(avatar)
            }
        }
        .frame(maxWidth: .infinity)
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
                .frame(maxWidth: Self.cardMaxWidth)
                .frame(minHeight: Self.cardMinHeight, maxHeight: Self.cardMaxHeight)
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

    private var colorRow: some View {
        HStack(spacing: Theme.spacing * 2) {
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
