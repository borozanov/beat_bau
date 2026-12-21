import AvatarKit
import BeatBauCore
import SwiftUI

/// The battle against a rival (F18): the rival and the child's dancer on a stage, the rounds as
/// dots, and below them the child's part: the answer train and the tray in a Copy round, the drum
/// in a Groove round, the stars after the win. Icons only, like everywhere. What follows the music
/// reads the store's playhead; the rival's reactions and "Jetzt du!" wait on the store's clock
/// (`playReaction`, `playReady`).
/// Never a failure screen, a timer or lives.
struct BattleView: View {
    let store: BattleStore
    let dancerStore: DancerStore

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    private static let padding: CGFloat = 12
    private static let wideStageFraction = 0.45
    private static let minimumStageHeight: CGFloat = 200
    private static let singleRowMinimumWidth: CGFloat = 600

    var body: some View {
        GeometryReader { proxy in
            let isWide = proxy.size.width > proxy.size.height
            let boardWidth = isWide ? proxy.size.width * (1 - Self.wideStageFraction) : proxy.size.width
            let columns = boardWidth >= Self.singleRowMinimumWidth ? Routine.slotCount : Routine.slotCount / 2

            Group {
                if isWide {
                    HStack(spacing: Self.padding) {
                        VStack(spacing: Self.padding) {
                            topBar
                            BattleStageView(store: store, dancer: dancerStore.dancer)
                        }
                        .frame(width: proxy.size.width * Self.wideStageFraction)
                        VStack(spacing: Self.padding) {
                            actionRow
                            board(columns: columns)
                        }
                    }
                } else {
                    VStack(spacing: Self.padding) {
                        topBar
                        BattleStageView(store: store, dancer: dancerStore.dancer)
                            .frame(minHeight: Self.minimumStageHeight)
                        actionRow
                        board(columns: columns)
                    }
                }
            }
            .padding(Self.padding)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear(perform: store.start)
        .onDisappear(perform: store.stop)
        .onChange(of: scenePhase) { _, phase in
            if phase != .active {
                store.stop()
            }
        }
        // A reaction or "Jetzt du!" shows for a moment, waited on the store's clock; a new phase
        // restarts this.
        .task(id: store.battle.phase) {
            await store.playReaction()
            await store.playReady()
        }
    }

    private var topBar: some View {
        let isIntro = store.battle.phase == .intro
        return BattleTopBar(
            roundIndex: store.battle.roundIndex,
            roundCount: store.battle.script.rounds.count,
            isWon: store.battle.earnedStars != nil,
            isIntro: isIntro,
            isCloseEnabled: store.isCloseEnabled,
            canAskForIntro: store.canAskForHelp,
            // The X skips the intro; after it, the X closes the battle.
            onClose: { isIntro ? store.skipIntro() : dismiss() },
            onIntro: store.showIntro
        )
    }

    private var actionRow: some View {
        BattleActionRow(
            watchLabel: ChampionLabels(rival: store.rival).watch,
            canStart: store.canStart,
            canWatchAgain: store.canAskForHelp,
            canPlayAnswer: store.canPlayAnswer,
            onStart: store.start,
            onWatchAgain: store.watchAgain,
            onPlayAnswer: store.playAnswer
        )
    }

    private func board(columns: Int) -> some View {
        // Finishing after the win: after the finale the champion's dancer, now the child's, dances
        // in the studio; after a stop the battle closes back onto the world's map (F21).
        BattleBoard(store: store, columns: columns) {
            if let dancer = store.wonDancer {
                dancerStore.setAvatar(dancer)
            }
            dismiss()
        }
    }
}

/// The X on the left (it skips the intro, then closes the battle; dimmed while "Jetzt du!" shows,
/// I-028), the rounds in the middle, and on the child's turn a ? on the right that shows how to
/// play again.
private struct BattleTopBar: View {
    let roundIndex: Int
    let roundCount: Int
    let isWon: Bool
    let isIntro: Bool
    let isCloseEnabled: Bool
    let canAskForIntro: Bool
    let onClose: () -> Void
    let onIntro: () -> Void

    private static let buttonSize: CGFloat = 60
    private static let restingOpacity = 0.35

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Self.buttonSize, height: Self.buttonSize)
                    .background(Theme.emptySlot, in: Circle())
            }
            .buttonStyle(.plain)
            .opacity(isCloseEnabled ? 1 : Self.restingOpacity)
            .disabled(!isCloseEnabled)
            .animation(.snappy(duration: 0.2), value: isCloseEnabled)
            .accessibilityLabel(isIntro ? "battle.skipIntro" : "control.close")
            .accessibilityIdentifier("battleClose")
            Spacer()
            RoundDots(roundIndex: roundIndex, roundCount: roundCount, isWon: isWon)
            Spacer()
            Button(action: onIntro) {
                Image(systemName: "questionmark")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Self.buttonSize, height: Self.buttonSize)
                    .background(Theme.emptySlot, in: Circle())
            }
            .buttonStyle(.plain)
            .opacity(canAskForIntro ? 1 : 0)
            .disabled(!canAskForIntro)
            .accessibilityHidden(!canAskForIntro)
            .accessibilityLabel("battle.help")
            .accessibilityIdentifier("battleHelp")
        }
    }
}

/// One dot per round: the rounds won filled, the current one bigger and lit, the rest still to come.
struct RoundDots: View {
    let roundIndex: Int
    let roundCount: Int
    let isWon: Bool
    var dotSize: CGFloat = 18

    private static let currentScale: CGFloat = 1.4

    var body: some View {
        HStack(spacing: dotSize / 2) {
            ForEach(0..<roundCount, id: \.self) { round in
                let isDone = isWon || round < roundIndex
                let isCurrent = !isWon && round == roundIndex
                Circle()
                    .fill(isDone ? Theme.accent : (isCurrent ? Theme.highlight : Theme.emptySlot))
                    .frame(
                        width: isCurrent ? dotSize * Self.currentScale : dotSize,
                        height: isCurrent ? dotSize * Self.currentScale : dotSize
                    )
            }
        }
        .animation(.snappy(duration: 0.25), value: roundIndex)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("battle.round \(min(roundIndex + 1, roundCount)) \(roundCount)"))
        .accessibilityIdentifier("battleRounds")
    }
}

/// The big buttons between the stage and the board: ▶ to see the rival (after an interruption);
/// on the child's turn 👁 to see the rival again and ▶ to dance the answer (once it is complete).
private struct BattleActionRow: View {
    /// The watch buttons' VoiceOver label: they show the rival's phrase.
    let watchLabel: LocalizedStringResource
    let canStart: Bool
    let canWatchAgain: Bool
    let canPlayAnswer: Bool
    let onStart: () -> Void
    let onWatchAgain: () -> Void
    let onPlayAnswer: () -> Void

    private static let size: CGFloat = 76

    var body: some View {
        HStack(spacing: Theme.spacing * 3) {
            if canStart {
                playButton(color: Theme.accent, label: Text(watchLabel), identifier: "battleWatch", action: onStart)
            }
            if canWatchAgain {
                playButton(
                    symbol: "eye.fill", color: Theme.accent, label: Text(watchLabel),
                    identifier: "battleWatchAgain", action: onWatchAgain
                )
            }
            if canPlayAnswer {
                playButton(color: .green, label: Text("battle.playAnswer"), identifier: "battlePlay", action: onPlayAnswer)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.size)
        .animation(.snappy(duration: 0.2), value: canStart)
        .animation(.snappy(duration: 0.2), value: canWatchAgain)
        .animation(.snappy(duration: 0.2), value: canPlayAnswer)
    }

    private func playButton(
        symbol: String = "play.fill",
        color: Color,
        label: Text,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: Self.size, height: Self.size)
                .background(color, in: Circle())
                .overlay { Circle().strokeBorder(.white.opacity(0.8), lineWidth: 3) }
        }
        .buttonStyle(.plain)
        .transition(.scale.combined(with: .opacity))
        .accessibilityLabel(label)
        .accessibilityIdentifier(identifier)
    }
}

/// The child's part of the screen: what it is depends on the round, and on the win.
private struct BattleBoard: View {
    let store: BattleStore
    let columns: Int
    let onFinish: () -> Void

    var body: some View {
        if case let .victory(stars) = store.battle.phase {
            let labels = ChampionLabels(rival: store.rival)
            VictoryPanel(
                stars: stars,
                unlocked: store.unlockedMove,
                label: store.isChampionsMoment ? labels.won : LocalizedStringResource("level.done"),
                onFinish: onFinish
            )
        } else if store.battle.round.kind == .copy || store.battle.phase == .intro {
            VStack(spacing: Theme.spacing) {
                if let cards = store.rivalCards {
                    RivalCardsView(
                        label: ChampionLabels(rival: store.rival).dance,
                        cards: cards,
                        litCard: store.litRivalCard,
                        rivalAvatar: store.rivalAvatar,
                        rivalSkin: store.rivalSkin,
                        droppedCards: store.droppedRivalCards
                    )
                }
                AnswerTrainView(store: store, columns: columns)
                BattleTrayView(store: store, columns: columns, isOpen: isChildsTurn)
            }
        } else {
            DrumPadView(
                sparkles: store.drumSparkles,
                demoBeat: store.demoDrumBeat,
                filledBeats: store.filledBeats,
                currentBeat: store.litCount,
                isActive: store.battle.phase == .childPlays,
                isOnBeat: store.isOnBeat,
                onTap: store.drumTap
            )
        }
    }

    private var isChildsTurn: Bool {
        store.battle.phase == .childTurn
    }
}
