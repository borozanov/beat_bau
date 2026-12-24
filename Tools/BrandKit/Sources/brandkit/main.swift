import BrandArt
import Foundation

/// `swift run brandkit` draws every picture into `build/brand` (git ignores it) and the app icon
/// into the app's asset catalog. `swift run brandkit <folder>` draws every picture into that folder
/// and leaves the app alone.
let repository = URL(filePath: #filePath).appending(path: "../../../../..").standardizedFileURL
let givenFolder = CommandLine.arguments.dropFirst().first.map { URL(filePath: $0) }

do {
    let painter = BrandPainter()
    var files = try painter.drawEverything(into: AssetFolder(url: givenFolder ?? repository.appending(path: "build/brand")))
    if givenFolder == nil {
        let appIconSet = repository.appending(path: "BeatBau/Assets.xcassets/AppIcon.appiconset")
        files += try painter.drawAppIcon(into: AssetFolder(url: appIconSet))
    }
    for file in files {
        print(file.path)
    }
} catch {
    FileHandle.standardError.write(Data("brandkit: \(error.localizedDescription)\n".utf8))
    exit(EXIT_FAILURE)
}
