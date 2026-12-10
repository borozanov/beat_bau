import AvatarKit
import BeatBauCore
import SwiftUI

/// The battle against a rival (F18): the rival and the child's dancer on a stage, the rounds as
/// dots, and below them the child's part: the answer train and the tray in a Copy round, the drum
/// in a Groove round, the stars after the win. Icons only, like everywhere. What follows the music
/// reads the store's playhead; the rival's reactions wait on the store's clock (`playReaction`).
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
        // A reaction shows for a moment, waited on the store's clock; a new phase restarts this.
        .task(id: store.battle.phase) {
            await store.playReaction()
        }
    }

    private var topBar: some View {
        BattleTopBar(
            roundIndex: store.battle.roundIndex,
            roundCount: store.battle.script.rounds.count,
            isWon: store.battle.earnedStars != nil,
            onClose: { dismiss() }
        )
    }

    private var actionRow: some View {
        BattleActionRow(
            canStart: store.canStart,
            canPlayAnswer: store.canPlayAnswer,
            onStart: store.start,
            onPlayAnswer: store.playAnswer
        )
    }

    private func board(columns: Int) -> some View {
        BattleBoard(store: store, columns: columns) {
            dancerStore.setAvatar(store.battle.script.reward)
            dismiss()
        }
    }
}

/// Close on the left, the rounds in the middle.
private struct BattleTopBar: View {
    let roundIndex: Int
    let roundCount: Int
    let isWon: Bool
    let onClose: () -> Void

    private static let closeSize: CGFloat = 60

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Self.closeSize, height: Self.closeSize)
                    .background(Theme.emptySlot, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("control.close")
            .accessibilityIdentifier("battleClose")
            Spacer()
            RoundDots(roundIndex: roundIndex, roundCount: roundCount, isWon: isWon)
            Spacer()
            // Keeps the dots centred.
            Color.clear.frame(width: Self.closeSize, height: 1)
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

/// The one big button between the stage and the board: ▶ to see the rival (after an
/// interruption) or ▶ to dance the answer (once it is complete). Nothing shows otherwise.
private struct BattleActionRow: View {
    let canStart: Bool
    let canPlayAnswer: Bool
    let onStart: () -> Void
    let onPlayAnswer: () -> Void

    private static let size: CGFloat = 76

    var body: some View {
        ZStack {
            if canStart {
                playButton(color: Theme.accent, label: "battle.watch", identifier: "battleWatch", action: onStart)
            } else if canPlayAnswer {
                playButton(color: .green, label: "battle.playAnswer", identifier: "battlePlay", action: onPlayAnswer)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.size)
        .animation(.snappy(duration: 0.2), value: canStart)
        .animation(.snappy(duration: 0.2), value: canPlayAnswer)
    }

    private func playButton(
        color: Color,
        label: LocalizedStringKey,
        identifier: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: "play.fill")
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
    let onDanceWithRival: () -> Void

    var body: some View {
        if case let .victory(stars) = store.battle.phase {
            VictoryPanel(
                stars: stars,
                rivalAvatar: store.rivalAvatar,
                rivalSkin: store.rivalSkin,
                onDanceWithRival: onDanceWithRival,
                onRematch: store.rematch
            )
        } else if store.battle.round.kind == .copy {
            VStack(spacing: Theme.spacing) {
                AnswerTrainView(store: store, columns: columns)
                BattleTrayView(store: store, columns: columns, isOpen: isChildsTurn)
            }
        } else {
            DrumPadView(
                sparkles: store.drumSparkles,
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
