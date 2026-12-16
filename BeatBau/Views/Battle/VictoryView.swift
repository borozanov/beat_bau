import AvatarKit
import BeatBauCore
import SwiftUI

/// After the win (F18): the stars earned and one button to finish (I-036). It makes the rival's
/// dancer, now the child's, the child's dancer and closes the battle; the rival's own move card is
/// on the shelf in the studio. No rematch here: the rival's face on the stage opens a new battle,
/// from memory, for more stars, and the best stars are kept.
struct VictoryPanel: View {
    let stars: Int
    let onFinish: () -> Void

    private static let starSize: CGFloat = 54
    private static let finishSize: CGFloat = 96

    var body: some View {
        VStack(spacing: Theme.spacing * 2) {
            StarsView(count: stars, size: Self.starSize)
                .accessibilityIdentifier("victoryStars")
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
        .accessibilityLabel("battle.won")
        .accessibilityIdentifier("victory")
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

/// The rival's face on the stage (bottom left): opens its battle. Shows the best stars once it has
/// been beaten, so a rematch has a reason.
struct RivalButton: View {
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
        .accessibilityLabel("battle.open")
        .accessibilityValue(stars.map { Text("battle.stars \($0)") } ?? Text(verbatim: ""))
        .accessibilityIdentifier("battle")
    }
}
