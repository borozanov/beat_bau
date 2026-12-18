// swift-tools-version: 6.0
import PackageDescription

/// BeatBauCore: the app's platform-neutral logic (models, timing, persistence, stores).
/// It builds and tests on a plain Mac (`swift test`), so unit tests need no simulator.
/// iOS-only parts (audio engine, display link, views) stay in the app target.
/// See docs/ARCHITECTURE.md §3 and §11.
let package = Package(
    name: "BeatBauCore",
    platforms: [
        .iOS(.v17),
        // So `swift test` runs natively on the Mac and on CI's macOS runners.
        .macOS(.v14),
    ],
    products: [
        .library(name: "BeatBauCore", targets: ["BeatBauCore"]),
    ],
    dependencies: [
        .package(path: "../AvatarKit"),
        .package(path: "../WorldKit"),
    ],
    targets: [
        .target(
            name: "BeatBauCore",
            dependencies: ["AvatarKit", "WorldKit"],
            swiftSettings: sharedSwiftSettings
        ),
        .testTarget(
            name: "BeatBauCoreTests",
            dependencies: ["BeatBauCore"],
            path: "Tests/Unit",
            swiftSettings: sharedSwiftSettings
        ),
    ]
)

/// Matches the app target's settings (Approachable Concurrency, member import visibility).
var sharedSwiftSettings: [SwiftSetting] {
    [
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .enableUpcomingFeature("MemberImportVisibility"),
    ]
}
