// swift-tools-version: 6.0
import PackageDescription

/// AvatarKit: everything about how the dancer looks and moves.
/// The app talks to it only through `StageCue`, the catalogs and `AvatarView`.
/// See docs/ARCHITECTURE.md §4.
let package = Package(
    name: "AvatarKit",
    defaultLocalization: "de",
    platforms: [
        .iOS(.v17),
        // Only so `swift test` runs natively on the Mac; the app ships on iOS only.
        .macOS(.v14),
    ],
    products: [
        .library(name: "AvatarKit", targets: ["AvatarKit"]),
    ],
    targets: [
        .target(name: "AvatarKit", resources: [.process("Resources")]),
        .testTarget(name: "AvatarKitTests", dependencies: ["AvatarKit"]),
    ]
)
