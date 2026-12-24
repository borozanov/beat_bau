// swift-tools-version: 6.0
import PackageDescription

/// BrandKit: draws BeatBau's app icon and store graphics from the app's own dancers and
/// colours (R5). A Mac command-line tool; the app never links it.
/// `Sources/BrandArt/Theme.swift` is a symbolic link to the app's `Theme.swift`, so the graphics
/// use the same colours. See docs/ARCHITECTURE.md §3.
let package = Package(
    name: "BrandKit",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(path: "../../Packages/AvatarKit"),
        // Only for a test: who is a starter and may ride in a banner.
        .package(path: "../../Packages/BeatBauCore"),
    ],
    targets: [
        .target(name: "BrandArt", dependencies: ["AvatarKit"]),
        .executableTarget(name: "brandkit", dependencies: ["BrandArt"]),
        .testTarget(name: "BrandArtUnitTests", dependencies: ["BrandArt"], path: "Tests/Unit"),
        .testTarget(name: "BrandArtIntegrationTests", dependencies: ["BrandArt", "BeatBauCore"], path: "Tests/Integration"),
    ]
)
