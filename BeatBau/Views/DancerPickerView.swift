import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// Who dances, in which colour, and where: the place, a backdrop with its world's sound (F22).
/// Opened from the dancer button on the stage. Every tap changes the dancer straight away and
/// saves it, so the stage behind shows the result. Pictures only: the avatar, colour and place
/// names are for VoiceOver. A dancer still to be won (F18)
/// shows calmly, grey and faint, with its rival's face; a tap on it offers the battle, never a
/// purchase. In a world's Show (F24) it picks who dances there: no places (the world is the
/// place), and a dancer still to be won stays as it is.
struct DancerPickerView: View {
    let dancerStore: DancerStore
    /// A tap on a dancer the child hasn't won yet.
    let onLockedAvatar: (AvatarID) -> Void
    /// The row of places; a Show leaves it out.
    var showsPlaces = true
    @Environment(\.dismiss) private var dismiss
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let edgePadding: CGFloat = 20
    /// Cards are smaller where the sheet is short (iPhone in landscape).
    private static let cardHeight: CGFloat = 140
    private static let compactCardHeight: CGFloat = 100
    private static let cardAspectRatio: CGFloat = 0.75
    /// Bigger than the 60 pt minimum: young children aim less precisely, and the colour itself
    /// fills most of the target.
    private static let swatchSize: CGFloat = 72
    private static let swatchInset: CGFloat = 6
    private static let selectedSwatchInset: CGFloat = 3
    private static let selectionLineWidth: CGFloat = 5
    /// Spaced so that, on an iPhone in portrait, the fifth colour peeks in at the edge.
    private static let swatchSpacing: CGFloat = 12
    private static let closeSize: CGFloat = 60
    /// A dancer still to be won shows grey and faint.
    private static let lockedOpacity = 0.4
    /// The face of the rival who gives a locked dancer.
    private static let rivalFaceSize: CGFloat = 34
    /// A place is a small picture of its backdrop, shaped like the stage.
    private static let placeHeight: CGFloat = 72
    private static let compactPlaceHeight: CGFloat = 60
    private static let placeAspectRatio: CGFloat = 1.45

    /// The chosen dancer waves, so the child sees who they picked. A still pose: nothing here
    /// plays music, so there is no beat to follow.
    private static let wave = StageCue.dance(
        DanceBeat(move: .wave, beat: 0, isOffBeat: false, beatDuration: StudioStore.beatDuration)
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
            if showsPlaces {
                placeRow
            }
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
            // The hop and the pop reach past the row; don't cut them off.
            .scrollClipDisabled()
            .contentMargins(.horizontal, Self.edgePadding, for: .scrollContent)
            .onAppear {
                proxy.scrollTo(selection, anchor: .center)
            }
        }
    }

    private func avatarCard(_ avatar: AvatarInfo) -> some View {
        let isSelected = dancerStore.dancer.avatar == avatar.id
        let isOwned = dancerStore.isOwned(avatar.id)
        let preview = dancerStore.selection(as: avatar.id)
        // The champion who gives a dancer still to be won: its face on the card, its name read out.
        let champion = isOwned ? nil : OwnedAvatars.rivals.first { $0.reward == avatar.id }
        let shape = RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
        return Button {
            if isOwned {
                dancerStore.setAvatar(avatar.id)
            } else {
                onLockedAvatar(avatar.id)
            }
        } label: {
            AvatarView(avatar: preview.avatar, skin: preview.skin, cue: isSelected ? Self.wave : .idle)
                // Still to be won: grey, faint, so it is plainly not one to pick yet.
                .grayscale(isOwned ? 0 : 1)
                .opacity(isOwned ? 1 : Self.lockedOpacity)
                .overlay(alignment: .bottomTrailing) {
                    if let champion {
                        AvatarPortrait(avatar: champion.avatar, skin: champion.wornSkin)
                            .frame(width: Self.rivalFaceSize, height: Self.rivalFaceSize)
                            .background(.white)
                            .clipShape(Circle())
                            .overlay { Circle().strokeBorder(Theme.highlight, lineWidth: 3) }
                    }
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 4)
                .frame(width: cardHeight * Self.cardAspectRatio, height: cardHeight)
                .background(isSelected ? Color.white : Theme.panel, in: shape)
                .overlay {
                    shape.strokeBorder(isSelected ? Theme.accent : .white.opacity(0.7), lineWidth: isSelected ? 5 : 2)
                }
                .contentShape(shape)
                .pickedBounce(isPicked: isSelected, style: .hop, reduceMotion: reduceMotion)
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.15), value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected) { _, isNowSelected in isNowSelected }
        .accessibilityLabel(Text(avatar.label))
        .accessibilityValue(champion.map { Text(ChampionLabels(rival: $0.rival).winFrom) } ?? Text(verbatim: ""))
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
                        .padding(isSelected ? Self.selectedSwatchInset : Self.swatchInset)
                        .overlay {
                            Circle().strokeBorder(Theme.accent, lineWidth: isSelected ? Self.selectionLineWidth : 0)
                        }
                        .frame(width: Self.swatchSize, height: Self.swatchSize)
                        .contentShape(Circle())
                        .pickedBounce(isPicked: isSelected, style: .pop, reduceMotion: reduceMotion)
                }
                .buttonStyle(.plain)
                .animation(.snappy(duration: 0.15), value: isSelected)
                .sensoryFeedback(.selection, trigger: isSelected) { _, isNowSelected in isNowSelected }
                .accessibilityLabel(Text(skin.label))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("color-\(skin.id.rawValue)")
                .id(skin.id)
            }
        }
    }

    // MARK: - Places

    /// Where the studio dances: the studio and each world's place, as small pictures of their
    /// backdrops, awake and still (nothing here plays music). Scrolls like the other rows.
    private var placeRow: some View {
        pickerRow(selection: dancerStore.dancer.place, spacing: Theme.spacing) {
            ForEach(dancerStore.places) { place in
                placeCard(place)
                    .id(place.id)
            }
        }
    }

    private var placeHeight: CGFloat {
        verticalSizeClass == .compact ? Self.compactPlaceHeight : Self.placeHeight
    }

    private func placeCard(_ place: WorldInfo) -> some View {
        let isSelected = dancerStore.dancer.place == place.id
        let shape = RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)
        return Button {
            dancerStore.setPlace(place.id)
        } label: {
            BackdropView(world: place.id, cue: .still)
                .frame(width: placeHeight * Self.placeAspectRatio, height: placeHeight)
                .clipShape(shape)
                .overlay {
                    shape.strokeBorder(isSelected ? Theme.accent : .white.opacity(0.7), lineWidth: isSelected ? 5 : 2)
                }
                .contentShape(shape)
                .pickedBounce(isPicked: isSelected, style: .pop, reduceMotion: reduceMotion)
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.15), value: isSelected)
        .sensoryFeedback(.selection, trigger: isSelected) { _, isNowSelected in isNowSelected }
        .accessibilityLabel(Text(place.label))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("place-\(place.id.rawValue)")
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

// MARK: - Picked feedback

/// A short, playful move when something is picked: the dancer's card hops, a colour pops.
/// Runs once each time `isPicked` turns true, never on appear and never when it turns false.
/// With Reduce Motion on there is no movement; the selection frame still shows the choice.
private enum PickedBounceStyle {
    /// Up, a squash on landing, settle.
    case hop
    /// Grow a little, then settle.
    case pop

    /// How high the item jumps, in points (negative is up).
    var lift: CGFloat {
        switch self {
        case .hop: -18
        case .pop: 0
        }
    }

    /// How the item's size changes after the pick.
    var scale: PickedBounceScale {
        switch self {
        case .hop:
            // Normal size in the air, a squash on landing, then settle.
            PickedBounceScale(first: .init(scale: 1, duration: 0.3), second: .init(scale: 0.94, duration: 0.08))
        case .pop:
            // Grow a little, then back to normal.
            PickedBounceScale(first: .init(scale: 1.18, duration: 0.12), second: .init(scale: 1, duration: 0.3))
        }
    }
}

/// Two scale keyframes, then a bouncy settle back to normal size.
private struct PickedBounceScale {
    struct Step {
        let scale: CGFloat
        let duration: TimeInterval
    }

    let first: Step
    let second: Step
    static let settleDuration: TimeInterval = 0.2
}

private struct PickedBounceValues {
    var lift: CGFloat = 0
    var scale: CGFloat = 1
}

private extension View {
    func pickedBounce(isPicked: Bool, style: PickedBounceStyle, reduceMotion: Bool) -> some View {
        modifier(PickedBounceModifier(isPicked: isPicked, style: style, reduceMotion: reduceMotion))
    }
}

/// A concrete modifier rather than a generic `View` extension, so the keyframe closures don't
/// capture the generic view type (Swift 6 `SendableMetatypes` warning).
private struct PickedBounceModifier: ViewModifier {
    let isPicked: Bool
    let style: PickedBounceStyle
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        let scale = style.scale
        let lift = style.lift
        let isMoving = isPicked && !reduceMotion
        return content.keyframeAnimator(initialValue: PickedBounceValues(), trigger: isPicked) { content, values in
            content
                .scaleEffect(isMoving ? values.scale : 1, anchor: .bottom)
                .offset(y: isMoving ? values.lift : 0)
        } keyframes: { _ in
            KeyframeTrack(\.lift) {
                SpringKeyframe(lift, duration: 0.16, spring: .snappy)
                SpringKeyframe(0, duration: 0.3, spring: .bouncy)
            }
            KeyframeTrack(\.scale) {
                SpringKeyframe(scale.first.scale, duration: scale.first.duration, spring: .snappy)
                SpringKeyframe(scale.second.scale, duration: scale.second.duration, spring: .snappy)
                SpringKeyframe(1, duration: PickedBounceScale.settleDuration, spring: .bouncy)
            }
        }
    }
}
