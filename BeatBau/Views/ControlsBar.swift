import BeatBauCore
import SwiftUI

/// Play/stop and how often to dance the routine. Icons only; nothing here can be "wrong".
struct ControlsBar: View {
    let store: StudioStore

    private static let playSize: CGFloat = 76

    var body: some View {
        HStack(spacing: Theme.spacing * 2) {
            repeatButton
            playButton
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
}
