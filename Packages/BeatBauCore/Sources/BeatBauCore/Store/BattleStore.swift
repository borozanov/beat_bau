import AvatarKit
import Foundation
import Observation
import os

/// One battle against a rival (F18): drives the pure `Battle` with a `PerformancePlayer`, keeps the
/// child's answer, judges the drum on the audio clock, and records the win in the `QuestBook`.
/// What is danced now (the cues, the lit counts, the cards in view) lives here
/// (`BattleStore+NowDancing`, `BattleStore+Cards`), so the phone and the TV agree.
///
/// Until the rival is beaten once the battle is guided: it opens with the how-to-play intro, the
/// rival's cards stay in view and the tray is small. Rematches are from memory.
///
/// The rounds flow by themselves: the intro runs into the first phrase, after the rival's reaction
/// the next phrase (or, after a miss, the same one again) starts, and the victory starts the
/// rival's own dance. Nothing else starts by itself: the child presses ▶ to play an answer, and
/// after an interruption to see the rival again. A reaction waits on the injected clock
/// (`playReaction()`, run by the view), never on a timer or an animation.
@MainActor
@Observable
public final class BattleStore {
    /// How long the rival's reaction (amazed or wobbling) shows before the battle goes on.
    public static let reactionDuration = Duration.seconds(2)

    public private(set) var battle: Battle
    /// How many tray taps found every answer count taken. The view shakes the train when it changes.
    public private(set) var fullTrainTaps = 0
    /// Goes up on every drum tap that lands on a beat, so the drum sparkles. Nothing shows a miss.
    public private(set) var drumSparkles = 0
    /// The beats the drum hit in this Groove try, from count 1 (0-based); a new try starts empty.
    public private(set) var hitBeats: Set<Int> = []

    @ObservationIgnored let player: PerformancePlayer
    @ObservationIgnored let catalog: MoveCatalog
    @ObservationIgnored private let questBook: QuestBook
    @ObservationIgnored private let clock: any Clock<Duration>
    @ObservationIgnored private var judge: GrooveJudge?
    @ObservationIgnored private var isWinRecorded = false
    @ObservationIgnored private let logger = Logger(subsystem: "BeatBau", category: "BattleStore")

    /// Throws `RivalScriptError` when the script breaks a rule.
    public init(
        script: RivalScript,
        player: PerformancePlayer,
        questBook: QuestBook,
        clock: any Clock<Duration>,
        catalog: MoveCatalog = .standard
    ) throws {
        self.battle = try Battle(script: script, guidance: Self.guidance(for: script, in: questBook), catalog: catalog)
        self.player = player
        self.questBook = questBook
        self.clock = clock
        self.catalog = catalog
    }

    // MARK: - State for the screens

    public var playhead: PlayheadPosition? {
        player.playhead
    }

    public var isPlaying: Bool {
        player.isPlaying
    }

    /// The rival's performance is due but nothing plays: at the start, or after an interruption.
    public var canStart: Bool {
        isRivalsTurn && !isPlaying
    }

    /// ▶ shows on the child's turn: in Copy once every answer count has a card.
    public var canPlayAnswer: Bool {
        guard battle.phase == .childTurn, !isPlaying else { return false }
        return battle.round.kind != .copy || battle.answer.isComplete
    }

    // MARK: - Intents

    /// Plays the rival's performance that is due: the intro, or the round's phrase.
    public func start() {
        guard canStart else { return }
        playRival()
    }

    /// Stops the music (the screen closes, or the app leaves the foreground). A stopped child's
    /// turn goes back to building the answer, with no miss; the rival dances again on `start()`.
    public func stop() {
        guard isPlaying else { return }
        player.stop()
        judge = nil
        send(.interrupted)
    }

    /// Adds a card to the answer's first empty count and returns that count. A full answer
    /// counts the tap (`fullTrainTaps`); outside the child's Copy turn nothing changes.
    @discardableResult
    public func tapTrayCard(_ move: MoveID) -> Int? {
        do {
            return try battle.addToAnswer(move)
        } catch RoutineError.full {
            fullTrainTaps += 1
        } catch {
            logger.debug("Ignored a tray card: \(error)")
        }
        return nil
    }

    /// Takes the card off an answer count.
    public func tapSlot(_ count: Int) {
        do {
            try battle.clearAnswer(at: count)
        } catch {
            logger.debug("Ignored a tap on count \(count): \(error)")
        }
    }

    /// ▶ on the child's turn: their dancer performs the answer (Copy), or the rival's phrase while
    /// the child drums (Groove).
    public func playAnswer() {
        guard canPlayAnswer else { return }
        guard send(.answerSubmitted) else { return }
        do {
            try player.play(repeats: 1) { [weak self] end in
                self?.childPerformanceEnded(end)
            }
        } catch {
            logger.error("Could not start the child's turn: \(error)")
            send(.interrupted)
            return
        }
        if case .groove = battle.round.kind, let performanceClock = player.clock {
            judge = GrooveJudge(clock: performanceClock, sampleRate: player.sampleRate)
            hitBeats = []
        }
    }

    /// A tap on the drum, judged on the frame heard as it arrives (the view calls this on touch-down).
    public func drumTap() {
        guard battle.phase == .childPlays,
              let judge,
              let frame = player.heardBeatFrame(),
              let beat = judge.beat(hitByTapAt: frame)
        else { return }
        hitBeats.insert(beat)
        drumSparkles += 1
    }

    /// Shows the rival's reaction for `reactionDuration`, then goes on. Run by the view while a
    /// reaction shows; if the wait is cancelled (the screen went away), the reaction stays and
    /// plays again when the view runs this again.
    public func playReaction() async {
        guard case .reaction = battle.phase else { return }
        let reaction = battle.phase
        do {
            try await clock.sleep(for: Self.reactionDuration)
        } catch {
            logger.notice("The rival's reaction was cut short; it shows again: \(error)")
            return
        }
        guard battle.phase == reaction else { return }
        send(.reactionEnded)
        if battle.phase == .rivalDemo || isVictory {
            playRival()
        }
    }

    /// After a victory: the same rival again, for more stars, from memory. The best stars are kept.
    public func rematch() {
        guard isVictory else { return }
        player.stop()
        do {
            battle = try Battle(
                script: battle.script,
                guidance: Self.guidance(for: battle.script, in: questBook),
                catalog: catalog
            )
        } catch {
            logger.error("Could not start a rematch: \(error)")
            return
        }
        isWinRecorded = false
        hitBeats = []
        start()
    }

    // MARK: - Private

    private var isVictory: Bool {
        if case .victory = battle.phase { return true }
        return false
    }

    /// Guided until the rival is beaten once; from memory after that.
    private static func guidance(for script: RivalScript, in book: QuestBook) -> Battle.Guidance {
        book.hasBeaten(script.rival) ? .fromMemory : .guided
    }

    /// Plays the rival's performance due now; a replay the child asked for skips the count-in.
    func playRival(countsIn: Bool = PerformancePlayer.countsIn) {
        do {
            try player.play(repeats: 1, countsIn: countsIn) { [weak self] end in
                self?.rivalPerformanceEnded(end)
            }
        } catch {
            logger.error("Could not start the rival's performance: \(error)")
        }
    }

    private func rivalPerformanceEnded(_ end: PerformanceEnd) {
        guard end == .finished else {
            send(.interrupted)
            return
        }
        // The victory dance just ends: the child chooses what comes next.
        guard isRivalsTurn else { return }
        let wasIntro = battle.phase == .intro
        send(.demoEnded)
        if wasIntro {
            playRival()
        }
    }

    private func childPerformanceEnded(_ end: PerformanceEnd) {
        defer { judge = nil }
        guard end == .finished else {
            send(.interrupted)
            return
        }
        switch battle.round.kind {
        case .copy: send(.performanceEnded)
        case .groove: send(.grooveEnded(hits: hitBeats.count))
        }
    }

    /// Moves the battle on and records the win the moment the last round is passed.
    @discardableResult
    func send(_ event: BattleEvent) -> Bool {
        do {
            try battle.handle(event)
        } catch {
            logger.error("The battle ignored \(String(describing: event)): \(error)")
            return false
        }
        if let stars = battle.earnedStars, !isWinRecorded {
            isWinRecorded = true
            questBook.recordWin(battle.script.rival, stars: stars)
        }
        return true
    }
}
