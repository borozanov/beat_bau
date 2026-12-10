import SwiftUI

/// The big drum of a Groove round (F18): the child taps it on every beat while their dancer
/// dances. It reacts the moment the finger lands, not when it lifts (a button would be about
/// 100 ms late), and the store judges the tap on the audio clock. A hit sparkles and bumps; a miss
/// shows nothing. It pulses on the beat while the child drums. With Reduce Motion it doesn't
/// pulse or burst; a hit still flashes.
struct DrumPadView: View {
    /// Goes up on every hit.
    let sparkles: Int
    /// The child is drumming now; faded otherwise.
    let isActive: Bool
    let isOnBeat: Bool
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Set while a finger is down, so one touch is one tap.
    @State private var isTouching = false

    /// Far above the 120 pt minimum for this target: a 5-year-old hits it without aiming.
    private static let size: CGFloat = 170
    private static let emojiSize: CGFloat = 84
    private static let beatScale: CGFloat = 1.06
    private static let fadedOpacity = 0.5

    var body: some View {
        ZStack {
            Circle()
                .fill(Theme.drum)
                .overlay { Circle().strokeBorder(.white, lineWidth: 6) }
            Text(verbatim: "🥁")
                .font(.system(size: Self.emojiSize))
            SparkleBurst(trigger: sparkles, reduceMotion: reduceMotion)
        }
        .frame(width: Self.size, height: Self.size)
        .scaleEffect(isActive && isOnBeat && !reduceMotion ? Self.beatScale : 1)
        .animation(.spring(response: 0.15, dampingFraction: 0.5), value: isOnBeat)
        .opacity(isActive ? 1 : Self.fadedOpacity)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !isTouching else { return }
                    isTouching = true
                    onTap()
                }
                .onEnded { _ in
                    isTouching = false
                }
        )
        .sensoryFeedback(.impact(weight: .medium), trigger: sparkles)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("battle.drum")
        .accessibilityHint("battle.drum.hint")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, onTap)
        .accessibilityIdentifier("drum")
    }
}

private struct SparkleValues {
    var scale: CGFloat = 0.6
    var opacity: Double = 0
}

/// Stars bursting out of the drum on a hit. A concrete view, so the keyframe closures don't
/// capture a generic view type. With Reduce Motion they only flash.
struct SparkleBurst: View {
    let trigger: Int
    let reduceMotion: Bool
    var size: CGFloat = 80

    var body: some View {
        Image(systemName: "sparkles")
            .font(.system(size: size, weight: .bold))
            .foregroundStyle(Theme.star)
            .keyframeAnimator(initialValue: SparkleValues(), trigger: trigger) { [reduceMotion] content, values in
                content
                    .scaleEffect(reduceMotion ? 1 : values.scale)
                    .opacity(values.opacity)
            } keyframes: { _ in
                KeyframeTrack(\.opacity) {
                    LinearKeyframe(1, duration: 0.02)
                    LinearKeyframe(1, duration: 0.15)
                    LinearKeyframe(0, duration: 0.25)
                }
                KeyframeTrack(\.scale) {
                    LinearKeyframe(0.6, duration: 0.02)
                    SpringKeyframe(1.6, duration: 0.38, spring: .snappy)
                    LinearKeyframe(0.6, duration: 0.02)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
