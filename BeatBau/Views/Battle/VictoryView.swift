import AvatarKit
import BeatBauCore
import SwiftUI

/// After the win (F18): the stars earned and the prize, the rival's own move card (the rival dances
/// it on the stage), then two choices. Dance with the rival (back to the studio with its dancer,
/// now the child's) or battle it again for more stars. The best stars are kept, so a rematch can
/// only add.
struct VictoryPanel: View {
    let stars: Int
    let prize: MoveInfo?
    let rivalAvatar: AvatarID
    let rivalSkin: SkinID
    let onDanceWithRival: () -> Void
    let onRematch: () -> Void

    private static let starSize: CGFloat = 54
    private static let faceSize: CGFloat = 96
    private static let rematchSize: CGFloat = 76
    private static let prizeSize: CGFloat = 96

    var body: some View {
        VStack(spacing: Theme.spacing * 2) {
            StarsView(count: stars, size: Self.starSize)
                .accessibilityIdentifier("victoryStars")
            if let prize {
                MoveCardView(move: prize)
                    .frame(width: Self.prizeSize, height: Self.prizeSize)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Theme.star)
                            .offset(x: 14, y: -14)
                            .accessibilityHidden(true)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("battle.prize \(Text(prize.label))"))
                    .accessibilityIdentifier("victoryPrize")
            }
            HStack(spacing: Theme.spacing * 3) {
                Button(action: onDanceWithRival) {
                    AvatarPortrait(avatar: rivalAvatar, skin: rivalSkin)
                        .frame(width: Self.faceSize, height: Self.faceSize)
                        .background(.white)
                        .clipShape(Circle())
                        .overlay { Circle().strokeBorder(Theme.highlight, lineWidth: 5) }
                        .overlay(alignment: .bottomTrailing) {
                            Image(systemName: "music.note")
                                .font(.system(size: 22, weight: .heavy))
                                .foregroundStyle(.white)
                                .frame(width: 40, height: 40)
                                .background(Theme.accent, in: Circle())
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("battle.danceWithRival")
                .accessibilityIdentifier("danceWithRival")

                Button(action: onRematch) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 32, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(width: Self.rematchSize, height: Self.rematchSize)
                        .background(Theme.accent, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("battle.rematch")
                .accessibilityIdentifier("rematch")
            }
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
