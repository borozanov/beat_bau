import XCTest

/// UI smoke tests (R6 in docs/ROADMAP.md): build a routine by tapping cards (F8) → clear it and
/// bring it back → play → Jetzt du! → choose a dancer → relaunch starts an empty train, keeps the dancer.
///
/// Each test launches the app with an empty storage folder of its own (`-storageFolder`, see
/// `StorageDirectory` in BeatBauCore), so tests never see each other's routines or the files of
/// anyone using the simulator. The app runs in English so the checks can read the move labels.
///
/// Playback is real: the audio clock is what moves the playhead, so these tests need the
/// simulator's audio output.
final class BeatBauUITests: XCTestCase {
    /// How long the studio may take to appear after a launch.
    private static let launchTimeout: TimeInterval = 15
    /// How long after pressing play the count-in may take to start.
    private static let startTimeout: TimeInterval = 5
    /// A count-in (4 beats) and one pass of the 8-count at 90 BPM last 8 s; the rest is slack
    /// for a busy CI machine.
    private static let performanceTimeout: TimeInterval = 8 + 15

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - Build

    @MainActor
    func test_tapTrayCards_whenTrainHasRoom_fillsCountsInOrder() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())

        // Act
        add("card-clap", in: app)
        add("card-jump", in: app)
        add("card-clap", in: app)

        // Assert
        XCTAssertEqual(slotValues(in: app), ["Clap", "Jump", "Clap", "", "", "", "", ""])
    }

    @MainActor
    func test_tapTrayCard_whenTrainIsFull_keepsItsCards() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        for _ in 1...8 {
            add("card-clap", in: app)
        }

        // Act
        add("card-jump", in: app)

        // Assert
        XCTAssertEqual(slotValues(in: app), Array(repeating: "Clap", count: 8))
    }

    @MainActor
    func test_clearAll_thenTappedAgain_emptiesTrainThenBringsCardsBack() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        add("card-clap", in: app)
        add("card-jump", in: app)
        let clearAll = element("clearAll", in: app)

        // Act
        clearAll.tap()
        let slotsAfterClear = slotValues(in: app)
        let labelAfterClear = clearAll.label
        clearAll.tap()

        // Assert
        XCTAssertEqual(slotsAfterClear, Array(repeating: "", count: 8))
        XCTAssertEqual(labelAfterClear, "Bring the cards back")
        XCTAssertEqual(slotValues(in: app), ["Clap", "Jump", "", "", "", "", "", ""])
    }

    // MARK: - Play

    @MainActor
    func test_play_withCardOnTrain_countsInThenStopsAtTheEnd() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        add("card-jump", in: app)
        let play = element("play", in: app)

        // Act
        play.tap()

        // Assert
        XCTAssertTrue(
            element("countInNumber", in: app).waitForExistence(timeout: Self.startTimeout),
            "The count-in never appeared, so the audio clock didn't start"
        )
        XCTAssertTrue(
            waitUntil(play, matches: "label == %@", "Play", timeout: Self.performanceTimeout),
            "Playback didn't stop at the end of the routine"
        )
    }

    // MARK: - Jetzt du!

    @MainActor
    func test_nowYou_whenOpened_dancesRoutineThenOffersPlay() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        add("card-clap", in: app)

        // Act
        element("nowYou", in: app).tap()

        // Assert
        XCTAssertTrue(
            waitUntil(element("beatCounter", in: app), matches: "label MATCHES %@", "[1-8]", timeout: Self.startTimeout),
            "The beat counter never counted"
        )
        XCTAssertTrue(
            element("nowYouPlay", in: app).waitForExistence(timeout: Self.performanceTimeout),
            "The play button never came back after the routine"
        )
    }

    @MainActor
    func test_close_inNowYou_returnsToStudio() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        element("nowYou", in: app).tap()
        let close = element("nowYouClose", in: app)
        XCTAssertTrue(close.waitForExistence(timeout: Self.launchTimeout), "Jetzt du! didn't open")

        // Act
        close.tap()

        // Assert
        XCTAssertTrue(
            waitUntil(close, matches: "exists == false", timeout: Self.launchTimeout),
            "Jetzt du! didn't close"
        )
    }

    // MARK: - Relaunch

    @MainActor
    func test_relaunch_afterEditing_startsEmptyTrainAndKeepsDancer() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        add("card-clap", in: app)
        add("card-jump", in: app)
        element("slot-1", in: app).tap()  // takes the clap off again, so count 1 is empty
        element("repeat", in: app).tap()
        chooseDancer("avatar-dog", color: "color-ocean", in: app)

        // Act
        app.terminate()
        app.launch()
        waitForStudio(app)

        // Assert
        XCTAssertEqual(
            studioState(in: app),
            StudioState(slots: ["", "", "", "", "", "", "", ""], repeatCount: "1", dancer: "Dog, Blue")
        )
    }

    // MARK: - Helpers

    private struct StudioState: Equatable {
        let slots: [String]
        let repeatCount: String
        /// The stage's dancer button reads out who dances, in which colour.
        let dancer: String
    }

    /// A folder name the app accepts: letters, digits and `-` only.
    private func newStorageFolder() -> String {
        "smoke-\(UUID().uuidString)"
    }

    @MainActor
    private func launchApp(storageFolder: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-storageFolder", storageFolder,
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US",
        ]
        app.launch()
        waitForStudio(app)
        return app
    }

    @MainActor
    private func waitForStudio(_ app: XCUIApplication) {
        XCTAssertTrue(
            element("card-clap", in: app).waitForExistence(timeout: Self.launchTimeout),
            "The studio didn't appear"
        )
    }

    @MainActor
    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// Taps a tray card, which adds it to the first free count (F8).
    @MainActor
    private func add(_ card: String, in app: XCUIApplication) {
        element(card, in: app).tap()
    }

    /// Opens the dancer picker from the stage, picks an avatar and a colour, and closes it.
    @MainActor
    private func chooseDancer(_ avatar: String, color: String, in app: XCUIApplication) {
        element("dancer", in: app).tap()
        let avatarCard = element(avatar, in: app)
        XCTAssertTrue(avatarCard.waitForExistence(timeout: Self.launchTimeout), "The dancer picker didn't open")
        avatarCard.tap()
        element(color, in: app).tap()
        let close = element("dancerPickerClose", in: app)
        close.tap()
        XCTAssertTrue(
            waitUntil(close, matches: "exists == false", timeout: Self.launchTimeout),
            "The dancer picker didn't close"
        )
    }

    /// Each slot's accessibility value: the move's label, or "" for an empty slot.
    @MainActor
    private func slotValues(in app: XCUIApplication) -> [String] {
        (1...8).map { slot in
            element("slot-\(slot)", in: app).value as? String ?? ""
        }
    }

    @MainActor
    private func studioState(in app: XCUIApplication) -> StudioState {
        StudioState(
            slots: slotValues(in: app),
            repeatCount: element("repeat", in: app).value as? String ?? "",
            dancer: element("dancer", in: app).value as? String ?? ""
        )
    }

    /// Waits until `element` matches the predicate, for at most `timeout` seconds.
    @MainActor
    private func waitUntil(
        _ element: XCUIElement,
        matches format: String,
        _ arguments: Any...,
        timeout: TimeInterval
    ) -> Bool {
        let expectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: format, argumentArray: arguments),
            object: element
        )
        return XCTWaiter().wait(for: [expectation], timeout: timeout) == .completed
    }
}
