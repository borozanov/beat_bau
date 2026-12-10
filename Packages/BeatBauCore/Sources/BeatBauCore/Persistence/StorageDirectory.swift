import Foundation

/// Where the app keeps its files: `Application Support/` on the device.
///
/// UI tests launch the app with `-storageFolder <name>`. Its files then live in
/// `Application Support/UITests/<name>/`, so each test starts empty, never touches the files of
/// a child using the same simulator or device, and finds its own files again when it relaunches
/// with the same name. Without the argument nothing changes.
public enum StorageDirectory {
    public static let launchArgument = "-storageFolder"
    static let testsFolder = "UITests"
    static let maximumNameLength = 64

    /// - Parameters:
    ///   - base: the normal location; `URL.applicationSupportDirectory` in the app.
    ///   - arguments: the process's launch arguments.
    /// - Returns: the test folder inside `base` if `arguments` names a valid one, otherwise
    ///   `base`. A valid name has only letters, digits, `-` and `_`, so it can't point outside
    ///   `base`.
    public static func resolve(base: URL, arguments: [String]) -> URL {
        guard let name = testFolderName(in: arguments) else { return base }
        return base
            .appending(path: testsFolder, directoryHint: .isDirectory)
            .appending(path: name, directoryHint: .isDirectory)
    }

    /// The valid test folder `arguments` name, or `nil`: the app then uses the child's own files.
    static func testFolderName(in arguments: [String]) -> String? {
        guard let flag = arguments.firstIndex(of: launchArgument),
              arguments.indices.contains(flag + 1)
        else { return nil }
        let name = arguments[flag + 1]
        return isValid(name) ? name : nil
    }

    private static func isValid(_ name: String) -> Bool {
        (1...maximumNameLength).contains(name.count)
            && name.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }
    }
}
