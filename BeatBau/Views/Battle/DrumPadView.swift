import SwiftUI

/// The big drum of a Groove round (F18): the child taps it on every beat while their dancer
/// dances. Above it, one dot per beat of the bar: the beat being played is ringed, a beat the drum
/// hit is filled. While the rival shows the phrase, a finger taps the drum on every beat and the
/// dots fill one by one: that is the idea. The drum reacts the moment the finger lands, not when it
/// lifts (a button would be about 100 ms late), and the store judges the tap on the audio clock. A
/// hit sparkles and bumps; a miss shows nothing. With Reduce Motion it doesn't pulse or burst; a hit
/// still flashes and its dot still fills.
struct DrumPadView: View {
    /// Goes up on every hit.
    let sparkles: Int
    /// The beat the rival's demo is on, so the finger taps and the drum sparkles for it.
    let demoBeat: Int?
    /// The beats filled: the demo's so far, or the drum's hits.
    let filledBeats: Set<Int>
    /// The beat being played, ringed on its dot.
    let currentBeat: Int?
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
    private static let fingerSize: CGFloat = 54
    private static let beatCount = 8

    var body: some View {
        VStack(spacing: Theme.spacing * 2) {
            BeatDots(count: Self.beatCount, filled: filledBeats, current: currentBeat)
            drum
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var drum: some View {
        let isDemo = demoBeat != nil
        return ZStack {
            Circle()
                .fill(Theme.drum)
                .overlay { Circle().strokeBorder(.white, lineWidth: 6) }
            Text(verbatim: "🥁")
                .font(.system(size: Self.emojiSize))
            SparkleBurst(trigger: sparkles, reduceMotion: reduceMotion)
            // The demo's sparkle on each beat; hidden once the demo is over, so its end shows nothing.
            SparkleBurst(trigger: demoBeat ?? -1, reduceMotion: reduceMotion)
                .opacity(isDemo ? 1 : 0)
        }
        .frame(width: Self.size, height: Self.size)
        .overlay(alignment: .bottomTrailing) {
            Image(systemName: "hand.point.up.left.fill")
                .font(.system(size: Self.fingerSize))
                .foregroundStyle(Theme.ink)
                .offset(y: isDemo && isOnBeat && !reduceMotion ? -14 : 0)
                .opacity(isDemo ? 1 : 0)
                .animation(.snappy(duration: 0.1), value: isOnBeat)
                .accessibilityHidden(true)
        }
        .scaleEffect((isActive || isDemo) && isOnBeat && !reduceMotion ? Self.beatScale : 1)
        .animation(.spring(response: 0.15, dampingFraction: 0.5), value: isOnBeat)
        .opacity(isActive || isDemo ? 1 : Self.fadedOpacity)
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
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("battle.drum")
        .accessibilityValue(Text("battle.beats \(filledBeats.count)"))
        .accessibilityHint("battle.drum.hint")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, onTap)
        .accessibilityIdentifier("drum")
    }
}

/// One dot per beat of the bar: filled when hit (or shown in the demo), ringed while played.
private struct BeatDots: View {
    let count: Int
    let filled: Set<Int>
    let current: Int?

    private static let size: CGFloat = 22
    private static let ring: CGFloat = 3

    var body: some View {
        HStack(spacing: Self.size / 2) {
            ForEach(0..<count, id: \.self) { beat in
                Circle()
                    .fill(filled.contains(beat) ? Theme.star : Theme.emptySlot)
                    .overlay {
                        Circle().strokeBorder(Theme.accent, lineWidth: current == beat ? Self.ring : 0)
                    }
                    .frame(width: Self.size, height: Self.size)
                    .animation(.snappy(duration: 0.15), value: filled.contains(beat))
            }
        }
        .accessibilityHidden(true)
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
