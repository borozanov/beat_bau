import Foundation

/// `-questSeed <rival>`: UI tests start with that rival beaten (F18). A UI test can't win Groove,
/// whose taps are judged on the audio clock, so it seeds the win to reach what comes after it
/// (the dino in the picker, a relaunch). Honoured only together with a valid `-storageFolder`, so
/// it only ever touches a test's own files, never a child's progress.
public enum QuestSeed {
    public static let launchArgument = "-questSeed"

    /// The rival to count as beaten, or `nil`: no seed, no test folder, or no such rival.
    public static func rival(in arguments: [String]) -> RivalID? {
        guard StorageDirectory.testFolderName(in: arguments) != nil,
              let flag = arguments.firstIndex(of: launchArgument),
              arguments.indices.contains(flag + 1)
        else { return nil }
        let name = arguments[flag + 1]
        return OwnedAvatars.rivals.first { $0.rival.rawValue == name }?.rival
    }
}
