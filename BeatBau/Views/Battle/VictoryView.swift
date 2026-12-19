import AvatarKit
import BeatBauCore
import SwiftUI

/// After the win (F18): the stars earned, the dance the win unlocks, and one button to finish
/// (I-036). The unlocked dance is the rival's own move card with an open padlock and sparkles: a
/// reward to look at, not a card to tap. The button makes the rival's dancer, now the child's, the
/// child's dancer and closes the battle; in the studio the unlocked card is on the shelf. No
/// rematch here: the rival's face on the stage opens a new battle, from memory, for more stars, and
/// the best stars are kept.
struct VictoryPanel: View {
    let stars: Int
    /// The rival's own move, unlocked by the win; `nil` for a rival without one.
    let unlocked: MoveInfo?
    /// What VoiceOver says of the win: who joins the crew, or, after a stop, which world wakes up.
    let label: LocalizedStringResource
    let onFinish: () -> Void

    private static let starSize: CGFloat = 54
    private static let finishSize: CGFloat = 96

    var body: some View {
        VStack(spacing: Theme.spacing * 2) {
            StarsView(count: stars, size: Self.starSize)
                .accessibilityIdentifier("victoryStars")
            if let unlocked {
                UnlockedMoveView(move: unlocked)
            }
            Button(action: onFinish) {
                Image(systemName: "checkmark")
                    .font(.system(size: 44, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: Self.finishSize, height: Self.finishSize)
                    .background(Color.green, in: Circle())
                    .overlay { Circle().strokeBorder(.white.opacity(0.8), lineWidth: 4) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("battle.finish")
            .accessibilityIdentifier("finishBattle")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.panel, in: RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(label))
        .accessibilityIdentifier("victory")
    }
}

/// The dance a win unlocks: its card, bigger than the shelf's, in a gold frame, with an open
/// padlock and sparkles. It pops in once as the victory shows (not with Reduce Motion). Nothing
/// happens on a tap, and it doesn't look like a card on the shelf: it is shown, not offered.
private struct UnlockedMoveView: View {
    let move: MoveInfo

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    private static let cardSize: CGFloat = 104
    private static let frameWidth: CGFloat = 5
    private static let badgeSize: CGFloat = 40

    var body: some View {
        MoveCardView(move: move)
            .frame(width: Self.cardSize, height: Self.cardSize)
            .padding(Self.frameWidth)
            .background(Theme.highlight, in: RoundedRectangle(cornerRadius: Theme.cardCorner + Self.frameWidth, style: .continuous))
            .shadow(color: Theme.highlight.opacity(0.8), radius: 14)
            .overlay(alignment: .topLeading) {
                Image(systemName: "lock.open.fill")
                    .font(.system(size: Self.badgeSize * 0.5, weight: .bold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Self.badgeSize, height: Self.badgeSize)
                    .background(.white, in: Circle())
                    .overlay { Circle().strokeBorder(Theme.highlight, lineWidth: 3) }
                    .offset(x: -Self.badgeSize / 3, y: -Self.badgeSize / 3)
            }
            .overlay(alignment: .topTrailing) {
                Image(systemName: "sparkles")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Theme.star)
                    .offset(x: 16, y: -16)
                    .symbolEffect(.variableColor.iterative, isActive: !reduceMotion)
            }
            .scaleEffect(isShown || reduceMotion ? 1 : 0.3)
            .opacity(isShown || reduceMotion ? 1 : 0)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.55).delay(0.3)) {
                    isShown = true
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("battle.unlocked \(Text(move.label))"))
            .accessibilityIdentifier("victoryUnlocked")
    }
}

/// Stars in a row: the ones earned bright, the ones still to win faint.
struct StarsView: View {
    let count: Int
    var total = Stars.most
    let size: CGFloat

    var body: some View {
        HStack(spacing: size * 0.15) {
            ForEach(0..<total, id: \.self) { star in
                Image(systemName: "star.fill")
                    .font(.system(size: size, weight: .bold))
                    .foregroundStyle(star < count ? Theme.star : Theme.missingStar)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("battle.stars \(count)"))
    }
}

/// The rival's face on the stage (bottom left): opens its world's map (F21), where its stops and its
/// finale wait. Shows the best stars once it has been beaten, so a rematch has a reason.
struct RivalButton: View {
    /// The rival's world, for VoiceOver.
    let world: LocalizedStringResource
    let avatar: AvatarID
    let skin: SkinID
    let stars: Int?
    let action: () -> Void

    private static let size: CGFloat = 72
    private static let starSize: CGFloat = 13
    private static let badgeSize: CGFloat = 28

    var body: some View {
        Button(action: action) {
            AvatarPortrait(avatar: avatar, skin: skin)
                .frame(width: Self.size, height: Self.size)
                .background(Color.white.opacity(0.85))
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(Theme.highlight, lineWidth: 4) }
                // A trophy, so the face reads "a battle to win", not "a dancer to pick".
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: Self.badgeSize * 0.55, weight: .bold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: Self.badgeSize, height: Self.badgeSize)
                        .background(Theme.highlight, in: Circle())
                        .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                        .offset(x: 4, y: -4)
                }
                .overlay(alignment: .bottom) {
                    if let stars {
                        StarsView(count: stars, size: Self.starSize)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(.white, in: Capsule())
                            .offset(y: Self.starSize)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(world))
        .accessibilityValue(stars.map { Text("battle.stars \($0)") } ?? Text(verbatim: ""))
        .accessibilityIdentifier("worldMap")
    }
}
