// swift-tools-version: 6.0
import PackageDescription

/// WorldKit: everything about how a world looks and sounds (D16, F22): the world vocabulary,
/// the backdrops and the world sounds. The app talks to it through the world IDs, `WorldMusic`
/// and the views; it knows nothing of AvatarKit, routines, stops or progress.
/// See docs/ARCHITECTURE.md §3 and docs/worlds_plan.md §6.
let package = Package(
    name: "WorldKit",
    defaultLocalization: "de",
    platforms: [
        .iOS(.v17),
        // Only so `swift test` runs natively on the Mac; the app ships on iOS only.
        .macOS(.v14),
    ],
    products: [
        .library(name: "WorldKit", targets: ["WorldKit"]),
    ],
    targets: [
        .target(name: "WorldKit", resources: [.process("Resources")], swiftSettings: sharedSwiftSettings),
        .testTarget(name: "WorldKitTests", dependencies: ["WorldKit"], swiftSettings: sharedSwiftSettings),
    ]
)

/// Matches the app target's settings (Approachable Concurrency, member import visibility), as
/// BeatBauCore does.
var sharedSwiftSettings: [SwiftSetting] {
    [
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableUpcomingFeature("InferIsolatedConformances"),
        .enableUpcomingFeature("MemberImportVisibility"),
    ]
}
