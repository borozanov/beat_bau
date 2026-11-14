import SwiftUI

/// Play/stop plus the three routine settings. Icons only; nothing here can be "wrong".
struct ControlsBar: View {
    let store: StudioStore

    private static let playSize: CGFloat = 76
    private static let mirrorSymbol = "arrow.left.and.right.righttriangle.left.righttriangle.right.fill"

    var body: some View {
        HStack(spacing: Theme.spacing) {
            repeatButton
            toggle(
                symbol: Self.mirrorSymbol,
                isOn: store.routine.isMirrored,
                label: "control.mirror",
                identifier: "mirror",
                action: store.toggleMirror
            )
            playButton
            toggle(
                symbol: "metronome.fill",
                isOn: store.routine.hasCountIn,
                label: "control.countIn",
                identifier: "countIn",
                action: store.toggleCountIn
            )
        }
        .frame(maxWidth: .infinity)
    }

    private var playButton: some View {
        Button(action: store.togglePlayback) {
            Image(systemName: store.isPlaying ? "stop.fill" : "play.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: Self.playSize, height: Self.playSize)
                .background(store.isPlaying ? Color.red : Color.green, in: Circle())
                .overlay { Circle().strokeBorder(.white.opacity(0.8), lineWidth: 3) }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(store.isPlaying ? "control.stop" : "control.play")
        .accessibilityIdentifier("play")
    }

    private var repeatButton: some View {
        Button(action: store.cycleRepeat) {
            HStack(spacing: 4) {
                Image(systemName: "repeat")
                    .font(.system(size: 22, weight: .bold))
                Text(verbatim: "×\(store.routine.repeatCount.rawValue)")
                    .font(Theme.label(24))
                    .contentTransition(.numericText())
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .frame(minWidth: 92, minHeight: Theme.minTouch)
            .background(Theme.accent, in: Capsule())
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.2), value: store.routine.repeatCount)
        .accessibilityLabel("control.repeat")
        .accessibilityValue(Text(verbatim: "\(store.routine.repeatCount.rawValue)"))
        .accessibilityIdentifier("repeat")
    }

    private func toggle(
        symbol: String,
        isOn: Bool,
        label: LocalizedStringKey,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: Theme.iconSize, weight: .bold))
                .foregroundStyle(isOn ? .white : Theme.ink.opacity(0.45))
                .frame(width: Theme.minTouch + 4, height: Theme.minTouch)
                .background(isOn ? Theme.accent : Theme.emptySlot, in: Capsule())
        }
        .buttonStyle(.plain)
        .animation(.snappy(duration: 0.15), value: isOn)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }
}
