import AvatarKit

/// What is being danced in a battle right now, for the battle screen and the TV (F18): both read
/// these, so they always agree. All of it comes from the playhead, on the one clock.
extension BattleStore {
    /// What the rival does now: its show-off or phrase while it performs, otherwise it stands by.
    public var rivalCue: StageCue {
        isRivalsTurn ? battle.rivalRoutine.cue(at: playhead, beatDuration: PerformancePlayer.beatDuration) : .idle
    }

    /// What the child's dancer does now: the answer or the rival's phrase while it performs.
    public var dancerCue: StageCue {
        battle.phase == .childPlays
            ? battle.childRoutine.cue(at: playhead, beatDuration: PerformancePlayer.beatDuration)
            : .idle
    }

    /// The count being danced; `nil` while stopped and during the count-in.
    public var litCount: Int? {
        guard let playhead, playhead.section == .routine else { return nil }
        return playhead.count
    }

    /// The answer count matching what is danced now, so the answer train lights it: the count of
    /// the rival's phrase (again on each time it is shown) or of the child's answer. `nil` during
    /// the show-off, after the phrase and while stopped.
    public var litAnswerCount: Int? {
        guard let litCount, battle.phase != .intro else { return nil }
        let counts = battle.answerCounts
        let danced = battle.phase == .rivalDemo ? counts * battle.round.timesShown : counts
        guard litCount < danced else { return nil }
        return litCount % counts
    }

    /// `true` in the first half of a beat while playing: the moment the beat lands.
    public var isOnBeat: Bool {
        playhead?.isOffBeat == false
    }

    /// The rival's show-off or phrase is due or playing.
    var isRivalsTurn: Bool {
        battle.phase == .intro || battle.phase == .rivalDemo
    }
}
