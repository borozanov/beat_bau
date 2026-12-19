import AvatarKit
import BeatBauCore
import SwiftUI
import WorldKit

/// The rival on the left and the child's dancer on the right, on the stage in the rival's world;
/// the count-in over them. Between performances the rival reacts: amazed when the child passes a
/// round (a star over it), a funny wobble when not. At the end of the intro both are happy (a star
/// over each). After the win the child's dancer steps off and the rival, the hero now, dances its
/// own move alone in the middle, then waves (I-036). Also the
/// TV's picture of the battle, larger. "Jetzt du!" fills the stage after the intro, as the battle
/// begins. With Reduce Motion nothing moves; the stars and "Jetzt du!" still show.
struct BattleStageView: View {
    let store: BattleStore
    let dancer: DancerSelection
    /// The 5-6-7-8 and "Jetzt du!" over the stage; the TV draws them bigger.
    var countInSize: CGFloat = 110

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let isWon = isVictory
        ZStack {
            BackdropView(world: store.world, layers: store.layers, cue: store.sceneCue)
                .clipShape(RoundedRectangle(cornerRadius: Theme.panelCorner, style: .continuous))

            HStack(spacing: 0) {
                RivalFigure(
                    name: ChampionLabels(rival: store.rival).name,
                    avatar: store.rivalAvatar,
                    skin: store.rivalSkin,
                    cue: store.rivalCue,
                    reaction: reaction,
                    isJoyful: store.isIntroJoyful,
                    isMakingItShorter: store.isShowingShorter
                )
                if !isWon {
                    AvatarView(avatar: dancer.avatar, skin: dancer.skin, cue: store.dancerCue)
                        .overlay(alignment: .top) {
                            JoyStar(isShowing: store.isIntroJoyful)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("battle.dancer")
                        .transition(.opacity)
                }
            }
            .padding(.vertical, 8)
            .animation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.7), value: isWon)

            if let playhead = store.playhead, playhead.section == .countIn {
                Text(verbatim: "\(playhead.displayNumber)")
                    .font(.system(size: countInSize, weight: .black, design: .rounded))
                    .minimumScaleFactor(0.3)
                    .foregroundStyle(Theme.accent.opacity(0.85))
                    .id(playhead.absoluteBeat)
                    .transition(.scale(scale: 1.6).combined(with: .opacity))
                    .accessibilityIdentifier("countInNumber")
            }

            if isReady {
                NowYouSign(size: countInSize)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: store.playhead?.absoluteBeat)
        .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isReady)
    }

    private var isReady: Bool {
        store.battle.phase == .ready
    }

    private var reaction: Battle.Reaction? {
        if case let .reaction(reaction) = store.battle.phase {
            return reaction
        }
        return nil
    }

    /// The finale's win: the child's dancer steps off and the champion dances alone. After a stop
    /// both stay, while the world wakes a little more behind them (F21).
    private var isVictory: Bool {
        store.isChampionsMoment
    }
}

/// The rival, with its reactions.
private struct RivalFigure: View {
    /// Who the rival is, for VoiceOver.
    let name: LocalizedStringResource
    let avatar: AvatarID
    let skin: SkinID
    let cue: StageCue
    let reaction: Battle.Reaction?
    /// The intro's happy end: the star shows, without the reaction's jump.
    let isJoyful: Bool
    /// The phrase just got shorter: the wand shows while the rival counts in to it.
    let isMakingItShorter: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        AvatarView(avatar: avatar, skin: skin, cue: cue)
            .modifier(RivalReactionModifier(reaction: reaction, reduceMotion: reduceMotion))
            .overlay(alignment: .top) {
                ZStack {
                    JoyStar(isShowing: reaction == .amazed || isJoyful)
                    ShorterWand(isShowing: isMakingItShorter)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(name))
            .accessibilityValue(reactionDescription)
            .accessibilityIdentifier("rival")
    }

    private var reactionDescription: Text {
        switch reaction {
        case .amazed?: Text("battle.rival.amazed")
        case .wobble?: Text("battle.rival.wobble")
        case nil: isMakingItShorter ? Text("battle.rival.shorter") : Text(verbatim: "")
        }
    }
}

/// "Jetzt du!" over the stage as the battle begins: the studio's Jetzt du! button, big, and not a
/// button. One of the three texts the app shows (with the move labels and the app's name).
struct NowYouSign: View {
    /// The 5-6-7-8's size; the sign is drawn in proportion, so the TV's is bigger.
    let size: CGFloat

    var body: some View {
        VStack(spacing: size * 0.04) {
            Image(systemName: "figure.dance")
                .font(.system(size: size * 0.5, weight: .bold))
            Text("nowYou.title")
                .font(Theme.label(size * 0.3))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, size * 0.3)
        .padding(.vertical, size * 0.15)
        .background(Color.orange, in: RoundedRectangle(cornerRadius: Theme.cardCorner, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        .allowsHitTesting(false)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("battleNowYou")
    }
}

/// A star over a happy dancer: the rival amazed, or both at the end of the intro. A plain star
/// with no circle round it, so it never looks like a button. It shows with Reduce Motion too. A
/// wobble shows no sign: the orange hint on the train and the rival dancing again say "try again".
struct JoyStar: View {
    let isShowing: Bool

    private static let size: CGFloat = 36

    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: Self.size, weight: .heavy))
            .foregroundStyle(Theme.star)
            .shadow(color: .white, radius: 3)
            .scaleEffect(isShowing ? 1 : 0.5)
            .opacity(isShowing ? 1 : 0)
            .animation(.snappy(duration: 0.2), value: isShowing)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// A magic wand over the rival while it counts in to a phrase that just got shorter: Rex makes it
/// easier. A plain wand with no circle round it, so it never looks like a button; its stars
/// twinkle, except with Reduce Motion.
struct ShorterWand: View {
    let isShowing: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let size: CGFloat = 36

    var body: some View {
        Image(systemName: "wand.and.stars")
            .font(.system(size: Self.size, weight: .heavy))
            .foregroundStyle(Theme.star)
            .shadow(color: .white, radius: 3)
            .symbolEffect(.variableColor.iterative, isActive: isShowing && !reduceMotion)
            .scaleEffect(isShowing ? 1 : 0.5)
            .opacity(isShowing ? 1 : 0)
            .animation(.snappy(duration: 0.2), value: isShowing)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

private struct ReactionValues {
    var tilt: Double = 0
    var lift: CGFloat = 0
    var scale: CGFloat = 1
}

/// Amazed: a jump with a little grow. Wobble: a rock from side to side. Runs once each time a
/// reaction starts; with Reduce Motion nothing moves. A concrete modifier, so the keyframe closures
/// don't capture a generic view type (Swift 6 `SendableMetatypes` warning).
private struct RivalReactionModifier: ViewModifier {
    let reaction: Battle.Reaction?
    let reduceMotion: Bool

    private static let wobbleTilt: Double = 12
    private static let amazedLift: CGFloat = -36
    private static let amazedScale: CGFloat = 1.12

    func body(content: Content) -> some View {
        let isMoving = reaction != nil && !reduceMotion
        let tilt = reaction == .wobble ? Self.wobbleTilt : 0
        let lift = reaction == .amazed ? Self.amazedLift : 0
        let scale = reaction == .amazed ? Self.amazedScale : 1
        return content.keyframeAnimator(initialValue: ReactionValues(), trigger: reaction) { content, values in
            content
                .rotationEffect(.degrees(isMoving ? values.tilt : 0), anchor: .bottom)
                .offset(y: isMoving ? values.lift : 0)
                .scaleEffect(isMoving ? values.scale : 1, anchor: .bottom)
        } keyframes: { _ in
            KeyframeTrack(\.tilt) {
                LinearKeyframe(-tilt, duration: 0.12)
                LinearKeyframe(tilt, duration: 0.2)
                LinearKeyframe(-tilt * 0.7, duration: 0.2)
                LinearKeyframe(tilt * 0.7, duration: 0.2)
                SpringKeyframe(0, duration: 0.25)
            }
            KeyframeTrack(\.lift) {
                SpringKeyframe(lift, duration: 0.2, spring: .snappy)
                SpringKeyframe(0, duration: 0.35, spring: .bouncy)
                LinearKeyframe(lift * 0.5, duration: 0.15)
                SpringKeyframe(0, duration: 0.3, spring: .bouncy)
            }
            KeyframeTrack(\.scale) {
                SpringKeyframe(scale, duration: 0.2, spring: .snappy)
                SpringKeyframe(1, duration: 0.4, spring: .bouncy)
            }
        }
    }
}
