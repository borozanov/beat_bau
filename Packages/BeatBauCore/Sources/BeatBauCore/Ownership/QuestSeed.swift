import Foundation

/// `-questSeed <rival>`: UI tests start with that rival beaten (F18), and every champion before it,
/// since worlds open in order (F25). A UI test can't win Groove, whose taps are judged on the audio
/// clock, so it seeds the wins to reach what comes after them (the dino in the picker, Candy, a
/// relaunch). Honoured only together with a valid `-storageFolder`, so it only ever touches a
/// test's own files, never a child's progress.
public enum QuestSeed {
    public static let launchArgument = "-questSeed"

    /// The rivals to count as beaten, in path order: the named one and every one before it. None
    /// without a seed or a test folder, or for a rival the path doesn't have.
    public static func rivals(in arguments: [String]) -> [RivalID] {
        guard StorageDirectory.testFolderName(in: arguments) != nil,
              let flag = arguments.firstIndex(of: launchArgument),
              arguments.indices.contains(flag + 1)
        else { return [] }
        let name = arguments[flag + 1]
        let path = OwnedAvatars.rivals.map(\.rival)
        guard let seeded = path.firstIndex(where: { $0.rawValue == name }) else { return [] }
        return Array(path[...seeded])
    }
}
