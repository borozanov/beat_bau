import BeatBauCore
import SwiftUI
import WorldKit

/// How often to dance the routine, play/stop, and clearing the train. Icons only; nothing here
/// can be "wrong", and nothing loses the child's work for good.
struct ControlsBar: View {
    let store: StudioStore
    /// Where the studio dances (F22): play starts the routine to this place's music.
    let place: WorldID

    private static let playSize: CGFloat = 76
    private static let clearColor = Theme.ink.opacity(0.55)
    /// The train is empty and there is nothing to bring back: the bin is shown, faded.
    private static let unavailableOpacity = 0.35

    var body: some View {
        HStack(spacing: Theme.spacing * 2) {
            repeatButton
            playButton
            clearButton
        }
        .frame(maxWidth: .infinity)
    }

    private var playButton: some View {
        Button {
            store.togglePlayback(in: place)
        } label: {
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

    /// A bin that takes every card off the train. Once it has, it turns into an arrow that
    /// brings them all back, and stays one until the routine changes again, so a tap by
    /// mistake costs nothing.
    private var clearButton: some View {
        let canUndo = store.canUndoClearAll
        let isAvailable = canUndo || !store.routine.isEmpty
        return Button {
            if store.canUndoClearAll {
                store.undoClearAll()
            } else {
                store.clearAll()
            }
        } label: {
            Image(systemName: canUndo ? "arrow.uturn.backward" : "trash.fill")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(canUndo ? Theme.ink : .white)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.minTouch, height: Theme.minTouch)
                .background(canUndo ? Theme.highlight : Self.clearColor, in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(!isAvailable)
        .opacity(isAvailable ? 1 : Self.unavailableOpacity)
        .animation(.snappy(duration: 0.2), value: canUndo)
        .accessibilityLabel(canUndo ? "control.undoClearAll" : "control.clearAll")
        .accessibilityIdentifier("clearAll")
    }
}
