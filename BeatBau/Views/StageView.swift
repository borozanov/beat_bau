import AvatarKit
import BeatBauCore
import SwiftUI

/// The stage: the dancing character, the way to choose who dances, and the way into "Jetzt du!".
struct StageView: View {
    let store: StudioStore
    let dancerStore: DancerStore
    let onChooseDancer: () -> Void
    let onNowYou: () -> Void

    private static let dancerButtonSize: CGFloat = 72

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.80, green: 0.90, blue: 1.0), Color(red: 0.96, green: 0.90, blue: 1.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            AvatarView(avatar: dancerStore.dancer.avatar, skin: dancerStore.dancer.skin, cue: store.stageCue)
                .padding(.vertical, 8)

            if let playhead = store.playhead, playhead.section == .countIn {
                Text(verbatim: "\(playhead.displayNumber)")
                    .font(.system(size: 120, weight: .black, design: .rounded))
                    .foregroundStyle(Theme.accent.opacity(0.85))
                    .id(playhead.absoluteBeat)
                    .transition(.scale(scale: 1.6).combined(with: .opacity))
                    .accessibilityIdentifier("countInNumber")
            }
        }
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: store.playhead?.absoluteBeat)
        .overlay(alignment: .topLeading) { dancerButton.padding(8) }
        .overlay(alignment: .topTrailing) { nowYouButton.padding(8) }
    }

    /// The dancer's face; opens the dancer picker.
    private var dancerButton: some View {
        let dancer = dancerStore.dancer
        return Button(action: onChooseDancer) {
            AvatarPortrait(avatar: dancer.avatar, skin: dancer.skin)
                .frame(width: Self.dancerButtonSize, height: Self.dancerButtonSize)
                .background(Color.white.opacity(0.85))
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 4) }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("dancer.choose")
        .accessibilityValue(dancerDescription)
        .accessibilityIdentifier("dancer")
    }

    /// Who dances, in which colour, for VoiceOver: for example "Girl, Pink".
    private var dancerDescription: String {
        let dancer = dancerStore.dancer
        let names = [
            dancerStore.avatars.first { $0.id == dancer.avatar }?.label,
            dancerStore.skins.first { $0.id == dancer.skin }?.label,
        ]
        return names.compactMap { name in name.map { String(localized: $0) } }.joined(separator: ", ")
    }

    private var nowYouButton: some View {
        Button(action: onNowYou) {
            VStack(spacing: 0) {
                Image(systemName: "figure.dance")
                    .font(.system(size: 30, weight: .bold))
                Text("nowYou.title")
                    .font(Theme.label(16))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .frame(minWidth: 96, minHeight: 76)
            .background(Color.orange, in: RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("nowYou")
    }
}
