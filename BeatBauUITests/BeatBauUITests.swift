import XCTest

/// UI smoke tests (R6 in docs/ROADMAP.md): build a routine by tapping cards (F8) → clear it and
/// bring it back → play → Jetzt du! → choose a dancer → relaunch starts an empty train, keeps the dancer.
/// The jungle (F18, F21): its map opens only the Copy stop; the Copy stop passed opens the Groove
/// stop; the way on to Ice stays closed; with Rex beaten the stage opens Ice, and back in the jungle
/// every step is open; the dino and the penguin locked until won, their maps opened from the
/// picker; a won dino picked and kept after a relaunch. The place (F22): the
/// jungle picked in the dancer picker and kept after a relaunch.
///
/// Each test launches the app with an empty storage folder of its own (`-storageFolder`, see
/// `StorageDirectory` in BeatBauCore), so tests never see each other's routines or the files of
/// anyone using the simulator. The app runs in English so the checks can read the move labels.
///
/// Playback is real: the audio clock is what moves the playhead, so these tests need the
/// simulator's audio output.
final class BeatBauUITests: XCTestCase {
    /// How long the studio may take to be ready for taps after a launch, the splash included.
    private static let launchTimeout: TimeInterval = 15
    /// How long after pressing play (or opening Jetzt du!) playback may take to start.
    private static let startTimeout: TimeInterval = 5
    /// A count-in (4 beats) and one pass of the 8-count at 90 BPM: 8 s on the audio clock.
    private static let routineDuration: TimeInterval = 8
    /// The audio clock reads up to one audio buffer (about 10 ms) ahead of what was rendered,
    /// so a routine can end a little before `routineDuration` has passed.
    private static let audioClockLead: TimeInterval = 0.1
    /// The routine, plus slack for a busy CI machine.
    private static let performanceTimeout: TimeInterval = routineDuration + 15
    /// Opening a battle to the child's turn: Rex's intro (a count-in and one 8-count), "Jetzt du!"
    /// (2 s), then his phrase (one 8-count), plus slack.
    private static let battleTurnTimeout: TimeInterval = 2 * routineDuration + 20
    /// From ▶ on a right answer to the next round: the child's performance, Rex's reaction (2 s),
    /// plus slack.
    private static let nextRoundTimeout: TimeInterval = routineDuration + 2 + 20
    /// "Jetzt du!" after the intro (2 s), plus slack.
    private static let nowYouTimeout: TimeInterval = 2 + 10
    /// Rex's first phrase (`RivalScript.dino`, round 1): the moves, and their cards' English labels.
    private static let rexFirstPhrase = ["stomp", "clap", "stomp", "clap"]
    private static let rexFirstPhraseLabels = ["Stomp", "Clap", "Stomp", "Clap"]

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
        add("card-sway", in: app)
        add("card-clap", in: app)

        // Assert
        XCTAssertEqual(slotValues(in: app), ["Clap", "Sway", "Clap", "", "", "", "", ""])
    }

    /// The wave is a long card (F20): one wagon over counts 1 and 2.
    @MainActor
    func test_tapWave_whenTrainIsEmpty_coversCountsOneAndTwoInOneWagon() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())

        // Act
        add("card-wave", in: app)

        // Assert
        let wagon = element("slot-1", in: app)
        XCTAssertEqual("\(wagon.label): \(wagon.value as? String ?? "")", "Counts 1 and 2: Wave")
    }

    /// Tapping a long wagon takes the whole card off: both counts are empty wagons again (F20).
    @MainActor
    func test_tapWaveWagon_whenOnTrain_leavesEightEmptyWagons() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        add("card-wave", in: app)

        // Act
        element("slot-1", in: app).tap()

        // Assert
        let emptyWagons = (1...8).filter { slot in
            let wagon = element("slot-\(slot)", in: app)
            return wagon.exists && (wagon.value as? String ?? "").isEmpty
        }
        XCTAssertEqual(emptyWagons.count, 8)
    }

    @MainActor
    func test_tapTrayCard_whenTrainIsFull_keepsItsCards() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        for _ in 1...8 {
            add("card-clap", in: app)
        }

        // Act
        add("card-sway", in: app)

        // Assert
        XCTAssertEqual(slotValues(in: app), Array(repeating: "Clap", count: 8))
    }

    @MainActor
    func test_clearAll_thenTappedAgain_emptiesTrainThenBringsCardsBack() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        add("card-clap", in: app)
        add("card-sway", in: app)
        let clearAll = element("clearAll", in: app)

        // Act
        clearAll.tap()
        let slotsAfterClear = slotValues(in: app)
        let labelAfterClear = clearAll.label
        clearAll.tap()

        // Assert
        XCTAssertEqual(slotsAfterClear, Array(repeating: "", count: 8))
        XCTAssertEqual(labelAfterClear, "Bring the cards back")
        XCTAssertEqual(slotValues(in: app), ["Clap", "Sway", "", "", "", "", "", ""])
    }

    // MARK: - Play

    /// Only an audio clock that runs the whole routine turns play into stop, then back into play,
    /// and no sooner than the routine lasts. The count-in on screen isn't checked here: it shows
    /// for under 3 s, less than a busy CI machine needs between a tap and its next look at the
    /// screen (I-023). `BeatClockTests` cover the count-in.
    @MainActor
    func test_play_withCardOnTrain_playsWholeRoutineThenStops() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        add("card-jump", in: app)
        let play = element("play", in: app)
        let pressedAt = Date()

        // Act
        play.tap()

        // Assert
        XCTAssertTrue(
            waitUntil(play, matches: "label == %@", "Stop", timeout: Self.startTimeout),
            "Playback didn't start"
        )
        XCTAssertTrue(
            waitUntil(play, matches: "label == %@", "Play", timeout: Self.performanceTimeout),
            "Playback didn't stop at the end of the routine"
        )
        XCTAssertGreaterThanOrEqual(
            Date().timeIntervalSince(pressedAt),
            Self.routineDuration - Self.audioClockLead,
            "Playback stopped before the routine was over, so the audio clock didn't run it"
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

    // MARK: - The place (F22)

    @MainActor
    func test_relaunch_afterJunglePicked_keepsThePlace() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        openDancerPicker(in: app)
        element("place-jungle", in: app).tap()
        closeDancerPicker(in: app)

        // Act
        app.terminate()
        app.launch()
        waitForStudio(app)

        // Assert
        openDancerPicker(in: app)
        XCTAssertTrue(element("place-jungle", in: app).isSelected, "The jungle wasn't kept")
    }

    // MARK: - The jungle and its battles (F18, F21)

    @MainActor
    func test_worldMap_atTheStart_opensOnlyTheCopyStop() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())

        // Act
        openWorldMap(in: app)

        // Assert
        XCTAssertTrue(element("step-copy", in: app).isEnabled, "The Copy stop isn't open")
        XCTAssertFalse(element("step-groove", in: app).isEnabled, "The Groove stop opened too early")
        XCTAssertFalse(element("step-finale", in: app).isEnabled, "The finale opened too early")
    }

    /// The Copy stop is one round: copied right, it's passed, its ✓ closes it back onto the map, and
    /// the Groove stop opens. The Groove stop and the finale can't be played here, because a UI test
    /// can't drum on the audio clock (Groove is covered by `GrooveJudgeTests` and `BattleStoreTests`).
    @MainActor
    func test_copyStop_whenPassed_opensTheGrooveStop() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        openWorldMap(in: app)
        element("step-copy", in: app).tap()
        waitForChildsTurn(in: app)
        for move in Self.rexFirstPhrase {
            element("battleCard-\(move)", in: app).tap()
        }
        XCTAssertEqual(answerValues(count: Self.rexFirstPhrase.count, in: app), Self.rexFirstPhraseLabels)
        element("battlePlay", in: app).tap()
        let finish = element("finishBattle", in: app)
        XCTAssertTrue(
            finish.waitForExistence(timeout: Self.nextRoundTimeout),
            "The stop wasn't passed: the copied phrase didn't win it"
        )
        XCTAssertEqual(
            element("victory", in: app).label, "Done! Rex's jungle wakes up",
            "A passed stop read as if Rex were won (I-037)"
        )

        // Act
        finish.tap()

        // Assert
        let groove = element("step-groove", in: app)
        XCTAssertTrue(
            waitUntil(groove, matches: "enabled == true", timeout: Self.launchTimeout),
            "Back on the map, the Groove stop didn't open"
        )
        XCTAssertEqual(element("step-copy", in: app).value as? String, "done, 3 stars")
    }

    /// A quick double tap on the X during the intro skips it and stays in the battle: the X rests
    /// while "Jetzt du!" shows (I-028). Without that, the second tap closed the battle.
    @MainActor
    func test_battleClose_doubleTappedDuringTheIntro_staysInTheBattle() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        openWorldMap(in: app)
        element("step-copy", in: app).tap()
        let close = element("battleClose", in: app)
        let nowYou = element("battleNowYou", in: app)
        XCTAssertTrue(
            waitUntil(close, matches: "hittable == true", timeout: Self.launchTimeout),
            "The battle didn't open"
        )

        // Act
        close.doubleTap()

        // Assert: "Jetzt du!" came and went, and the battle is still open.
        XCTAssertTrue(
            nowYou.waitForExistence(timeout: Self.startTimeout),
            "No \"Jetzt du!\": the X didn't skip the intro, or the double tap closed the battle"
        )
        XCTAssertTrue(
            waitUntil(nowYou, matches: "exists == false", timeout: Self.nowYouTimeout),
            "\"Jetzt du!\" never went away"
        )
        XCTAssertTrue(close.exists, "The double tap closed the battle")
    }

    /// Ice is shown from the start, but the way on stays closed until Rex is beaten (F21).
    @MainActor
    func test_worldMap_atTheStart_keepsTheWayToIceClosed() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())

        // Act
        openWorldMap(in: app)

        // Assert
        let nextWorld = element("nextWorld", in: app)
        XCTAssertTrue(nextWorld.exists && !nextWorld.isEnabled, "The way to Ice isn't there, or opened too early")
    }

    /// `-questSeed dino` counts Rex as beaten: the stage's button now opens Ice, the next world,
    /// asleep with only its Copy stop open (F21).
    @MainActor
    func test_worldMap_afterRexWasBeaten_opensIce() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "dino"])

        // Act
        openWorldMap(in: app)

        // Assert
        XCTAssertEqual(element("step-finale", in: app).label, "Dance-Off with the penguin")
        XCTAssertFalse(element("step-groove", in: app).isEnabled, "Ice's Groove stop opened too early")
    }

    /// Back from Ice in the jungle, with Rex beaten: every stop stays open to play again, and the
    /// finale shows its stars.
    @MainActor
    func test_previousWorld_fromIce_showsTheJungleWithEveryStepOpen() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "dino"])
        openWorldMap(in: app)

        // Act
        element("previousWorld", in: app).tap()

        // Assert
        let finale = element("step-finale", in: app)
        XCTAssertTrue(
            waitUntil(finale, matches: "label == %@", "Dance-Off with Rex", timeout: Self.launchTimeout),
            "The jungle's map didn't come back"
        )
        XCTAssertTrue(element("step-groove", in: app).isEnabled, "The Groove stop isn't open")
        XCTAssertEqual(finale.value as? String, "done, 1 star")
    }

    @MainActor
    func test_dancerPicker_withoutAWin_showsTheDinoLocked() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())

        // Act
        element("dancer", in: app).tap()

        // Assert
        let dino = element("avatar-dino", in: app)
        XCTAssertTrue(dino.waitForExistence(timeout: Self.launchTimeout), "The dancer picker didn't open")
        XCTAssertEqual(dino.value as? String, "win it from Rex")
    }

    @MainActor
    func test_lockedDino_whenTapped_opensTheJungleMap() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        element("dancer", in: app).tap()
        let dino = element("avatar-dino", in: app)
        XCTAssertTrue(dino.waitForExistence(timeout: Self.launchTimeout), "The dancer picker didn't open")

        // Act
        dino.tap()

        // Assert
        XCTAssertTrue(
            element("step-copy", in: app).waitForExistence(timeout: Self.launchTimeout),
            "The jungle's map didn't open"
        )
    }

    /// `-questSeed dino` counts Rex as beaten (a UI test can't win Groove). The relaunch leaves the
    /// seed out, so only the saved win can keep the dino.
    /// The penguin is Ice's champion: locked, and while Ice is closed its card opens the jungle, the
    /// way there (F21).
    @MainActor
    func test_lockedPenguin_beforeRexIsBeaten_opensTheJungleMap() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        element("dancer", in: app).tap()
        let penguin = element("avatar-penguin", in: app)
        XCTAssertTrue(penguin.waitForExistence(timeout: Self.launchTimeout), "The dancer picker didn't open")
        XCTAssertEqual(penguin.value as? String, "win it from the penguin")

        // Act
        penguin.tap()

        // Assert
        let finale = element("step-finale", in: app)
        XCTAssertTrue(finale.waitForExistence(timeout: Self.launchTimeout), "No map opened")
        XCTAssertEqual(finale.label, "Dance-Off with Rex")
    }

    @MainActor
    func test_relaunch_afterDinoWasWonAndPicked_keepsTheDino() {
        // Arrange
        let storageFolder = newStorageFolder()
        let app = launchApp(storageFolder: storageFolder, extraArguments: ["-questSeed", "dino"])
        chooseDancer("avatar-dino", color: "color-leaf", in: app)

        // Act
        app.terminate()
        app.launchArguments = launchArguments(storageFolder: storageFolder)
        app.launch()
        waitForStudio(app)

        // Assert
        XCTAssertEqual(element("dancer", in: app).value as? String, "Dino, Green")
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
    private func launchApp(storageFolder: String, extraArguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = launchArguments(storageFolder: storageFolder) + extraArguments
        app.launch()
        waitForStudio(app)
        return app
    }

    private func launchArguments(storageFolder: String) -> [String] {
        [
            "-storageFolder", storageFolder,
            "-AppleLanguages", "(en)",
            "-AppleLocale", "en_US",
        ]
    }

    /// Waits until the battle's tray takes taps: the intro is over and Rex has danced his phrase.
    @MainActor
    private func waitForChildsTurn(in app: XCUIApplication) {
        XCTAssertTrue(
            waitUntil(element("battleCard-stomp", in: app), matches: "enabled == true", timeout: Self.battleTurnTimeout),
            "The child's turn never came"
        )
    }

    /// Each answer wagon's accessibility value: the move's label, or "" for an empty wagon.
    @MainActor
    private func answerValues(count: Int, in app: XCUIApplication) -> [String] {
        (1...count).map { wagon in
            element("answer-\(wagon)", in: app).value as? String ?? ""
        }
    }

    /// Waits until a tray card can take a tap. The studio is built under the launch splash (F10),
    /// so its cards exist a few seconds before the splash goes, and a tap made then is lost (I-023).
    @MainActor
    private func waitForStudio(_ app: XCUIApplication) {
        XCTAssertTrue(
            waitUntil(element("card-clap", in: app), matches: "hittable == true", timeout: Self.launchTimeout),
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
        openDancerPicker(in: app)
        element(avatar, in: app).tap()
        element(color, in: app).tap()
        closeDancerPicker(in: app)
    }

    /// Opens the jungle's map from Rex's face on the stage and waits until its first stone shows.
    @MainActor
    private func openWorldMap(in app: XCUIApplication) {
        element("worldMap", in: app).tap()
        XCTAssertTrue(
            element("step-copy", in: app).waitForExistence(timeout: Self.launchTimeout),
            "The world's map didn't open"
        )
    }

    /// Opens the dancer picker from the stage and waits until it shows.
    @MainActor
    private func openDancerPicker(in app: XCUIApplication) {
        element("dancer", in: app).tap()
        XCTAssertTrue(
            element("dancerPickerClose", in: app).waitForExistence(timeout: Self.launchTimeout),
            "The dancer picker didn't open"
        )
    }

    @MainActor
    private func closeDancerPicker(in app: XCUIApplication) {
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
