import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// The stage: the dancing character, the way to choose who dances, the way into "Jetzt du!",
/// the way home to the overworld (F23), and (iOS 27 and later) how to put it on the TV (F9).
struct StageView: View {
    let store: StudioStore
    let dancerStore: DancerStore
    let onChooseDancer: () -> Void
    let onNowYou: () -> Void
    let onShowTVGuide: () -> Void
    let onHome: () -> Void

    private static let homeButtonSize: CGFloat = 72
    private static let homeSymbolSize: CGFloat = 30
    private static let tvSymbolSize: CGFloat = 26

    var body: some View {
        ZStack {
            BackdropView(world: dancerStore.dancer.place, cue: store.sceneCue)
                .clipShape(RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))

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
        .overlay(alignment: .topLeading) {
            DancerButton(dancerStore: dancerStore, action: onChooseDancer).padding(8)
        }
        .overlay(alignment: .topTrailing) { nowYouButton.padding(8) }
        .overlay(alignment: .bottomTrailing) { tvButton.padding(8) }
        .overlay(alignment: .bottomLeading) { homeButton.padding(8) }
    }

    /// Back to the overworld, the map of islands (F23). It took the place of the champion's face:
    /// the worlds and their stars are on the overworld now.
    private var homeButton: some View {
        Button(action: onHome) {
            Image(systemName: "map.fill")
                .font(.system(size: Self.homeSymbolSize, weight: .bold))
                .foregroundStyle(Theme.accent)
                .frame(width: Self.homeButtonSize, height: Self.homeButtonSize)
                .background(Color.white.opacity(0.85), in: Circle())
                .overlay { Circle().strokeBorder(Theme.highlight, lineWidth: 4) }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("control.home")
        .accessibilityIdentifier("home")
    }

    /// Shows how to put the stage on the TV; lit while it's there. Only where the TV can show
    /// the app's own picture (iOS 27 and later); before that the TV just mirrors the phone.
    @ViewBuilder
    private var tvButton: some View {
        if #available(iOS 27.0, *) {
            let isConnected = store.isTVConnected
            Button(action: onShowTVGuide) {
                Image(systemName: isConnected ? "tv.fill" : "tv")
                    .font(.system(size: Self.tvSymbolSize, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: Theme.minTouch, height: Theme.minTouch)
                    .background(isConnected ? Theme.highlight : Color.white.opacity(0.85), in: Circle())
                    .overlay { Circle().strokeBorder(.white, lineWidth: 3) }
            }
            .buttonStyle(.plain)
            .animation(.snappy(duration: 0.2), value: isConnected)
            .accessibilityLabel(isConnected ? "tv.showing" : "tv.show")
            .accessibilityIdentifier("tv")
        }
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

/// The dancer's face; opens the dancer picker. On the studio's stage, and on a world's Show (F24).
struct DancerButton: View {
    let dancerStore: DancerStore
    let action: () -> Void
    /// The UI tests' name for it.
    var identifier = "dancer"

    private static let size: CGFloat = 72

    var body: some View {
        let dancer = dancerStore.dancer
        Button(action: action) {
            AvatarPortrait(avatar: dancer.avatar, skin: dancer.skin)
                .frame(width: Self.size, height: Self.size)
                .background(Color.white.opacity(0.85))
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.white, lineWidth: 4) }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("dancer.choose")
        .accessibilityValue(description)
        .accessibilityIdentifier(identifier)
    }

    /// Who dances, in which colour, for VoiceOver: for example "Girl, Pink".
    private var description: String {
        let dancer = dancerStore.dancer
        let names = [
            dancerStore.avatars.first { $0.id == dancer.avatar }?.label,
            dancerStore.skins.first { $0.id == dancer.skin }?.label,
        ]
        return names.compactMap { name in name.map { String(localized: $0) } }.joined(separator: ", ")
    }
}
