import SwiftUI
import Testing
@testable import BrandArt

struct WordmarkTests {
    @Test func test_name_always_spellsBeatBau() {
        #expect(Letter.name.map(\.rawValue).joined() == "BeatBau")
    }

    /// A letter wider than it says would run into the next one.
    @Test(arguments: Letter.allCases)
    func test_path_forEveryLetter_staysInItsOwnBox(letter: Letter) {
        let box = CGRect(x: 0, y: 0, width: letter.width, height: 1).insetBy(dx: -0.001, dy: -0.001)

        #expect(box.contains(letter.path.boundingRect))
    }

    @Test func test_path_inARect_fillsTheWidthTheAspectPromises() {
        let height = 100 * (1 - WordmarkShape.strokeShare)
        let width = 100 * (WordmarkShape.aspect - WordmarkShape.strokeShare)

        let bounds = WordmarkShape().path(in: CGRect(x: 0, y: 0, width: width, height: height)).boundingRect

        #expect(abs(bounds.width - width) < 0.5)
    }
}
