import AvatarKit
import WorldKit

/// What is being danced in a battle right now, for the battle screen and the TV (F18): both read
/// these, so they always agree. All of it comes from the playhead, on the one clock.
extension BattleStore {
    /// After the win both wave, still, once the rival's dance is over: nothing plays then.
    static let wave = StageCue.dance(
        DanceBeat(move: .wave, beat: 0, isOffBeat: false, beatDuration: PerformancePlayer.beatDuration)
    )

    /// What the rival does now: its part of the intro, the phrase, its own dance after the finale
    /// (then a wave); otherwise it stands by, after a stop too (I-037): it is the host there, not
    /// the prize.
    public var rivalCue: StageCue {
        switch battle.phase {
        case .intro, .rivalDemo: cue(battle.rivalRoutine)
        case .victory where isChampionsMoment: isPlaying ? cue(battle.rivalRoutine) : Self.wave
        default: .idle
        }
    }

    /// What the child's dancer does now: its part of the intro, the answer or the rival's phrase
    /// while it performs, a wave after the win.
    public var dancerCue: StageCue {
        switch battle.phase {
        case .intro, .childPlays: cue(battle.childRoutine)
        case .victory: Self.wave
        default: .idle
        }
    }

    /// The count being danced; `nil` while stopped and during the count-in.
    public var litCount: Int? {
        guard let playhead, playhead.section == .routine else { return nil }
        return playhead.count
    }

    /// `true` in the first half of a beat while playing: the moment the beat lands.
    public var isOnBeat: Bool {
        playhead?.isOffBeat == false
    }

    /// The rival's card being danced now, so its row lights it: in the intro its two moves, then
    /// the phrase's count (again on each time it is shown).
    public var litRivalCount: Int? {
        guard let litCount else { return nil }
        switch battle.phase {
        case .intro:
            return Battle.Intro.rivalCounts.contains(litCount) ? litCount - Battle.Intro.rivalCounts.lowerBound : nil
        case .rivalDemo:
            let counts = battle.answerCounts
            return litCount < counts * battle.round.timesShown ? litCount % counts : nil
        default:
            return nil
        }
    }

    /// The answer wagon being danced now: in the intro the dancer's two counts, then the child's
    /// answer while their dancer dances it.
    public var litAnswerCount: Int? {
        guard let litCount else { return nil }
        switch battle.phase {
        case .intro:
            return Battle.Intro.dancerCounts.contains(litCount) ? litCount - Battle.Intro.dancerCounts.lowerBound : nil
        case .childPlays where battle.round.kind == .copy:
            return litCount < battle.answerCounts ? litCount : nil
        default:
            return nil
        }
    }

    /// The rival's phrase as cards, one per card (a long card, F20, once), when it shows: in the
    /// intro its two moves; in a Copy round while the battle keeps them in view
    /// (`Battle.showsRivalCards`). `nil` hides the row.
    public var rivalCards: [MoveInfo]? {
        switch battle.phase {
        case .intro:
            return battle.introMoves.map(card(for:))
        case .victory:
            return nil
        default:
            guard battle.round.kind == .copy, battle.showsRivalCards else { return nil }
            return battle.phrasePlacements.map { card(for: $0.move) }
        }
    }

    /// The rival's card being danced now, counted in `rivalCards`: a long card (F20) stays lit
    /// for both its counts.
    public var litRivalCard: Int? {
        guard let count = litRivalCount else { return nil }
        guard battle.phase == .rivalDemo else { return count }
        return battle.phrasePlacements.firstIndex { $0.counts.contains(count) }
    }

    /// The answer train's wagons: in the intro the two cards going on one per count, as if tapped;
    /// otherwise the child's answer, a long card (F20) one wagon over its pair.
    public var answerWagons: [TrainLayout.Wagon] {
        guard battle.phase == .intro else {
            return TrainLayout.wagons(of: battle.answer.routine.placements, in: 0..<battle.answerCounts)
        }
        return answerSlots.enumerated().map { count, move in
            TrainLayout.Wagon(counts: count..<(count + 1), move: move)
        }
    }

    /// The answer train's cards: in the intro the two cards going on one per count, as if tapped;
    /// otherwise the child's answer.
    public var answerSlots: [MoveID?] {
        guard battle.phase == .intro else { return battle.answer.slots }
        return battle.introMoves.enumerated().map { index, move in
            guard let litCount, litCount >= Battle.Intro.cardCounts.lowerBound + index else { return nil }
            return move
        }
    }

    /// The tray card the intro "taps" now, so a finger shows on it.
    public var introTappedMove: MoveID? {
        guard battle.phase == .intro, let litCount, Battle.Intro.cardCounts.contains(litCount) else { return nil }
        return battle.introMoves[litCount - Battle.Intro.cardCounts.lowerBound]
    }

    /// The intro's last counts: the rival and the child's dancer dance for joy.
    public var isIntroJoyful: Bool {
        guard battle.phase == .intro, let litCount else { return false }
        return Battle.Intro.joyCounts.contains(litCount)
    }

    /// The answer counts already right: ticked as the child's dancer dances them, and all of them
    /// while the rival reacts, so a child sees what they got right, not only what to fix.
    public var rightAnswerCounts: Set<Int> {
        guard battle.round.kind == .copy else { return [] }
        let right = CopyCheck.rightCounts(answer: battle.answer.slots, phrase: battle.phrase)
        switch battle.phase {
        case .childPlays:
            guard let litCount else { return [] }
            return right.filter { $0 <= litCount }
        case .reaction:
            return right
        default:
            return []
        }
    }

    /// Groove's beat dots: while the rival shows the phrase, every beat so far (that is the idea);
    /// from the child's try on, the beats the drum hit.
    public var filledBeats: Set<Int> {
        guard case .groove = battle.round.kind else { return [] }
        switch battle.phase {
        case .rivalDemo:
            return litCount.map { Set(0...$0) } ?? []
        case .childTurn, .childPlays, .reaction:
            return hitBeats
        default:
            return []
        }
    }

    /// While the rival shows the Groove phrase, a finger taps the drum on every beat: the beat being
    /// shown, so the drum sparkles for it.
    public var demoDrumBeat: Int? {
        guard case .groove = battle.round.kind, battle.phase == .rivalDemo else { return nil }
        return litCount
    }

    /// What the backdrop behind the battle should be doing right now (D16): still between
    /// phrases, otherwise the half beat being heard.
    public var sceneCue: SceneCue {
        SceneCue(at: playhead, beatDuration: PerformancePlayer.beatDuration)
    }

    /// The intro or the rival's phrase is due or playing.
    var isRivalsTurn: Bool {
        battle.phase == .intro || battle.phase == .rivalDemo
    }

    private func cue(_ routine: Routine) -> StageCue {
        routine.cue(at: playhead, beatDuration: PerformancePlayer.beatDuration)
    }
}
