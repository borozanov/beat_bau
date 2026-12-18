import AvatarKit
import Foundation
import Observation
import os
import WorldKit

/// One battle against a rival (F18): drives the pure `Battle` with a `PerformancePlayer`, keeps the
/// child's answer, judges the drum on the audio clock, and records the win in the `QuestBook`.
/// What is danced now (the cues, the lit counts, the cards in view) lives here
/// (`BattleStore+NowDancing`, `BattleStore+Cards`), so the phone and the TV agree.
///
/// The first battle of a launch opens with the how-to-play intro (`QuestSession`); later ones open
/// with "Jetzt du!". Until the rival is beaten once the battle is guided: the rival's cards stay
/// in view and the tray is small. Rematches are from memory.
///
/// The rounds flow by themselves: after the intro "Jetzt du!" shows and the first phrase starts at
/// once, after the rival's reaction the next phrase (or, after a miss, the same one again) starts,
/// and the victory starts the rival's own dance. Nothing else starts by itself: the child presses
/// ▶ to play an answer, and after an interruption to see the rival again. A reaction and "Jetzt
/// du!" wait on the injected clock (`BattleStore+Moments`, run by the view), never on a timer or
/// an animation.
@MainActor
@Observable
public final class BattleStore {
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
    @ObservationIgnored private let session: QuestSession
    @ObservationIgnored let clock: any Clock<Duration>
    @ObservationIgnored private var judge: GrooveJudge?
    @ObservationIgnored private var isWinRecorded = false
    @ObservationIgnored let logger = Logger(subsystem: "BeatBau", category: "BattleStore")

    /// Throws `RivalScriptError` when the script breaks a rule.
    public init(
        script: RivalScript,
        player: PerformancePlayer,
        questBook: QuestBook,
        session: QuestSession,
        clock: any Clock<Duration>,
        catalog: MoveCatalog = .standard
    ) throws {
        self.battle = try Battle(
            script: script,
            guidance: Self.guidance(for: script, in: questBook),
            showsIntro: !session.hasSeenIntro(of: script.rival),
            catalog: catalog
        )
        self.player = player
        self.questBook = questBook
        self.session = session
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
            return try battle.addToAnswer(move, length: catalog.card(for: move).length)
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

    /// ▶ on the child's turn: their dancer performs the answer (Copy) at once, or the rival's phrase
    /// while the child drums (Groove), after the count-in that gets the child ready to drum.
    public func playAnswer() {
        guard canPlayAnswer else { return }
        let isGroove = battle.round.kind != .copy
        guard send(.answerSubmitted) else { return }
        do {
            try player.play(repeats: 1, countsIn: isGroove, music: music) { [weak self] end in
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

    /// After a victory: the same rival again, for more stars, from memory; it opens with "Jetzt du!".
    /// The best stars are kept.
    public func rematch() {
        guard isVictory else { return }
        player.stop()
        do {
            battle = try Battle(
                script: battle.script,
                guidance: Self.guidance(for: battle.script, in: questBook),
                showsIntro: !session.hasSeenIntro(of: battle.script.rival),
                catalog: catalog
            )
        } catch {
            logger.error("Could not start a rematch: \(error)")
            return
        }
        isWinRecorded = false
        hitBeats = []
    }

    // MARK: - Private

    /// Every performance in a battle plays the rival's world's music, fully awake.
    private var music: WorldMusic {
        WorldMusic(world: battle.script.world, layers: .all)
    }

    var isVictory: Bool {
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
            try player.play(repeats: 1, countsIn: countsIn, music: music) { [weak self] end in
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
        // The victory dance just ends: the child chooses what comes next. After the intro "Jetzt
        // du!" shows, waited on the clock (`playReady()`).
        guard isRivalsTurn else { return }
        send(.demoEnded)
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

    /// Moves the battle on, remembers an intro seen to its end (or skipped) for this launch, and
    /// records the win the moment the last round is passed.
    @discardableResult
    func send(_ event: BattleEvent) -> Bool {
        let wasIntro = battle.phase == .intro
        do {
            try battle.handle(event)
        } catch {
            logger.error("The battle ignored \(String(describing: event)): \(error)")
            return false
        }
        if wasIntro, battle.phase == .ready {
            session.markIntroSeen(of: battle.script.rival)
        }
        if let stars = battle.earnedStars, !isWinRecorded {
            isWinRecorded = true
            questBook.recordWin(battle.script.rival, stars: stars)
        }
        return true
    }
}
