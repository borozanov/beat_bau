import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// The stage: the dancing character, the way to choose who dances, the way into "Jetzt du!",
/// the rival to battle (F18), and (iOS 27 and later) how to put it on the TV (F9).
struct StageView: View {
    let store: StudioStore
    let dancerStore: DancerStore
    /// The rival the button at the bottom left battles, and its best stars once beaten.
    let rival: RivalScript
    let rivalStars: Int?
    let onChooseDancer: () -> Void
    let onNowYou: () -> Void
    let onShowTVGuide: () -> Void
    let onBattle: () -> Void

    private static let dancerButtonSize: CGFloat = 72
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
        .overlay(alignment: .topLeading) { dancerButton.padding(8) }
        .overlay(alignment: .topTrailing) { nowYouButton.padding(8) }
        .overlay(alignment: .bottomTrailing) { tvButton.padding(8) }
        .overlay(alignment: .bottomLeading) {
            RivalButton(
                world: ChampionLabels(rival: rival.rival).world,
                avatar: rival.avatar,
                skin: rival.wornSkin,
                stars: rivalStars,
                action: onBattle
            )
                .padding(8)
        }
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
