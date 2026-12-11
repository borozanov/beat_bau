import AvatarKit
import SwiftUI

/// One count of a train, drawn as a wagon on a track that carries at most one move card. An empty
/// wagon has a dashed outline, so it reads as "a card goes here". Shared by the studio's beat
/// train and the battle's answer train (F18), so both look like the same toy.
struct WagonSlot: View {
    /// The count's number, from 1.
    let number: Int
    let card: MoveInfo?
    /// The face of the avatar whose own move the card is, when someone else dances it.
    var badge: AvatarID?
    var badgeSkin: SkinID = .sunny
    /// The count being danced now.
    var isLit = false
    /// A dragged card is over this count (the studio).
    var isHovered = false
    /// The first wrong card after a wrong answer (the battle): look here again.
    var isHinted = false
    /// A right card in the battle, ticked as the child's dancer dances it.
    var isRight = false
    /// A card being dragged away shows faintly; one still flying here is hidden.
    var cardOpacity: Double = 1

    static let shape = RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous)

    var body: some View {
        ZStack {
            Self.shape.fill(card == nil ? Theme.emptyWagon : Theme.wagon)
            Self.shape.strokeBorder(
                Theme.emptyWagonOutline,
                style: StrokeStyle(lineWidth: Wagon.outlineWidth, dash: Wagon.outlineDash)
            )
            .opacity(card == nil ? 1 : 0)
            if let card {
                // Sits inside the wagon, flat: carried, not something to pick up.
                MoveCardView(move: card, showsLabel: false, badge: badge, badgeSkin: badgeSkin)
                    .padding(Wagon.cardInset)
                    .opacity(cardOpacity)
                    .transition(.scale.combined(with: .opacity))
            }
            Text(verbatim: "\(number)")
                .font(Theme.label(18))
                .foregroundStyle(Theme.ink.opacity(card == nil ? 0.45 : 0.8))
                .padding(.leading, 8)
                .padding(.top, 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .overlay {
            Self.shape.strokeBorder(borderColor, lineWidth: Wagon.borderWidth)
        }
        .overlay(alignment: .topTrailing) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: Wagon.tickSize, weight: .bold))
                .foregroundStyle(.white, Theme.right)
                .padding(Wagon.tickInset)
                .scaleEffect(isRight ? 1 : 0.3)
                .opacity(isRight ? 1 : 0)
                .animation(.snappy(duration: 0.2), value: isRight)
                .accessibilityHidden(true)
        }
        .cardCell()
        .background(alignment: .bottom) { Undercarriage() }
        .scaleEffect(isLit ? Wagon.litScale : (isHovered || isHinted ? Wagon.raisedScale : 1))
        .animation(.spring(response: 0.18, dampingFraction: 0.6), value: isLit)
        .animation(.snappy(duration: 0.15), value: isHovered)
        .animation(.snappy(duration: 0.2), value: isHinted)
    }

    private var borderColor: Color {
        if isLit { return Theme.highlight }
        if isHovered { return Theme.accent }
        if isRight { return Theme.right }
        return isHinted ? Theme.hint : .clear
    }
}

/// The sizes that make a count look like a wagon.
enum Wagon {
    /// How far a card sits inside its wagon on every side. A tapped tray card flies to exactly
    /// that spot (I-021).
    static let cardInset: CGFloat = 5
    static let outlineWidth: CGFloat = 3
    static let outlineDash: [CGFloat] = [9, 6]
    static let borderWidth: CGFloat = 6
    static let litScale: CGFloat = 1.08
    static let raisedScale: CGFloat = 1.05
    static let tickSize: CGFloat = 22
    static let tickInset: CGFloat = 2
    static let wheelRadius: CGFloat = 7
    static let wheelInset: CGFloat = 12
    static let trackHeight: CGFloat = 3
    /// How far the wheels and the track reach below the wagon.
    static let undercarriageDrop: CGFloat = 9
    /// Room between rows (and under the last one) for the wheels and the track.
    static let rowSpacing: CGFloat = Theme.spacing + undercarriageDrop
    static let bottomPadding: CGFloat = Theme.spacing + undercarriageDrop
}

/// Two wheels peeking out under the wagon, on a track that runs on under the next wagon, so a
/// row of counts reads as one train. Drawn behind the wagon, so only the lower half of each
/// wheel shows.
private struct Undercarriage: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .fill(Theme.track)
                .frame(height: Wagon.trackHeight)
                .padding(.horizontal, -Theme.spacing / 2)
            HStack {
                wheel
                Spacer(minLength: 0)
                wheel
            }
            .padding(.horizontal, Wagon.wheelInset)
            .padding(.bottom, Wagon.trackHeight)
        }
        .frame(height: Wagon.wheelRadius * 2 + Wagon.trackHeight)
        .offset(y: Wagon.undercarriageDrop)
        .accessibilityHidden(true)
    }

    private var wheel: some View {
        Circle()
            .fill(Theme.wheel)
            .frame(width: Wagon.wheelRadius * 2, height: Wagon.wheelRadius * 2)
    }
}

extension View {
    /// A short side-to-side shake when a tapped card finds no free count. Nothing moves with
    /// Reduce Motion on; the soft haptic still says "no room".
    func fullTrainShake(trigger: Int, reduceMotion: Bool) -> some View {
        modifier(FullTrainShakeModifier(trigger: trigger, reduceMotion: reduceMotion))
    }
}

/// A concrete modifier rather than a generic `View` extension, so the keyframe closures don't
/// capture the generic view type (Swift 6 `SendableMetatypes` warning).
private struct FullTrainShakeModifier: ViewModifier {
    let trigger: Int
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: CGFloat.zero, trigger: trigger) { [reduceMotion] content, offset in
            content.offset(x: reduceMotion ? 0 : offset)
        } keyframes: { _ in
            KeyframeTrack {
                LinearKeyframe(-FullTrainShake.distance, duration: 0.05)
                LinearKeyframe(FullTrainShake.distance, duration: 0.08)
                LinearKeyframe(-FullTrainShake.distance / 2, duration: 0.08)
                LinearKeyframe(FullTrainShake.distance / 2, duration: 0.08)
                SpringKeyframe(0, duration: 0.15)
            }
        }
    }
}

private enum FullTrainShake {
    /// How far the train moves each way, in points.
    static let distance: CGFloat = 10
}
