import XCTest

/// UI smoke tests (R6 in docs/ROADMAP.md): build a routine by tapping cards (F8) → clear it and
/// bring it back → play → Jetzt du! → choose a dancer → relaunch starts an empty train, keeps the dancer.
/// The jungle (F18, F21): its map opens only the Copy stop; the Copy stop passed opens the Groove
/// stop; the way on to Ice stays closed; with Rex beaten Ice's island opens Ice, and back in the
/// jungle every step is open; the dino and the penguin locked until won, their maps opened from the
/// picker; a won dino picked and kept after a relaunch. The place (F22): the
/// jungle picked in the dancer picker and kept after a relaunch. The overworld (F23): the first
/// screen, the jungle open with the dancer on it and Ice closed, Ice open once Rex is beaten; the
/// studio opens from its island and goes home again. The Show (F24): the jungle's practice field
/// open from the start beside the closed Groove stop; a dance danced there ticks its stone; its
/// dancer picker leaves out the places. Candy (F25): its island opens Candy once the penguin is
/// beaten; the gingerbread man locked until won, his map opened from the picker. Clouds (F16): the
/// same for its island, once the gingerbread man is beaten, and for the unicorn.
///
/// The app opens on the overworld. `launchApp` taps the studio's island, as a child does, so the
/// studio's tests start in the studio; the maps' tests start on the overworld (`launchToOverworld`)
/// and open a world from its island.
///
/// Each test launches the app with an empty storage folder of its own (`-storageFolder`, see
/// `StorageDirectory` in BeatBauCore), so tests never see each other's routines or the files of
/// anyone using the simulator. The app runs in English so the checks can read the move labels.
///
/// Playback is real: the audio clock is what moves the playhead, so these tests need the
/// simulator's audio output.
final class BeatBauUITests: XCTestCase {
    /// How long the first screen may take to be ready for taps after a launch, the splash included;
    /// also how long a cover may take to open or close.
    private static let launchTimeout: TimeInterval = 15
    /// How long after pressing play (or opening Jetzt du!) playback may take to start.
    private static let startTimeout: TimeInterval = 5
    /// How many slow drags may bring a dancer's card into view in the picker's row.
    private static let rowDrags = 4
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
    /// Rex's first phrase (the Copy stop of `WorldScript.jungle`): the moves, and their cards' English labels.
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

    // MARK: - The overworld (F23)

    /// At the first launch the jungle is open and the dancer stands on it; Ice and the fog can't be
    /// tapped yet.
    @MainActor
    func test_overworld_atLaunch_opensTheJungleAndKeepsIceClosed() {
        // Arrange / Act
        let app = launchToOverworld(storageFolder: newStorageFolder())

        // Assert
        let jungle = element("island-jungle", in: app)
        XCTAssertTrue(jungle.isEnabled, "The jungle's island isn't open")
        XCTAssertEqual(jungle.value as? String, "you are here")
        XCTAssertFalse(element("island-ice", in: app).isEnabled, "Ice's island opened too early")
        XCTAssertFalse(element("island-fog", in: app).isEnabled, "The fog can be tapped")
    }

    /// `-questSeed dino` counts Rex as beaten: the jungle shows its star, and Ice is open with the
    /// dancer on it.
    @MainActor
    func test_overworld_afterRexWasBeaten_opensIce() {
        // Arrange / Act
        let app = launchToOverworld(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "dino"])

        // Assert
        let ice = element("island-ice", in: app)
        XCTAssertTrue(ice.isEnabled, "Ice's island isn't open")
        XCTAssertEqual(ice.value as? String, "you are here")
        XCTAssertEqual(element("island-jungle", in: app).value as? String, "done, 1 star")
    }

    /// A world's map closes back onto the overworld (F23).
    @MainActor
    func test_worldMapClose_returnsToTheOverworld() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())
        openWorldMap(in: app)
        let copy = element("step-copy", in: app)

        // Act
        element("worldMapClose", in: app).tap()

        // Assert
        XCTAssertTrue(
            waitUntil(copy, matches: "exists == false", timeout: Self.launchTimeout),
            "The map didn't close"
        )
        XCTAssertTrue(element("island-jungle", in: app).isHittable, "The overworld isn't back")
    }

    /// The stage's map button takes the child home: the studio closes and the overworld shows again.
    @MainActor
    func test_home_fromTheStudio_returnsToTheOverworld() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder())
        let card = element("card-clap", in: app)

        // Act
        element("home", in: app).tap()

        // Assert
        XCTAssertTrue(
            waitUntil(card, matches: "exists == false", timeout: Self.launchTimeout),
            "The studio didn't close"
        )
        XCTAssertTrue(element("island-studio", in: app).isHittable, "The overworld isn't back")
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
        openStudio(app)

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
        openStudio(app)

        // Assert
        openDancerPicker(in: app)
        XCTAssertTrue(element("place-jungle", in: app).isSelected, "The jungle wasn't kept")
    }

    // MARK: - The jungle and its battles (F18, F21)

    @MainActor
    func test_worldMap_atTheStart_opensOnlyTheCopyStop() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())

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
        let app = launchToOverworld(storageFolder: newStorageFolder())
        openWorldMap(in: app)
        let finish = winCopyStop(in: app)
        XCTAssertEqual(
            element("victory", in: app).label, "Done!",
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

    /// A stone passed is kept for good (I-045): the app is closed the moment the stop is won, without
    /// its ✓, and the next launch still has the tick, the stars and the Groove stop open.
    @MainActor
    func test_relaunch_afterTheCopyStopWasPassed_keepsItAndTheNextStop() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())
        openWorldMap(in: app)
        winCopyStop(in: app)

        // Act
        app.terminate()
        app.launch()
        waitForOverworld(app)
        openWorldMap(in: app)

        // Assert
        XCTAssertEqual(element("step-copy", in: app).value as? String, "done, 3 stars")
        XCTAssertTrue(element("step-groove", in: app).isEnabled, "The Groove stop closed again")
    }

    /// A quick double tap on the X during the intro skips it and stays in the battle: the X rests
    /// while "Jetzt du!" shows (I-028). Without that, the second tap closed the battle.
    @MainActor
    func test_battleClose_doubleTappedDuringTheIntro_staysInTheBattle() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())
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

    // MARK: - The Show (F24)

    /// The Show is a practice field beside the path: open from the start, while the Groove stop
    /// and the finale wait for the Copy stop.
    @MainActor
    func test_worldMap_atTheStart_opensTheShowBesideTheClosedPath() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())

        // Act
        openWorldMap(in: app)

        // Assert
        let show = element("step-show", in: app)
        XCTAssertTrue(show.isEnabled, "The Show isn't open at the start")
        XCTAssertEqual(show.value as? String, "", "The Show reads as done before any dance")
        XCTAssertFalse(element("step-groove", in: app).isEnabled, "The Groove stop opened too early")
    }

    /// ▶ shows once a card is on the train; the first dance danced to its end ticks the Show's
    /// stone on the map, and wakes nothing (D20).
    @MainActor
    func test_show_whenADanceIsDancedToItsEnd_ticksItsStone() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())
        openWorldMap(in: app)
        openShow(in: app)
        let play = element("showPlay", in: app)
        XCTAssertFalse(play.isEnabled, "▶ showed on an empty train")
        add("card-stomp", in: app)
        add("card-jump", in: app)
        // The jump is one long wagon over counts 3 and 4, named by its first count.
        let wagons = ["slot-1", "slot-2", "slot-3"].map { element($0, in: app).value as? String ?? "" }
        XCTAssertEqual(wagons, ["Stomp", "", "Jump"])

        // Act
        play.tap()
        XCTAssertTrue(
            waitUntil(play, matches: "label == %@", "Stop", timeout: Self.startTimeout),
            "The dance didn't start"
        )
        XCTAssertTrue(
            waitUntil(play, matches: "label == %@", "Dance your dance", timeout: Self.performanceTimeout),
            "The dance never ended"
        )
        element("showClose", in: app).tap()

        // Assert
        let show = element("step-show", in: app)
        XCTAssertTrue(
            waitUntil(show, matches: "value == %@", "done", timeout: Self.launchTimeout),
            "Back on the map, the Show's stone has no tick"
        )
        XCTAssertFalse(element("step-groove", in: app).isEnabled, "The Show opened a stop on the path")
    }

    /// Who dances in the Show is the child's dancer, picked there as in the studio; the world is
    /// the place, so the picker shows no places.
    @MainActor
    func test_showDancerPicker_leavesOutThePlaces() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())
        openWorldMap(in: app)
        openShow(in: app)

        // Act
        element("showDancer", in: app).tap()

        // Assert
        XCTAssertTrue(
            element("dancerPickerClose", in: app).waitForExistence(timeout: Self.launchTimeout),
            "The dancer picker didn't open"
        )
        XCTAssertTrue(element("color-ocean", in: app).exists, "The picker's colours are missing")
        XCTAssertFalse(element("place-jungle", in: app).exists, "The Show's picker offers places")
    }

    /// Ice is shown from the start, but the way on stays closed until Rex is beaten (F21).
    @MainActor
    func test_worldMap_atTheStart_keepsTheWayToIceClosed() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder())

        // Act
        openWorldMap(in: app)

        // Assert
        let nextWorld = element("nextWorld", in: app)
        XCTAssertTrue(nextWorld.exists && !nextWorld.isEnabled, "The way to Ice isn't there, or opened too early")
    }

    /// `-questSeed dino` counts Rex as beaten: Ice's island opens Ice, the next world, asleep with
    /// only its Copy stop open (F21, F23).
    @MainActor
    func test_worldMap_afterRexWasBeaten_opensIce() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "dino"])

        // Act
        openWorldMap("island-ice", in: app)

        // Assert
        XCTAssertEqual(element("step-finale", in: app).label, "Dance-Off with the penguin")
        XCTAssertFalse(element("step-groove", in: app).isEnabled, "Ice's Groove stop opened too early")
    }

    /// `-questSeed penguin` counts Rex and the penguin as beaten: Candy's island opens Candy, with
    /// only its Copy stop open and the way to Clouds closed (F25).
    @MainActor
    func test_worldMap_afterThePenguinWasBeaten_opensCandy() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "penguin"])

        // Act
        openWorldMap("island-candy", in: app)

        // Assert
        XCTAssertEqual(element("step-finale", in: app).label, "Dance-Off with the gingerbread man")
        XCTAssertFalse(element("step-groove", in: app).isEnabled, "Candy's Groove stop opened too early")
        let nextWorld = element("nextWorld", in: app)
        XCTAssertTrue(nextWorld.exists && !nextWorld.isEnabled, "The way to Clouds isn't there, or opened too early")
    }

    /// `-questSeed gingerbread` counts the first three champions as beaten: Clouds' island opens
    /// Clouds, the last world, with only its Copy stop open and no world after it (F16).
    @MainActor
    func test_worldMap_afterTheGingerbreadManWasBeaten_opensClouds() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "gingerbread"])

        // Act
        openWorldMap("island-clouds", in: app)

        // Assert
        XCTAssertEqual(element("step-finale", in: app).label, "Dance-Off with the unicorn")
        XCTAssertFalse(element("step-groove", in: app).isEnabled, "Clouds' Groove stop opened too early")
        XCTAssertFalse(element("nextWorld", in: app).exists, "There is a world after Clouds")
    }

    /// Back from Ice in the jungle, with Rex beaten: every stop stays open to play again, and the
    /// finale shows its stars.
    @MainActor
    func test_previousWorld_fromIce_showsTheJungleWithEveryStepOpen() {
        // Arrange
        let app = launchToOverworld(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "dino"])
        openWorldMap("island-ice", in: app)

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
        tapDancer("avatar-dino", in: app)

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
        tapDancer("avatar-penguin", in: app)

        // Assert
        let finale = element("step-finale", in: app)
        XCTAssertTrue(finale.waitForExistence(timeout: Self.launchTimeout), "No map opened")
        XCTAssertEqual(finale.label, "Dance-Off with Rex")
    }

    /// The gingerbread man is Candy's champion (F25): locked though Rex and the penguin are beaten,
    /// and his card opens Candy, where he can be won.
    @MainActor
    func test_lockedGingerbreadMan_whenCandyIsOpen_opensCandysMap() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "penguin"])
        element("dancer", in: app).tap()
        let gingerbreadMan = element("avatar-gingerbread", in: app)
        XCTAssertTrue(gingerbreadMan.waitForExistence(timeout: Self.launchTimeout), "The dancer picker didn't open")
        XCTAssertEqual(gingerbreadMan.value as? String, "win it from the gingerbread man")

        // Act
        tapDancer("avatar-gingerbread", in: app)

        // Assert
        let finale = element("step-finale", in: app)
        XCTAssertTrue(finale.waitForExistence(timeout: Self.launchTimeout), "No map opened")
        XCTAssertEqual(finale.label, "Dance-Off with the gingerbread man")
    }

    /// The unicorn is Clouds' champion (F16): locked though every other champion is beaten, and its
    /// card opens Clouds, where it can be won.
    @MainActor
    func test_lockedUnicorn_whenCloudsIsOpen_opensCloudsMap() {
        // Arrange
        let app = launchApp(storageFolder: newStorageFolder(), extraArguments: ["-questSeed", "gingerbread"])
        element("dancer", in: app).tap()
        let unicorn = element("avatar-unicorn", in: app)
        XCTAssertTrue(unicorn.waitForExistence(timeout: Self.launchTimeout), "The dancer picker didn't open")
        XCTAssertEqual(unicorn.value as? String, "win it from the unicorn")

        // Act
        tapDancer("avatar-unicorn", in: app)

        // Assert
        let finale = element("step-finale", in: app)
        XCTAssertTrue(finale.waitForExistence(timeout: Self.launchTimeout), "No map opened")
        XCTAssertEqual(finale.label, "Dance-Off with the unicorn")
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
        openStudio(app)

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

    /// Launches the app and opens the studio from its island, as a child does.
    @MainActor
    private func launchApp(storageFolder: String, extraArguments: [String] = []) -> XCUIApplication {
        let app = launchToOverworld(storageFolder: storageFolder, extraArguments: extraArguments)
        openStudio(app)
        return app
    }

    /// Launches the app and waits on the overworld, its first screen (F23).
    @MainActor
    private func launchToOverworld(storageFolder: String, extraArguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = launchArguments(storageFolder: storageFolder) + extraArguments
        app.launch()
        waitForOverworld(app)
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

    /// From the jungle's map: plays its Copy stop and copies Rex's phrase right, up to the win's ✓,
    /// which it returns.
    @MainActor
    @discardableResult
    private func winCopyStop(in app: XCUIApplication) -> XCUIElement {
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
        return finish
    }

    /// Each answer wagon's accessibility value: the move's label, or "" for an empty wagon.
    @MainActor
    private func answerValues(count: Int, in app: XCUIApplication) -> [String] {
        (1...count).map { wagon in
            element("answer-\(wagon)", in: app).value as? String ?? ""
        }
    }

    /// Waits until the studio's island can take a tap. The overworld is built under the launch
    /// splash (F10), so its islands exist a few seconds before the splash goes, and a tap made then
    /// is lost (I-023).
    @MainActor
    private func waitForOverworld(_ app: XCUIApplication) {
        XCTAssertTrue(
            waitUntil(element("island-studio", in: app), matches: "hittable == true", timeout: Self.launchTimeout),
            "The overworld didn't appear"
        )
    }

    /// Opens the studio from its island on the overworld and waits until a tray card can take a tap.
    @MainActor
    private func openStudio(_ app: XCUIApplication) {
        waitForOverworld(app)
        element("island-studio", in: app).tap()
        XCTAssertTrue(
            waitUntil(element("card-clap", in: app), matches: "hittable == true", timeout: Self.launchTimeout),
            "The studio didn't open"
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
        tapDancer(avatar, in: app)
        element(color, in: app).tap()
        closeDancerPicker(in: app)
    }

    /// Opens a world's map from its island on the overworld (the jungle's by default) and waits until
    /// its first stone shows.
    @MainActor
    private func openWorldMap(_ island: String = "island-jungle", in app: XCUIApplication) {
        element(island, in: app).tap()
        XCTAssertTrue(
            element("step-copy", in: app).waitForExistence(timeout: Self.launchTimeout),
            "The world's map didn't open"
        )
    }

    /// Opens the world's Show from its stone on the map (F24) and waits until its tray takes taps.
    @MainActor
    private func openShow(in app: XCUIApplication) {
        element("step-show", in: app).tap()
        XCTAssertTrue(
            waitUntil(element("card-stomp", in: app), matches: "hittable == true", timeout: Self.launchTimeout),
            "The Show didn't open"
        )
    }

    /// Taps a dancer's card in the picker. The row scrolls sideways; XCUITest's own scrolling drags
    /// the half-height sheet up instead (since F23 the picker opens over the studio's cover), so its
    /// tap misses. Like a finger, this drags the row along slowly until the card shows, then taps.
    @MainActor
    private func tapDancer(_ avatar: String, in app: XCUIApplication) {
        let card = element(avatar, in: app)
        for _ in 0..<Self.rowDrags where !card.isHittable {
            let row = card.frame.midY
            let origin = app.coordinate(withNormalizedOffset: .zero)
            let start = origin.withOffset(CGVector(dx: app.frame.width * 0.8, dy: row))
            let end = origin.withOffset(CGVector(dx: app.frame.width * 0.2, dy: row))
            start.press(forDuration: 0.1, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.3)
        }
        card.tap()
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
