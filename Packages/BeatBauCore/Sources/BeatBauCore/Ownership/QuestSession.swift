/// What one launch of the app remembers about the quest, and forgets at the next (F18): the rivals
/// whose how-to-play intro the child has seen. Never saved, on purpose: the first battle of every
/// launch shows the intro again, even against a rival beaten long ago, like the train that starts
/// empty at every launch (F11). The `QuestBook` is the saved part. One shared instance, made in
/// the composition root; every battle asks it.
@MainActor
public final class QuestSession {
    private var introSeen: Set<RivalID> = []

    public init() {}

    /// Whether this launch has shown the rival's intro to its end (or the child skipped it).
    public func hasSeenIntro(of rival: RivalID) -> Bool {
        introSeen.contains(rival)
    }

    public func markIntroSeen(of rival: RivalID) {
        introSeen.insert(rival)
    }
}
