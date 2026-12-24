# BeatBau — Issues and TODO

> **This document is kept up to date.** Every finding from a review, every known defect
> and every accepted shortcut gets an entry here. Fixing one updates its status and records
> the commit that fixed it.
>
> - **IDs are permanent** (`I-001`, `I-002`, …). Never reuse or renumber one.
> - A fix commit says `Fixes I-0xx`; the entry then records that commit (a commit can't contain
>   its own hash, so this happens in the next commit).
> - **Status:** `open` · `in progress` · `done` (with commit) · `won't fix` (with reason).
> - **Severity:** `medium` (can lose a child's work or break a planned step) · `low` · `test` (test quality).
> - Architecture decisions live in `docs/ARCHITECTURE.md` §12, not here.
> - **Paths** are as they were when an entry was written. #8 moved the platform-neutral code
>   from `BeatBau/` to `Packages/BeatBauCore/Sources/BeatBauCore/` (same subfolders;
>   `CardDragState` is in `Studio/`, its gesture stayed in `BeatBau/Views/CardDrag.swift`) and
>   the unit tests to `Packages/BeatBauCore/Tests/Unit/`. Reading audio notifications stayed in
>   the app (`BeatBau/Audio/AudioSessionEvent+Notification.swift`, tests in `BeatBauTests/Platform/`).
>
> Last updated: 2026-12-24 (I-045: a world's Dance-Off replayed the two stones before it, so the quest looked reset; fixed on `bugfix/i045_finale_repeats_stops`. I-046: a win could overwrite a good `quest.json` that couldn't be read at launch; fixed on `bugfix/i046_unread_quest_file`). Before that, the same day (I-044: a docs check after F16: the README, device check 50 and this list behind the last merges; corrected on `docs/i044_kept_docs_check`; I-035, I-040, I-041, I-042 and I-043 recorded as done). Before that, the same day (I-043: a dancer's ears, antenna, bobble or hands were cut off at the edge of its space in a jump or a sway; found and fixed with F16 on `feature/f16_unicorn_clouds`). Before that, the same day (I-042: with Reduce Motion the worlds' backdrops still jumped on every half beat; found and fixed with F25 on `feature/f25_candy_world`). Before that, the same day (I-041: the small highlights in the dino's and the penguin's eyes are square; found and fixed with F25 on `feature/f25_candy_world`). Before that, 2026-12-19 (I-040: a docs check after F21: README and device checks 31 and 34 still described the app before the worlds; fixed on `docs/i040_readme_check`. The merges recorded: I-037 in #59, I-039 in #61). Before that, the same day (I-039: the penguin's clap looks chopped, its flippers flipping round, and its waddle isn't much of a dance; fixed on `bugfix/i039_penguin_flippers_and_waddle`. I-038 done, merged in #60). Before that, the same day (I-038: the penguin looks like a person in a penguin costume, its legs and body human; reshaped on `bugfix/i038_penguin_less_human`). Before that, the same day (I-037: a passed stop ends like the finale, so the champion looks won; fixed on `bugfix/i037_stop_win_not_champion`). Before that, 2026-12-18 (I-036 done, merged in #55). Before that, 2026-12-16 (I-036: after the win, a rematch, a Roar card that does nothing and both dancers on the stage; fixed on `bugfix/i036_victory_one_finish`). Before that, 2026-12-15 (I-035: a docs check after F20: the spin's old one-beat turn in three documents, merges not recorded, F20 missing from the project summary; fixed on `docs/i035_kept_docs_check`. The merges recorded: I-031 in #42, I-034 in #50). Before that, 2026-12-14 (I-034: the cat's and the dog's clothes, and the children's, have no outline, so sleeves run into the dress or T-shirt; fixed on `bugfix/i034_clothes_outlines`). Before that, the same day (I-033: the sway leans too little, so it barely reads as a lean to the side; fixed on `bugfix/i033_sway_leans_further`). Before that, the same day (I-032: the UI smoke tests fail now and then on CI, so `main` goes red on most merges; logged, cause not yet found). Before that, 2026-12-13 (I-031: commits and pull requests credited Claude, so Claude showed as a contributor on the owner's GitHub; stopped on `bugfix/i031_no_ai_credit`). Before that, 2026-12-12 (I-030: the drum round never gets easier, so a child who can't keep the beat can't finish the battle; planned, not built). Before that, 2026-12-11 (the merges recorded: I-026 in #33, I-027 and I-028 in #34 with F18, I-029 in #35). Before that, the same day (I-029: the dino's body and legs had no outline, so they ran into each other; fixed on `bugfix/i029_dino_outlines`). Before that, the same day (I-028: a quick second tap on the battle's X after skipping Rex's intro closed the battle; fixed on `feature/f18_quest_vertical_slice`). Before that, the same day (I-027: a stomp didn't finish in its count, so after a jump nothing stamped; fixed on `feature/f18_quest_vertical_slice`). Before that, 2026-12-10 (I-026: a docs check; I-016 to I-020 added to the overview, the merges of I-021, I-022, I-023 and I-025 recorded, I-023 done). Before that, the same day (I-025: a leg swung forward lost its depth under the hip; found and fixed with F14, the dino's roar). Before that, the same day (I-024: the audio code uses APIs the iOS 27 and tvOS 27 SDKs deprecate; found in the Apple TV research, for after the alpha). Before that, 2026-12-09 (I-023: UI smoke tests tap under the launch splash and can miss the count-in, fixed on `bugfix/i023_ui_smoke_timing`)

## Overview

| ID | Severity | Status | Area | Title | Source |
|---|---|---|---|---|---|
| I-001 | medium | done | Persistence | A new enum case in a saved type makes older builds set the whole routine aside | Review AV-2 (M1) |
| I-002 | medium | done | Persistence | Set-aside files are never recovered, even when a later build can read them | Review AV-2 (M2) |
| I-003 | medium | done | Persistence | A store that can't load still autosaves over the file outside the launch bootstrap | Review AV-2 (M3) |
| I-004 | low | done | Persistence | `unsupportedVersion` is reported for versions that aren't newer | Review AV-2 (L1) |
| I-005 | low | done | Persistence | The reason a file was set aside isn't logged | Review AV-2 (L2) |
| I-006 | low | done | Persistence | A non-string v0 colour makes the whole v0 routine unreadable | Review AV-2 (L3) |
| I-007 | low | done | Docs | `DancerSelection.resolved()` uses `AvatarCatalog`, which §10 doesn't allow for Models | Review AV-2 (L4) |
| I-008 | low | won't fix | Dancer | An older build overwrites a newer build's dancer choice on the next skin tap | Review AV-2 (L5) |
| I-009 | test | done | Tests | Two `#expect`s combine several checks with `&&` | Review AV-2 (T1) |
| I-010 | test | done | Tests | A damaged dancer file is only tested at the planner level, not on disk | Review AV-2 (T2) |
| I-011 | low | done | Repo | `xcuserdata/…/xcschememanagement.plist` is tracked and changes on every Xcode run | Noticed during AV-1 |
| I-012 | low | done | Studio | A drag the system cancels leaves the floating card on screen | README known limitations (Phase 1 B) |
| I-013 | medium | done | Audio | Unplugging headphones moves the music to the loudspeaker; an audio reset leaves the app silent | Phase 1 C |
| I-014 | medium | in progress | Audio | The audio session is activated on the main thread (device warning; can freeze the UI and delay the first play) | Device run, 2026-12-07 |
| I-015 | low | done | Studio | The train's counts and the tray's cards look the same, so a child can't tell where cards go from cards to take | Device run, 2026-12-08 |
| I-016 | low | done | Avatar | Dances feel rushed and the spin is unreadable | Phase 1 hardening, 2026-12-08 |
| I-017 | low | done | Build | Two Swift 6 warnings: keyframe closures capture a non-Sendable `Self.Type` | Phase 1 hardening, 2026-12-08 |
| I-018 | low | done | Avatar | Clapping hands vanish behind the sleeves; the spin looks like a flat card | Device run (iPhone 18 Pro recording), 2026-12-08 |
| I-019 | low | done | Avatar | The spin doesn't look fun yet | Phase 1 hardening, 2026-12-08 |
| I-020 | low | done | Avatar | The face squashes flat as the dancer turns | Phase 1 hardening, 2026-12-08 |
| I-021 | low | done | Studio | The tap-to-fill flight jumps on take-off and pops on landing, and feels slow | User feedback, 2026-12-09 |
| I-022 | medium | in progress | Audio | The audio engine is built on the main thread at launch; a stalled audio server freezes the UI, then the app aborts | Simulator run, 2026-12-09 |
| I-023 | test | done | UI tests | UI smoke tests tap under the launch splash, and can miss the count-in on a busy CI machine | CI runs 48382152084 and 48385177751, local runs, 2026-12-09 |
| I-024 | low | open | Audio | The audio code uses APIs that the iOS 27 and tvOS 27 SDKs deprecate | Apple TV research, 2026-12-10 (`docs/apple-tv.md` §3) |
| I-025 | low | done | Avatar | A leg swung forward loses its depth, so a turn doesn't show the step | Building F14 (the dino's roar), 2026-12-10 |
| I-026 | low | done | Docs | Kept documents out of date: issues missing from the overview, merges not recorded, a removed code name, a stale summary | Docs check, 2026-12-10 |
| I-027 | low | done | Avatar | A stomp doesn't finish in its count: after a jump nothing stamps, before another move the raised foot never comes down | Owner's play-test of F18, 2026-12-11 |
| I-028 | low | done | Battle | A quick second tap on the X after skipping Rex's intro closes the battle | Simulator run of F18, 2026-12-11 |
| I-029 | low | done | Avatar | The dino's body and legs have no outline, so the body runs into the legs and the legs into each other | Owner's look at the dino, 2026-12-11 |
| I-030 | medium | open | Battle | The drum round never gets easier, so a child who can't keep the beat can't finish the battle or win the dino | Owner's test with 3-year-olds and the positioning research, 2026-12-12 |
| I-031 | medium | done | Repo | Commits and pull requests credit Claude, so Claude shows as a contributor on the owner's GitHub | Owner, 2026-12-13 |
| I-032 | medium | open | UI tests | The UI smoke tests fail now and then on CI, a different test each time, so `main` goes red on most merges | CI runs on `main` since #34; review of #44, 2026-12-14 |
| I-033 | low | done | Avatar | The sway leans too little: the dancer should lean further towards the side | Owner, 2026-12-14 |
| I-034 | low | done | Avatar | The cat's dress and the dog's T-shirt have no outline, so the sleeves run into the clothes; the boy's and girl's clothes the same | Owner, 2026-12-14 |
| I-035 | low | done | Docs | Kept documents out of date after F20: the spin's old one-beat turn, Rex's old phrase, merges not recorded, F20 missing from the project summary | Docs check, 2026-12-15 |
| I-036 | low | done | Battle | After the win the screen offers a rematch, a Roar card that does nothing when tapped, and both dancers, so it isn't clear the battle is over | Owner's play-test, 2026-12-16 |
| I-037 | medium | done | Battle | A passed stop ends like the finale: a 5-6-7-8, then the champion dances happily, so it looks won when it isn't | Owner's play-test of Ice, 2026-12-19 |
| I-038 | low | done | Avatar | The penguin looks like a person in a penguin costume: long legs that bend at the knee, shoulders, and flippers that bend at the elbow | Owner, 2026-12-19 |
| I-039 | low | done | Avatar | The penguin's clap looks chopped, its stiff flippers flipping round in one frame, and its waddle isn't much of a penguin dance | Owner, 2026-12-19 |
| I-040 | low | done | Docs | README and two device checks still describe the app from before the worlds (F21): the penguin "everyone's", Rex's face opening the battle, the architecture map without the worlds' files | Docs check, 2026-12-19 |
| I-041 | low | done | AvatarKit | The small highlights in the dino's and the penguin's eyes are square | Found while drawing the gingerbread man (F25) |
| I-042 | medium | done | WorldKit | With Reduce Motion the worlds' backdrops still jump on every half beat | Found while building Candy's backdrop (F25) |
| I-043 | low | done | AvatarKit | A dancer's ears, antenna, bobble or hands are cut off at the edge of its space in a jump or a sway | Found while drawing the unicorn (F16) |
| I-044 | low | in progress | Docs | Kept documents behind the merges of F24, F25, F16 and R5: the README without Clouds on the overworld and without the Show's files, five merged fixes still "in progress", the ROADMAP naming merged branches | Docs check, 2026-12-24 |
| I-045 | medium | in progress | Quest | The Dance-Off replays the two stones just passed, so the quest looks as if it started over | Owner's play-test, 2026-12-24 |
| I-046 | medium | in progress | Persistence | If `quest.json` can't be read at launch, the next win overwrites it and every earlier win is gone | Found while checking I-045 |

---

## Review AV-2 + A — 2026-12-07

Scope: `mvp/av-1-avatarkit..mvp/av-2-dancer` (4 commits, 27 files). Nothing here breaks
today's behaviour. Security, memory and performance: nothing found.

### I-001 · medium · done — A new enum case in a saved type makes older builds set the whole routine aside
- **Resolution (done, `d3b7190`):** `RepeatCount` decodes leniently (unknown → ×1); rule "Evolving a saved format" added to §9 and to project.md.
- **Where:** `BeatBau/Models/Routine.swift` (`RepeatCount: Int, Codable` decodes strictly), `BeatBau/Persistence/StorageBootstrap.swift` (`StoragePlanner` sets aside anything that fails to decode).
- **Scenario:** Step D adds `RepeatCount.endless`. A tester saves a routine with ∞, then installs an older TestFlight build. The older build can't decode the repeat count, so the launch bootstrap sets the **whole routine** aside and the child sees an empty train.
- **Fix:** a rule in `docs/ARCHITECTURE.md` §9, plus a test: a new case in a persisted enum either bumps `schemaVersion`, or the type decodes leniently (unknown value → a documented default). Decide before step D.

### I-002 · medium · done — Set-aside files are never recovered
- **Resolution (done, `6c828c7`):** The planner restores the newest readable kept copy when there is no current file; it never replaces a current file.
- **Where:** `BeatBau/Persistence/StorageBootstrap.swift`. Nothing reads `*.unreadable-*.json` back.
- **Scenario:** newer build → older build (the newer routine is set aside) → newer build again. The newer build could read the set-aside file but starts with an empty routine anyway. The work is kept on disk but lost to the child.
- **Fix:** at launch, if `routine.json` (or `dancer.json`) is missing and a set-aside file of that kind is now readable, restore the newest one. Add this as a planner case with unit tests and one on-disk test.

### I-003 · medium · done — A store that can't load still autosaves over the file outside the launch bootstrap
- **Resolution (done, `6e38763`):** The repositories set an unreadable file aside on load and throw `UnreadableFileKept`; the next save writes a new file.
- **Where:** `StudioStore.init` / `DancerStore.init` (catch the load error and start fresh), `JSONRoutineRepository.load` / `JSONDancerRepository.load`.
- **Scenario:** the bootstrap fails (a disk error, which is logged), or a file goes bad while the app is running. The store starts fresh, and its next autosave replaces the unreadable file. This is documented as a known limit in §9.
- **Fix:** the repositories set an unreadable file aside on load (reusing `StorageBootstrap.asideURL`) and return `nil`, so a later save can never overwrite it. Update §9.

### I-004 · low · done — `unsupportedVersion` is reported for versions that aren't newer
- **Resolution (done, `d30a575`):** `FileFormatError.newerVersion` vs `.invalidVersion`.
- **Where:** `BeatBau/Persistence/FileFormat.swift`, `RoutineFileCodec.decode`, `DancerFileCodec.decode` (`version ?? 0`).
- **Scenario:** `schemaVersion: 0`, a negative value, or a dancer file without a version all log "newer version", which misleads debugging.
- **Fix:** rename it to `unknownVersion(found:newestSupported:)`, or split it into `newerVersion` and `invalidVersion`.

### I-005 · low · done — The reason a file was set aside isn't logged
- **Resolution (done, `d30a575`):** `.setAside(file, SetAsideReason)`; the reason is logged.
- **Where:** `StoragePlanner.plan` turns the decode `Result` into `.setAside` and drops the error.
- **Fix:** carry the error in the action (`.setAside(file, reason:)`) and log it when applying.

### I-006 · low · done — A non-string v0 colour makes the whole v0 routine unreadable
- **Resolution (done, `419d9ab`):** The legacy colour decodes leniently (a value that isn't text → no colour).
- **Where:** `RoutineFileCodec` decodes `LegacyColor.characterColor` as `String?` strictly.
- **Scenario:** only a hand-edited v0 file can hit this (the PoC always wrote a valid string), but the cards would be lost over a cosmetic field.
- **Fix:** if the colour can't be decoded, treat it as `nil`.

### I-007 · low · done — `DancerSelection.resolved()` breaks a §10 rule
- **Resolution (done, `04f261f`):** §10 allows Models read-only `AvatarCatalog` lookups.
- **Where:** `BeatBau/Models/DancerSelection.swift` uses `AvatarCatalog`; `docs/ARCHITECTURE.md` §10 lets Models use only the AvatarKit vocabulary.
- **Fix:** add `AvatarCatalog` (read-only lookups) to the Models row in §10. Moving the logic would only spread it out.

### I-008 · low · won't fix — An older build overwrites a newer build's dancer choice
- **Resolution (won't fix, `04f261f`):** Documented in §9 as accepted downgrade behaviour.
- **Where:** `DancerStore.init` resolves an unknown avatar to the starter in memory; the next `setSkin` saves that.
- **Scenario:** this only happens after going back to an older build.
- **Decision:** document it in §9 and don't change the code. The behaviour is acceptable, and preventing it would cost more than it's worth.

### I-009 · test · done — Two `#expect`s combine several checks with `&&`
- **Resolution (done, `3d4f8a4`):** Golden-file format test; the bootstrap test reads the kept file at its known name.
- **Where:** `BeatBauTests/Unit/RoutineFileCodecTests.swift` (`test_encode_whenRoutine_writesVersionOneWithoutColour`), `BeatBauTests/Integration/StorageBootstrapTests.swift` (`test_run_whenRoutineIsDamaged_nextSaveDoesNotTouchKeptFile`).
- **Why:** a failure doesn't say which part broke, and it goes against "one logical assertion per test".
- **Fix:** compare one whole value (for example the sorted list of file names, or a decoded struct), or split into separate tests.

### I-010 · test · done — A damaged dancer file isn't tested on disk
- **Resolution (done, `3d4f8a4`):** Two on-disk tests for a damaged `dancer.json`.
- **Where:** `BeatBauTests/Integration/StorageBootstrapTests.swift` covers only the damaged routine.
- **Fix:** add an on-disk test: a damaged `dancer.json` is kept aside and the app starts with the starter dancer.

---

## Housekeeping

### I-011 · low · done — A per-user Xcode file is tracked in git
- **Resolution (done, `c212411`):** `git rm --cached`; the file stays on disk.
- **Where:** `BeatBau.xcodeproj/xcuserdata/vasil.xcuserdatad/xcschemes/xcschememanagement.plist`, committed in the initial commit even though `.gitignore` lists `xcuserdata/`.
- **Effect:** it shows as modified after every Xcode run and is noise in a public repo.
- **Fix:** `git rm --cached` the file (it stays on disk) in a housekeeping commit.

---

## Phase 1 hardening

### I-012 · low · done — A drag the system cancels leaves the floating card on screen
- **Resolution (done, `8dec389`):** a `@GestureState` flag (SwiftUI resets it on cancel) calls `CardDragState.cancel(move:origin:)`, which ends only that card's drag. Covered by 6 unit tests in `CardDragStateTests`.
- **Where:** `BeatBau/Views/CardDragState.swift`.
- **Scenario:** a system gesture, an alert or going to the background mid-drag. `onEnded` never runs, so the floating card, the faded slot and the hover highlight stayed until the next drag.
- **Not verifiable in the simulator:** it can't cancel a touch. README device check 11 covers it on a real device.

### I-013 · medium · done — Unplugging headphones moves the music to the loudspeaker; an audio reset leaves the app silent
- **Resolution (done, `b3b7c9a`):** `AudioTransport` handles the system's audio notifications through a pure `AudioSessionEvent` and its response policy: stop on interruption, output lost or configuration change; rebuild the engine and player on a media services reset; never resume by itself. 17 unit tests.
- **Where:** `BeatBau/Audio/AudioTransport.swift`, `BeatBau/Audio/AudioSessionEvent.swift`.
- **Scenario:** headphones were unplugged mid-routine and the engine kept playing out of the speaker. After a media services reset, the engine and player objects were invalid and playback failed until the app relaunched.
- **Not verifiable in the simulator:** it can't produce these events. README device check 5 covers them.

### I-014 · medium · in progress — The audio session is activated on the main thread
- **Status (in progress, code fix `982018a`, merged in #7):** built; the response rules and `StudioStore.prepareAudio()` are unit-tested, but activating off the main thread can only be checked on a device, so it stays `in progress` until the check below is done (M1.2 in `docs/ROADMAP.md`).
- **Where:** `BeatBau/Audio/AudioTransport.swift` (`setCategory` + `setActive(true)` in `startEngineIfNeeded`, reached from `prepare()` at launch and from `start(clock:)`).
- **Seen as:** on the iPhone 17 Pro, `AVAudioSession … This method can lead to UI unresponsiveness if called on the main thread`.
- **Effect:** activation blocks while the system routes audio (longer with Bluetooth), which can freeze the UI briefly and delay the first count-in click (device check 2).
- **Fix:** `prepare()` is async and activates off the main actor (`activate(options:)` on iOS 27, a background thread before that). After an interruption ends, a configuration change or an audio reset, the transport gets ready again in the background. `start(clock:)` keeps a logged main-thread fallback.
- **Still to verify:** on the device, the warning no longer appears at launch or after a call (README device checks 2 and 5).
- **Update (I-022):** building and starting the engine blocked the main thread too, so the whole warm-up now runs off the main actor, and `start(clock:)` no longer has the main-thread fallback: a play that comes early waits for the warm-up.

### I-016 · low · done — Dances feel rushed and the spin is unreadable
- **Status (done, `d8e91df`, merged in #15):** unit-tested in AvatarKit and BeatBauCore; checked by eye on the simulator at 84, 90 and 100 BPM.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rendering/AvatarView.swift` (`beatSpring`), `Motion/StandardMotion.swift` (`spin`).
- **Seen as:** every move snaps and then stands still; the spin is a fast flicker and it isn't clear what the dancer does.
- **Cause:** a fixed spring (`response 0.2, damping 0.55`) reached each pose in about 120 ms and then held still for the rest of the 300 ms half-beat (at 100 BPM), whatever the tempo. The spin went 0° → 360° on the beat and 360° → 0° on the off-beat: two full turns per beat (about 8 turns a second), the second one backwards.
- **Fix:** `Performer.transition(for:by:)` gives each pose a half-beat duration (from `beatDuration`) and a curve: an accent move (clap, jump, stomp, shake) eases out of the beat, everything else eases in and out. The spin faces away on the beat (180°) and front on the off-beat (360°); `Pose.continuingSpin(after:)` keeps every turn going forward, so it is one full turn per beat in one direction.
- **Fix, part 2 (calmer for children):** each move goes all the way out on the beat but only 45% of the way back on the off-beat (`offBeatReturn` in `StandardMotion.swift`), so a card reads as one action per beat. The studio tempo also went from 100 to 90 BPM (D11 in `docs/ROADMAP.md`). Jump and spin are hand-tuned: the jump still lands between jumps, the spin keeps its whole turn with calmer arms. A test keeps every joint's swing per half-beat at 90° or less (the old clap swung 170°).

### I-017 · low · done — Two Swift 6 warnings: keyframe closures capture a non-Sendable `Self.Type`
- **Status (done, `53b3161`, merged in #15):** clean build without warnings.
- **Where:** `BeatBau/Views/BeatTrainView.swift` (`fullTrainShake`), `BeatBau/Views/DancerPickerView.swift` (`pickedBounce`).
- **Seen as:** `Capture of non-Sendable type 'Self.Type' in an isolated closure [#SendableMetatypes]`.
- **Cause:** both were generic `extension View` helpers; their `keyframeAnimator` closures captured the generic view type.
- **Fix:** each is now a concrete private `ViewModifier`; the extension methods only apply it, so call sites and behaviour are unchanged.

### I-018 · low · done — Clapping hands vanish behind the sleeves; the spin looks like a flat card
- **Status (done, `3fc37fe`, merged in #15):** the clap bug came from I-016's calmer off-beat. Unit-tested; checked in renders of all five dancers on the Mac and on the phone.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Motion/StandardMotion.swift` (`clap`), `Rendering/ChildDrawing.swift`, `DogDrawing.swift`, `CatDrawing.swift` (sleeve drawn over the hand), `Rendering/CharacterFigure.swift` (spin).
- **Seen as:** on the iPhone 18 Pro (recording 2026-12-08), the girl's hands disappear on every off-beat of the clap; the spin squashes the whole dancer to a sliver and flips it.
- **Cause:** the off-beat clap pose (45% back towards "open") folds the forearm up along the upper arm, and each arm's sleeve is drawn last, over its own hand. The spin scales the whole picture by cos(spin), down to 8% wide.
- **Fix:** a clap "open" pose with the hands apart and clear of the sleeves; the sleeve is drawn before the forearm and hand. The spin turns the skeleton instead of the picture: the body keeps at least 65% of its width (it has depth), the limbs close in towards the middle, and the far arm is drawn behind the body (`Turn`).

### I-019 · low · done — The spin doesn't look fun yet
- **Status (done, `33440cb`, merged in #15):** Unit-tested; checked in renders on the Mac and on the phone.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rig/Pose.swift`, `Motion/StandardMotion.swift` (`spin`), `Rendering/CharacterFigure.swift`.
- **Seen as:** with I-018 the spin reads as a turn, but nothing says "whee!": it looks like a slow rotation, not a twirl.
- **Fix:** a swirl of soft streaks circles the dancer at the waist and the knees while it spins, passing behind the body and in front of it. It is a pose value (`Pose.swirl`, 0–1) that only the spin sets, so it fades in and out with the move and stays on through back-to-back spins. Hidden with Reduce Motion.

### I-020 · low · done — The face squashes flat as the dancer turns
- **Status (done, `d99e4e3`, merged in #15):** Unit-tested; checked in renders of all five dancers from 0° to 180°.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rig/Turn.swift`, `Rendering/CharacterFigure.swift` (Bau), `ChildDrawing.swift`, `DogDrawing.swift`, `CatDrawing.swift`.
- **Seen as:** after I-018 the body turns with depth, but the head is squashed into an oval with the eyes and smile squeezed together, then the face pops off at 90°.
- **Fix:** the head stays round from every side. The face slides across it and narrows as it turns away (`Turn.face(on:radius:)`), like a face on a ball, and is cut off at the hair line for the children; the dog's and cat's snouts stick out side on. Ears, pigtails, ties and the cat's bow move in towards the middle as the head turns, the far one behind the head; the children's ears and pigtails and the dog's ears keep their size, so side on the near one is seen whole.

## Alpha

### I-015 · low · done — The train's counts and the tray's cards look the same
- **Resolution (done, `8c465c3`, merged in #14):** each count is a wagon with two wheels on a track that runs under the whole row; a card rides flat inside its wagon; an empty wagon is white with a dashed outline and a faint count number. The tray stands on a warm shelf with a darker front edge, and its cards are raised with a soft shadow. Checked on the iPhone 18 Pro simulator in portrait and landscape, and on the iPad Pro 11-inch.
- **Where:** `BeatBau/Views/BeatTrainView.swift`, `BeatBau/Views/MoveTrayView.swift`, `BeatBau/Views/Theme.swift`.
- **Seen as:** on the iPhone 17 Pro, a filled count and a tray card are the same coloured rounded card with the same emoji; only a faint white panel sits behind the train. A child can't tell "cards I can take" from "places where cards go".
- **Fix (proposed 2026-12-08, from research on ScratchJr and kids' UX):** make the two areas look like different things instead of adding a divider line. The train becomes wagons with wheels on a track (a card sits flat inside its wagon; an empty wagon has a dashed outline and a faint count number). The tray becomes a warm toy shelf whose cards are raised with a soft shadow. Views and theme only; no store change.

### I-021 · low · done — The tap-to-fill flight jumps on take-off and pops on landing
- **Status (done, `d9791fe`, merged in #18):** unit-tested in `CardDragStateTests`; checked frame by frame in a simulator recording on the iPhone 18 Pro.
- **Where:** `BeatBau/Views/StudioView.swift` (`FlyingCard`), `BeatBau/Views/MoveTrayView.swift`, `Packages/BeatBauCore/Sources/BeatBauCore/Studio/CardDragState.swift`.
- **Seen as:** a tapped card snaps to the finger, flies for 0.3 s, then changes size when the card in the wagon takes over.
- **Cause:** the flying copy started centred on the finger, not over the tapped card, and was a fixed 92 pt square shrunk to 80%, which never matched the card in the wagon.
- **Fix:** a flight goes frame to frame: it starts on the tapped tray card's frame and ends on the slot's frame inset by the wagon's card inset, exactly where the slot draws the card, so the handover is seamless. `.smooth(duration: 0.24)` (no overshoot) instead of `.snappy(duration: 0.3)`; the label fades on the way, since cards ride in the train without one.

### I-022 · medium · in progress — The audio engine is built on the main thread at launch; a stalled audio server freezes the UI, then the app aborts
- **Status (in progress, `2131901`, merged in #21):** built; the warm-up rules (21 tests in `AudioWarmUpTests`) and the store waiting for a play's first frame are unit-tested. Running the warm-up off the main thread can only be checked on a device (`docs/device-check.md` steps 20 and 21, M1.2 in `docs/ROADMAP.md`), so it stays `in progress` until then. Follows on from I-014, which moved session activation off the main thread but still built and started the engine graph on the main actor.
- **Where:** `BeatBau/Audio/AudioTransport.swift`: `prepare()` → `startEngineIfNeeded()` → `engine.mainMixerNode`, then `connect`, `prepare` and `start`, all on the main actor. Reached at launch from `StudioView`'s `.task` → `StudioStore.prepareAudio()`, and again after the audio events of I-013. `start(clock:)` also builds the graph on the main thread when play comes before the warm-up finished.
- **Seen as:** on the iPhone 18 Pro simulator (iOS 27.2), 2026-12-09, eight launches between 00:41 and 01:07, also on unchanged `main`: the UI froze for about 9 s after launch, then the app aborted (SIGABRT). Stack: `-[AVAudioEngine mainMixerNode]` → `AVAudioIONodeImpl::GetOutputFormat` → `AUInterfaceBaseV3::Uninitialize` → `AURemoteIO::Cleanup` → `_ReportRPCTimeout` → `abort`. Crash reports: `~/Library/Logs/DiagnosticReports/BeatBau-2026-12-09-*.ips`. A simulator restart didn't help.
- **Cause, outside the app:** the IO unit's call to the audio server got no answer, and when that call times out AudioToolbox aborts the process on purpose. The Mac's `coreaudiod` was serving the simulator's audio device normally during the last crash, which points at the simulator's audio bridge (`SimAudioProcessorService`, a CoreSimulator service that had been running since the evening before and outlives a simulator restart). Not proven.
- **Cause, in the app:** the first use of `mainMixerNode` creates the output node and asks the audio server for the hardware format; `engine.prepare()` and `start()` talk to it too. I-014 only moved session activation, so these calls still block the main thread. A slow answer freezes the UI, and on a device a long enough freeze at launch gets the app killed by the system watchdog, even if the audio server answers in the end.
- **What no app fix can change:** the abort itself. It happens inside AudioToolbox on whichever thread is waiting, and a waiting call can't be cancelled, so neither a background thread nor a time limit prevents it when the server never answers. The fix makes a slow audio server harmless; a dead one still ends the app.
- **Fix (approved 2026-12-09):** the session, the engine's output, connecting, preparing and starting all run in one warm-up off the main actor (`AudioTransport.warmUp`). `AVAudioEngine` and `AVAudioPlayerNode` are `Sendable` in the iOS 27 SDK; the transport hands them to the warm-up and takes them back when it's done, and never touches them while one runs. A pure rule in BeatBauCore, `Audio/AudioWarmUp.swift`, decides: a prepare joins the warm-up that is already running and leaves a running engine alone; a play during a warm-up waits for it and starts as soon as the audio is ready (`isPlaying` is true and `currentFrame` is `nil` meanwhile, so the store waits for the first frame); a stop, interruption or lost output cancels that waiting play, so music never starts by surprise; a failed warm-up drops it and is logged, and the next play tries again; a warm-up that finishes after a media services reset is thrown away. Engines the transport lets go are stopped and released in the background. `start(clock:)` no longer has a main-thread fallback. No time limit: it couldn't cancel the call and would add a second time source. `docs/ARCHITECTURE.md` §7 describes the rules.
- **Still to verify on a device:** `docs/device-check.md` steps 20 and 21 (README "Audio warm-up").

### I-023 · test · done — UI smoke tests tap under the launch splash, and can miss the count-in on a busy CI machine
- **Status (done, `86a86d6`, merged in #28; UI smoke passed on `main` after the merge, run 48627178044 on 2026-12-10. The run on the merge itself, 48397293318, failed only because the CI simulator couldn't launch the app ("Failed to launch"), not on the splash or the count-in; a new issue if that comes back):** all 7 UI smoke tests pass on the iPhone 18 Pro Max simulator (iOS 27.2) in two runs in a row, where 6 failed before; no tap lost its hit point. The count-in race only shows on a busy CI machine, so this stayed `in progress` until UI smoke passed there, on `main` after the merge.
- **Where:** `BeatBauUITests/BeatBauUITests.swift`: `waitForStudio` and the play test (was `test_play_withCardOnTrain_countsInThenStopsAtTheEnd`).
- **Seen as (splash):** locally, on a fast Mac, 6 of 7 UI tests fail (4 of 7 in a full run): taps on `card-clap`, `card-jump`, `play` or `nowYou` do nothing and log "Computed hit point {-1, -1} after scrolling to visible", so the train holds fewer cards than tapped, or Jetzt du! never opens.
- **Cause (splash):** `waitForStudio` waited for `card-clap` to *exist*. The studio is built under the F10 splash, and `.accessibilityHidden(splash.isShowing)` doesn't hide it from XCUITest, so the card exists about 2 s before the splash goes. Taps in that time have no hit point and are lost. A probe on the Pro Max: from 5.2 s after launch the card exists and isn't hittable, it is hittable at 6.95 s, and the splash is gone at 7.05 s. On CI, launching takes 12–15 s, so the splash is usually gone before the first tap, but not always: run 48385177751 (2026-12-09) failed `test_close_inNowYou_returnsToStudio` with a lost `nowYou` tap ("Jetzt du! didn't open").
- **Seen as (count-in):** on CI, "The count-in never appeared, so the audio clock didn't start" in 2 of 7 finished runs (48130421049 on 2026-12-08, before the splash existed, and 48382152084).
- **Cause (count-in):** the count-in (4 beats at 90 BPM) shows for under 3 s. After the play tap, XCUITest waits for the app to go idle, which it never does while the dancer moves (1.8 s on CI), and its first look at the screen takes another 1.1 s, so it first looks after the count-in is gone. The audio clock did run: in the recording the count-in reaches "8", then the dance starts, and `play` still reads "Stop" when the test fails.
- **Fix:** `waitForStudio` waits until `card-clap` is hittable. The play test, renamed `test_play_withCardOnTrain_playsWholeRoutineThenStops`, checks signals that last instead of the count-in: `play` reads "Stop", then "Play" again, and at least the routine's 8 s (count-in plus one pass, less one audio buffer) went by since the tap. That fails when playback never starts, when the audio stops early, and when the clock never moves. `BeatClockTests` cover the count-in itself. Test code only; no app or CI change.
- **Not checked:** whether VoiceOver, like XCUITest, can reach the studio under the splash. XCUITest's element tree isn't VoiceOver's; a quick VoiceOver check on a device would settle it.

## Later (after the alpha)

### I-024 · low · open — The audio code uses APIs that the iOS 27 and tvOS 27 SDKs deprecate
- **Where:** `BeatBau/Audio/AudioTransport.swift`: `AVAudioPlayerNode.play()` and `AVAudioEngine.connect(_:to:format:)`. `BeatBau/Audio/AudioSessionEvent+Notification.swift`: `AVAudioSession.InterruptionType` and `InterruptionOptions`, read from the interruption notification.
- **Seen as:** deprecation warnings when the app target is compiled for tvOS 27 (the Apple TV research, `docs/apple-tv.md` §3, 2026-12-10). The iOS 27 SDK deprecates the same calls; the iPhone build shows no warning only because it targets iOS 17.
- **Replacements (iOS 27, tvOS 27):** `playAudio()` and `connectNode(_:to:format:)`, both of which throw; `AVAudioSessionDidBecomeInactiveNotification` and `AVAudioSessionResumptionRecommendationNotification` instead of the interruption notification.
- **Why later:** the deprecated calls still work. Moving to the new ones needs `#available(iOS 27, *)` next to the old calls (the app supports iOS 17), touches the audio path of I-013, I-014 and I-022, and needs device checks 2, 5, 20 and 21 again. Due before the Apple TV app (F17, which targets tvOS 27 and so shows the warnings), or when the iOS minimum reaches 27.

### I-025 · low · done — A leg swung forward loses its depth, so a turn doesn't show the step
- **Status (done, `1332931`, merged in #31):** unit-tested in `HumanoidSkeletonTests` (`test_init_whenLegSwungForward_keepsItsDepthUnderTheHip`).
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rig/HumanoidSkeleton.swift`, `LimbPoints.offset(by:)`.
- **Seen as:** the dino's roar (F14), a stride with the legs swung forward (`Limb.forward`), drew both feet under the hip when turned to the side, instead of one ahead and one behind.
- **Cause:** a leg is worked out around the hip's spot and then moved under the hip with `offset(by:)`, which built new limb points without their depth. Arms are worked out in place, so the robot dance (F13) never hit it, and no move swung a leg forward before F14.
- **Fix:** `offset(by:)` keeps `jointDepth` and `tipDepth`. No other move changes: every leg before F14 has no depth.

### I-026 · low · done — Kept documents out of date
- **Status (done, `4ed8f7e`, merged in #33):** a scripted check of all 11 Markdown files (links, file paths, IDs, device-check steps, code names) plus a read-through; re-run clean after the fix.
- **Where:** `issues/todo.md`, `README.md` ("Known limitations"), `.claude/project.md` (roadmap summary), `docs/ROADMAP.md` (§3.1).
- **Seen as:** I-016 to I-020 had sections but no overview rows; I-021, I-022, I-023 and I-025 still said their commits would be recorded once merged, though all four were merged (#18, #21, #28, #31); I-023 was still `in progress` though UI smoke had passed on `main`; the README pointed at `AvatarView.beatSpring`, which no longer exists; the roadmap summary called F8 "next" long after it was built; the F8 plan named `Routine.append(_:)`, built as `add(_:)`.
- **Fix:** each spot brought up to date. All links, IDs and the README's 30 device-check steps already matched.

### I-027 · low · done — A stomp doesn't finish in its count
- **Status (done, `acf5b16`, merged in #34 with F18):** unit-tested (AvatarKit 174, 6 new); checked in simulator frames of jump, stomp, clap, stomp, jump, roar, spin, roar danced by the dino.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Motion/` (`StandardMotion.swift`, `DinoMotion.swift`, `Performer.swift`, `MoveAnimation.swift`), `Rendering/AvatarView.swift`.
- **Seen as:** in the owner's play-test of the Dance-Off (F18), a stomp next to a jump had no time to finish, for Rex and for the child's dancer. The stomp was built for stomping again (F1): on its beat the foot was already down, and a foot came up only in the off-beat, ready for a next stomp. After a jump nothing stamped (the landing crouch and the stomp's pose are nearly the same); before any other move the raised foot never stamped, the next move pulled it down. The dino's roar was built the same way.
- **Fix:** a new motion style, the stamp (`MotionStyle.stamp`): the foot comes up on the beat (easing out over the half-beat) and stamps down early in the off-beat (easing in, in half of the half-beat, `Performer.stampDivisor`), then holds still. So it has landed a quarter of a beat before the next count, whatever that is. The stomp and the roar are re-authored as stamps: lifted on the beat, stamped on the off-beat, the stomp leaning over the stamping foot, the roar's claws thrusting forward with the stamp. Two in a row still alternate feet (F1). The stamp lands at three quarters of the count, not exactly on the next beat: the owner chose a move that finishes in its own count over a look-ahead to the next move, which would have changed the cue (2026-12-11).

### I-028 · low · done — A quick second tap on the battle's X closes the battle
- **Status (done, `207bbd2`, merged in #34 with F18):** unit-tested (BeatBauCore 579, 6 new) and a UI test (`test_battleClose_doubleTappedDuringTheIntro_staysInTheBattle`), which fails with the guard taken out and passes with it.
- **Where:** `Packages/BeatBauCore/Sources/BeatBauCore/Store/BattleStore+Help.swift` (`isCloseEnabled`), `BeatBau/Views/Battle/BattleView.swift` (`BattleTopBar`).
- **Seen as:** in a simulator run of the Dance-Off (F18), one tap on the X arrived twice: the first skipped Rex's how-to-play intro, the second closed the battle, and the child was back in the studio. The X has two jobs, skip the intro, then close, and it switched between them at once. A child's double tap, or a tap meant to skip just as the intro ends by itself, did the same. Nothing was lost (the battle opens again from Rex), but it looked like the game threw the child out.
- **Fix:** the X rests while "Jetzt du!" shows (`BattleStore.isCloseEnabled`, false in `Battle.Phase.ready`): dimmed, and a tap does nothing, for the 2 seconds before Rex dances. Decided from the battle's phase, so no timer, and it covers both the double tap and the tap as the intro ends. When a battle opens with "Jetzt du!" (a rematch, a later battle in the launch), the X also waits those 2 seconds. Rejected: ignoring taps for about half a second after the skip, which misses the tap as the intro ends (owner's choice, 2026-12-11).

### I-029 · low · done — The dino's body and legs have no outline
- **Status (done, `d7cb4bd`, merged in #35):** unit-tested (AvatarKit 175: the edge colour darker than the dino in all six colours); checked in simulator frames from the front, side on (the roar), from behind (the spin) and mid-jump, in yellow and in Rex's green.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rendering/DinoDrawing.swift`.
- **Seen as:** the owner asked for outlines on the dino. Only the arms and the tail had the thin darker edge, so the big body ran into the legs and the legs into each other, all in the same colour.
- **Fix:** the body and the legs get the same thin edge (`edgeWidth`) in the skin's second colour, a darker shade of the first (`DinoDrawing.edgeColor(of:)`, now shared by the arms, the legs, the body and the tail). Like the arms', each part is drawn a little wider in that colour first, then filled. The body's edge shows across the tops of the legs and, facing the viewer, across the tail where it comes out from behind; from behind, the tail covers it. The feet cover the ends of the legs' edges, so they have none, and the head stays without an outline (the owner's choice, 2026-12-11).

### I-030 · medium · open — The drum round never gets easier
- **Status (open; planned 2026-12-12, not built):** the owner asked for it after the first test with 3-year-olds. It's planned only; nothing is built yet.
- **Where:**
  - `Packages/BeatBauCore/Sources/BeatBauCore/Quest/Battle.swift` (`judgeGroove`);
  - `Quest/GrooveJudge.swift` (`window`, `tapLatency`);
  - `Quest/RivalScript.swift` (Rex's `passHits: 5`);
  - the drum view's dots (`DrumPadView`).
- **Seen as:**
  - **The gap:** a card round gets easier after misses (two misses take two moves off the dance, down to two). The drum round doesn't: the child needs 5 of 8 taps within ±180 ms of the beat on every try, however many tries it takes.
  - **Who gets stuck:** many 3–4-year-olds can't keep a beat yet, even with an adult (positioning research, 2026-12-12). Mashing already passes, because a beat hit twice counts once. So the children who get stuck are the ones who tap slowly or only now and then, or stop to watch the dancer.
  - **The result:** they can never finish the battle or win the dino.
  - **One more cause:** the touch delay (`tapLatency`) is still zero, because it hasn't been measured on devices.
- **Fix (planned):**
  - **Gentler from the start:** 4 of 8 hits on the first try instead of 5, and a window of ±220 ms instead of ±180, tuned on a real phone. Keep the window under a third of a beat, or almost any tap counts and the drum stops being about the beat.
  - **Easier after each missed try:** one hit fewer each time (3, then 2), never below 2. That matches the card rounds' shortest dance of 2.
  - **Show the goal:** show only the dots still needed. When the round gets easier, a dot puffs away, like the cards of a shorter dance.
  - **Stars:** unchanged. A retry still costs a star.
  - **Latency:** measure `tapLatency` on devices (device checks 32–33).
  - **Tests:** pure unit tests in BeatBauCore. A miss lowers the goal, the goal never drops below 2, and a pass after easing still wins the round.

### I-031 · medium · done — Commits and pull requests credit Claude
- **Status (done, `96fc564`, merged in #42):** checked in `git log` and the GitHub contributors list. History is left as it is, by the owner's choice (2026-12-13).
- **Where:** git history on `main`, pull request descriptions, Claude Code's attribution setting, `CLAUDE.md` §5.
- **Seen as:**
  - The owner found Claude listed as a contributor on his GitHub repository.
  - 133 of 176 commits on `main` carried a `Co-Authored-By: Claude …` trailer. Claude Code adds it by default; nothing in this repository asked for it.
  - 22 commits from Claude Code cloud sessions (2026-12-08 and 09) were authored and committed as "Claude". That is what puts `claude` in the contributors list.
  - 36 pull request descriptions (#1 to #41) ended with "🤖 Generated with Claude Code".
- **Fix:**
  - `CLAUDE.md` §5 now has a rule for every agent: commits are authored by the owner's own git identity, never by an AI. A session whose identity is an AI stops and asks. No AI credit appears in commit messages or pull requests.
  - `.claude/settings.json` (new) turns Claude Code's attribution off for every Claude session on this repository, cloud sessions included. The owner's personal settings turn it off in all his projects.
  - The "Generated with Claude Code" line was removed from the 36 pull request descriptions.
  - History is not rewritten. That would need a force-push of a public `main`, so the 22 old commits keep "Claude" as author, and `claude` stays in the contributors list.

### I-032 · medium · open — The UI smoke tests fail now and then on CI
- **Status (open; logged 2026-12-14, cause not yet found):** found in the review of #44 (R10, one warm simulator). The fix goes on its own branch, `bugfix/i032_<short_description>`.
- **Where:** `BeatBauUITests/BeatBauUITests.swift` (`startTimeout` 5 s, `launchTimeout` 15 s), the UI stage of `.github/workflows/ci.yml`.
- **Seen as:**
  - The UI tests run only after a merge to `main`, or by hand. They failed on 5 of 7 merges, a different test each time; the same tests pass locally and in some CI runs.

    | Merge | Run | Failed |
    |---|---|---|
    | #34 | 48873921489 | see the log |
    | #36 | 48880752729 | see the log |
    | #39 | 49026336678 | `test_battle_whenFirstPhraseIsCopied_movesOnToTheDrum` |
    | #40 | 49169362868 | `test_play_withCardOnTrain_playsWholeRoutineThenStops` ("Playback didn't start") |
    | #41 | 49170906721 | the same, and `test_relaunch_afterDinoWasWonAndPicked_keepsTheDino` ("The studio didn't appear") |

  - Locally too, on 2026-12-20 (`feature/f24_show_level`, the whole suite of 27 with `-parallel-testing-enabled NO`): `test_clearAll_thenTappedAgain_emptiesTrainThenBringsCardsBack` didn't find `slot-1` for 2.4 s right after the cards came back (the accessibility snapshot had no wagon, though the app was idle); it passed 3 times of 3 when run again alone.
  - The last green run on a merge was #35's (48879944959). A run started by hand on #44 (49246214657) passed all 12 UI tests.
  - The two tests that failed in #41's run are the 8th and 9th in XCTest's alphabetical order, and earlier tests launched the app on the same device first. So the simulator was already warm when they failed; a cold start, which #44 addresses, is not the cause.
- **Suspects (not proven):**
  - On the CI machine, the audio engine may start slowly before the first play (compare I-022 and I-014).
  - The relaunch may take longer than 15 s when the app loads saved files.
- **To find it:** failed runs upload their result bundles as artifacts (`TestResults-run-…`, kept for 14 days), with each test step's timing.
- **Fix:** not decided. Find the cause first. Don't raise a timeout without saying what a child would actually wait for, and why the test still checks something real. Prove the fix with at least two green runs started by hand.

### I-033 · low · done — The sway leans too little
- **Status (done, `6ae419d`, merged in #48):** unit-tested (the lean at least 18°, the body shifting the way it leans); checked in the simulator.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Motion/StandardMotion.swift` (`sway`).
- **Seen as:** the owner, watching the studio: on a sway the dancer hardly leans; it should lean further towards the side. A deeper lean was tried on the shake first (15°), but a leaning shake looked almost like a sway: the lean belongs to the sway, and the shake keeps its small 7° lean so the two stay apart. The upper body leaned 10° and the body shifted 0.05 of its height.
- **Fix:** the sway leans 20° and shifts 0.08 of the figure's height, both named in `StandardMoves`. The arms don't change, so the calm limit (I-016) still holds. A test pins the lean (`minimumSwayLean`), so it can't shrink back unnoticed.

### I-034 · low · done — The cat's and the dog's clothes have no outline
- **Status (done, `0a290f8`, merged in #50):** unit-tested (`SkinShadeTests`: the shade darker than the clothes for the cat, the dog, the boy and the girl in every colour); checked in the simulator on the boy, the dog and the cat. Mid-dance poses are device check 40.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rendering/` (`Garment.swift`, `CatDrawing.swift`, `DogDrawing.swift`, `ChildDrawing.swift`), `Appearance/Skin.swift`.
- **Seen as:** the owner asked for outlines on the cat's dress and arms and the dog's arms and T-shirt, like the dino's (I-029). The puffed sleeves are the dress's colour and run into it, so dress and sleeves read as one blob; the dog's T-shirt and sleeves the same. The boy and the girl wear the same T-shirt and dress, so the owner asked for theirs too (2026-12-14).
- **Fix:** a thin edge (`Sketch.edgeWidth`, the dino's width) round the dress, the T-shirt and the sleeves, in a darker shade of the clothes' colour (`Skin.shade`), as the dino's edge is a darker shade of the dino (the owner's choice). Each piece is drawn a little wider in the edge colour first, then filled. `Skin.shade` is the shared second colour; the boy swaps his second colour for his shorts, but keeps the shade, so his T-shirt's edge is still a darker yellow, not denim. Arms and paws get no edge: tried on the cat and the dog, the owner preferred the clothes alone (2026-12-14). Neither do the boy's shorts or the heads, like the dino's.

### I-035 · low · done — Kept documents out of date after F20
- **Status (done, `9c61a2c`, merged in #52).**
- **Where:** `README.md` ("Known limitations"), `docs/ARCHITECTURE.md` (§4.4 "Turning" and the timing diagram), `docs/quest_plan.md` (§3.4 table), `docs/ROADMAP.md` (F20, D15, the status of items merged earlier), `issues/todo.md` (I-031, I-034), `.claude/project.md` (roadmap summary).
- **Seen as:** a docs check on `main` after #51 (the owner's request):
  - The README, ARCHITECTURE and the quest plan still described the spin as one turn per beat (half a turn every half-beat) and round 3 as Rex's old six-card phrase; since #51 the spin turns once over two counts, a quarter turn per keyframe, and round 3 is jump · stomp clap · spin.
  - The ROADMAP's F20 row and D15 said "built on `feature/f20_…`" without the merges (#46, #47, #49, #51); D15 said "built for the wave first".
  - Merges never recorded: F8 (#14), F1's sided moves (#25), F10 (#19), F11 (#17), F12 and F13 (#22, #26), F9 (#30), F14 (#31), R10 (#23, #24, #27, #44), R11 (#32), R12 (#40, #41, #43); I-031 (#42) and I-034 (#50) in this file.
  - `.claude/project.md`'s roadmap summary didn't mention F20.
- **Fix:** each spot brought up to date. Up to date already: `CLAUDE.md`, the device checks (36–42), the README's long cards and sides, ARCHITECTURE's battle and long-move sections and decision log, the quest plan's round list, D1–D15.

### I-036 · low · done — After the win, a rematch, a dead Roar card and both dancers
- **Status (done, 2026-12-18):** fixed on `bugfix/i036_victory_one_finish` (6ba21a6, a6bd0b1), merged in #55.
- **Where:** `BeatBau/Views/Battle/VictoryView.swift` (`VictoryPanel`), `BeatBau/Views/Battle/BattleStageView.swift`, `BattleStore.rematch()` and `prizeCard`.
- **Seen as:** the owner's play-test of Rex's battle (2026-12-16). After the win the panel showed the stars, the 🦖 Roar card, Rex's face ("Dance with Rex") and a rematch arrow:
  - The Roar card looks like the tray's cards, which a tap puts on the train, but here a tap did nothing.
  - A rematch right away isn't wanted: the battle should just end. (Rex's face on the stage still opens a new battle, from memory, for more stars.)
  - Rex hopped next to the child's dancer, so two dancers shared the moment; the dino, the one just won, should be the only hero on the stage.
- **Fix:** the panel shows the stars, the dance the win unlocks and one button, a big green ✓ (VoiceOver "Done" / "Fertig"), which makes the dino the child's dancer and closes the battle, as "Dance with Rex" did. The unlocked dance is the Roar card in a gold frame with an open padlock and sparkles, popping in once (VoiceOver "New dance unlocked: Roar" / "Neuer Tanz freigeschaltet: Brüllen"): shown, not offered, so a tap does nothing and it doesn't look like a shelf card (the owner asked for it on second thought, the same day). No rematch in the panel. On the stage the child's dancer leaves as the battle is won and Rex dances his Roar alone in the middle. `BattleStore.rematch()`, no longer used, is gone with its tests; `prizeCard` is now `unlockedMove`.

### I-037 · medium · done — A passed stop ends like the finale's win
- **Status (done, `7b14b67`, merged in #59).** Since D20 (2026-12-20) a world is whole from the start, so nothing wakes at a stop's win: the bar still plays at once with the champion standing by, now to the whole band, and VoiceOver says "Geschafft!" ("Done!") instead of the world waking up.
- **Where:** `BattleStore.playReaction()` (`BattleStore+Moments.swift`), `BattleStore.rivalCue` (`BattleStore+NowDancing.swift`), `BeatBau/Views/Battle/BattleView.swift` (the `VictoryPanel`'s label), `WorldScript.stopVictoryDance`.
- **Seen as:** the owner's play-test of Ice (2026-12-19): "when the copy ends, there is a countdown and then the penguin is happy. this is confusing, since the penguin is not unlocked yet". Each stop (F21) is a one-round battle, so passing it took the finale's path: after the reaction the champion counted in (5-6-7-8) and danced the stop's eight claps, as it dances its own move after the finale. Only the missing unlocked card told them apart, and VoiceOver said the champion joins the crew after a stop too.
- **Fix:** a stop's win is the world waking, not the champion joining (`docs/worlds_plan.md` §2), the direction the owner agreed to. After a stop nothing counts in and the champion doesn't dance: the woken world plays one bar at once, heard and seen, while the champion stands by as the host and the child's dancer waves; the stars and the ✓ show as before. VoiceOver says the world wakes up (`ChampionLabels.woke`: "Geschafft! Rex' Dschungel wacht auf"). After the finale nothing changes: the 5-6-7-8, then the champion's own dance, as it joins the crew.

### I-038 · low · done — The penguin looks like a person in a penguin costume
- **Status (done, `e2b9fc4`, merged in #60):** unit-tested (`PenguinDrawingTests`). The look on a device is device check 44. The stiff flippers flipped round in a clap, fixed by I-039.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rendering/PenguinDrawing.swift`.
- **Seen as:** the owner, looking at the penguin after F15 was merged: the face is cute, but the legs and the body look off, too human. The dancers share one skeleton, with long legs that bend at the knee and shoulders the arms hang from. The penguin's egg covered only the tops of its legs, so two dark legs showed below it like trousers and bent at the knee, and its flippers hung from a person's shoulders and bent at an elbow.
- **Fix:** drawing only; the skeleton and every move, the waddle included, stay. Chosen by the owner from three drawn proposals (B):
  - One bowling-pin body from the scarf down, with no shoulders: as wide as the head where the scarf hides the join, widest low down, covering the hips and most of the legs. The skeleton's shoulders are inside it, so the flippers grow out of the body.
  - Short orange legs, drawn straight from inside the body to the ankle with no knee, and the wide orange feet pointing a little outwards, drawn over the body so a foot lifted in front shows.
  - Stiff flippers: one paddle each from the shoulder towards the hand, shorter than an arm, as long however the arm bends and never bending at the elbow.
  - Rejected: (A) a body down to the ground with no legs, where a lifted foot floats free of the body; (C) the same with a rounder body and shorter flippers.

### I-039 · low · done — The penguin's clap looks chopped, and its waddle isn't much of a dance
- **Status (done, `a7aa261`, merged in #61):** unit-tested (`PenguinDrawingTests`, `PenguinMotionTests`). The look on a device is device check 44.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rendering/PenguinDrawing.swift` (`flipperDirection(along:)`), `Motion/PenguinMotion.swift` (the waddle).
- **Seen as:** the owner, looking at the reshaped penguin (I-038): a sway, then a clap looks very strange; the clap looks chopped. And the waddle should be more of a penguin dance.
- **Cause:** I-038's stiff flipper pointed from the shoulder at the hand. The clap folds the hand past the shoulder on purpose (I-018), so the flipper's direction flipped round, up to 180°, in one frame: going from the sway into the clap and twice in every clap.
- **Fix:** drawing and the waddle only; every core move stays.
  - The flipper points along the upper arm turned towards the hand, the upper arm counting one and a half times as much: it follows the hand without pointing straight at it, so it can't flip. From any of the penguin's keyframes into another it now turns at most about 32° between two frames at 60 frames a second; through the clap 14°. Chosen from two drawn strengths; rejected: the upper arm counting twice (calmer, but stiffer).
  - The waddle, more of a penguin dance: on each step the flipper on the lifted foot's side flicks out, as if balancing, short of level even with the lean (72° plus 15°), while the other stays at its side; both tucked on the off-beat. The lean grows from 12° to 15° and the shift from 0.04 to 0.05. Chosen by the owner from three drawn proposals (A); rejected: (B) a little two-footed hop to the side, the nearest to the jump card, and (C) patting the belly with one flipper, the hardest to read at a glance. The move's ID (`waddle`), card, name and fallback (sway) stay.

### I-040 · low · done — README and two device checks still describe the app before the worlds
- **Status (done, `2e0968c`, merged in #64).**
- **Where:** `README.md` (the intro, the UI tests, "How to use it", the architecture map, "Character", "Assumptions and decisions", device checks 31 and 34), `docs/device-check.md` (rows 31 and 34), `issues/todo.md` (I-037, I-039).
- **Seen as:** a README pass after F21 (#58), I-037 (#59), I-038 (#60) and I-039 (#61).
  - The penguin was still "everyone's until the worlds make it Ice's champion"; since F21 it is locked until beaten in Ice.
  - The intro only mentioned battling Rex; a rematch came from "Rex's face on the stage", which since F21 opens the jungle's map; device checks 31 and 34 still opened the battle from Rex's face and from the locked dino.
  - The architecture map had none of F21's files (`WorldScript`, `WorldPath`, `StopID`, `WorldMapStore`, `OpenPlaces`, `WorldMapView`, `TVWorldMapView`), no Ice in WorldKit and no `PhraseLayout` (F20); the UI test summary had no place, map or penguin tests.
  - "Text" named only the eight move labels and "Jetzt du!"; the rule is the move labels, "Jetzt du!" and the app's name. The title still said "proof of concept".
  - I-037 and I-039 were merged but still "in progress" here.
- **Fix:** each brought up to date. The README still describes the app as built: the overworld (D17, F23) is only planned, so the studio stays the first screen there.

### I-041 · low · done — The small highlights in the dino's and the penguin's eyes are square
- **Status (done, `919bd5c`, merged in #69):** with the gingerbread man (F25), who had them too; unit-tested (`SketchTests`).
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rendering/Sketch.swift` (`ellipse(at:radiusX:radiusY:color:in:)`).
- **Seen as:** the highlight and the sparkle in the dino's, the penguin's and the gingerbread man's eyes are little squares, on the Mac and in the simulator.
- **Cause:** SwiftUI draws a very small ellipse as a rectangle. Figures are drawn in figure units (the dancer is 1 high) in a canvas scaled up to the screen, so a highlight is a path 0.016 wide, and scaling the canvas doesn't help. Measured: a radius of 0.008 is square, 0.014 is round.
- **Fix:** the path is always a circle of radius 1, and the canvas is scaled down to the size wanted. Every dancer's circles go through it, so all of them are round.

### I-042 · medium · done — With Reduce Motion the worlds' backdrops still jump on every half beat
- **Status (done, `042fc93`, merged in #69):** with Candy (F25); unit-tested (`SceneCueTests`). To see on a device: check 50.
- **Where:** `Packages/WorldKit/Sources/WorldKit/Rendering/BackdropView.swift`, `JungleBackdrop.swift`, `IceBackdrop.swift`, `Vocabulary/SceneCue.swift`.
- **Seen as:** found by reading the code. With Reduce Motion on, README and device check 46 promise a world that stands still while the music plays, but the jungle's leaves, volcano, flowers and fireflies and Ice's northern lights, icebergs, stars and snow still changed place twice a beat, without the smooth movement in between, so they jumped.
- **Cause:** Reduce Motion only took the animation away; the parts still followed the cue.
- **Fix:** `BackdropView` hands every world a cue that stands still with Reduce Motion (`SceneCue.calmed(byReduceMotion:)`), so the rule is in one place and holds for every world to come. The jungle and Ice no longer check it themselves.

### I-043 · low · done — A dancer's ears, antenna, bobble or hands are cut off at the edge of its space
- **Status (done, `371f565`, merged in #70):** with the unicorn (F16), whose horn is the highest point of any dancer; unit-tested (`FigureLayoutTests`), seen fixed in the simulator. To see on a device: check 51.
- **Where:** `Packages/AvatarKit/Sources/AvatarKit/Rendering/CharacterFigure.swift`, `FigureLayout.swift`.
- **Seen as:** at the top of a jump the cat's and the dog's ears, the robot's antenna and the penguin's bobble end in a straight line, as if behind a glass edge; in a sway a hand does at the side. Easiest to see in the studio on an iPhone.
- **Cause:** SwiftUI's `Canvas` cuts off what is drawn outside its frame, and the frame was exactly the space the dancer gets, which fits it standing still. Pictures made with `ImageRenderer` don't cut, so previews on the Mac never showed it.
- **Fix:** the canvas reaches further than the dancer's space, above it and at both sides (`FigureLayout.bleed`, 0.12 of the dancer's height). The space itself, and so every layout, stays the same.

### I-044 · low · in progress — Kept documents behind the merges of F24, F25, F16 and R5
- **Status (in progress, 2026-12-24):** the README, `docs/device-check.md` and this list corrected on `docs/i044_kept_docs_check`. The ROADMAP, `.claude/project.md` and the Xcode version are left (below).
- **Where:** `README.md` ("Run it", "How to use it", the architecture map, "Known limitations", device checks 47, 49 and 50), `docs/device-check.md` (the intro, row 50), `issues/todo.md` (I-035, I-040 to I-043), `docs/ROADMAP.md` (§3, F16, F21, F24, F25, R5), `.claude/project.md` (the roadmap summary).
- **Seen as:** a docs check on `main` after #70 (the owner's request). Every type, file and link the documents name was compared with the code.
  - The README's overworld and check 47 had no Clouds, its list of drawn characters no unicorn, its architecture map and UI test summary none of the Show (F24: `ShowStore`, `TrainBoard`, `ShowView`, `TVShowView`). Checks 49 and 50 still counted Candy as the last world. It said nothing was checked on a device, though checks 12, 16 and 24 are done on a 17 Pro, and it skipped from check 35 to 43 without a word.
  - I-035, I-040, I-041, I-042 and I-043 were merged but still "in progress" here.
  - **Left, because `feature/f26_story` is changing both files:** the ROADMAP's rows say "built on" a branch without the merge for F21 (#58), F24 (#67), F25 (#69), F16 (#70) and R5 (#68); `.claude/project.md` the same for F24, F25 and F16.
  - **Left, because it's more than a document:** the Mac has Xcode 27.3 now, while CI, `.claude/project.md` and ARCHITECTURE §11 say 27.2. The rule is to move `XCODE_APP` and the project's recommended settings together (R10, R11), once GitHub's `xcode-27` machines have 27.3.
- **Fix:** each corrected to what the code does. In `docs/ARCHITECTURE.md` the check found nothing else out of date.

### I-045 · medium · in progress — The Dance-Off replays the two stones just passed
- **Status (in progress, 2026-12-24):** fixed on `bugfix/i045_finale_repeats_stops`; unit-tested (`WorldScriptTests`, `RivalScriptTests`), a relaunch on the real file system and in a UI test. To see on a device: checks 34 and 45.
- **Where:** `Packages/BeatBauCore/Sources/BeatBauCore/Quest/RivalScript.swift`, `WorldScript.swift`.
- **Seen as:** the owner, playing for a champion: "I pass the first, I pass the second, and then it resets and brings me back to the beginning". No win was lost.
- **Cause:** a world's stops were the first two rounds of its champion's battle, and the Dance-Off played that whole battle: the same Copy, the same drum, and only then the new Copy. In all four worlds. Closed before its end, it also began again at its first round, since a battle's own rounds aren't saved.
- **Fix (the owner's call: no replay, just 1-2-3):** each stop has its own round, and the Dance-Off is one round, the new one. Every step of the path is one round now, saved the moment it is passed, so nothing in between can be lost. `WorldScript.validate` refuses a finale with a stop's phrase (`finaleRepeatsStop`). Rex's and the gingerbread man's last phrases open with two short cards now, in another order, because the how-to-play intro can open any battle and shows its first two cards one count each.

### I-046 · medium · in progress — A win can overwrite a quest.json that couldn't be read at launch
- **Status (in progress, 2026-12-24):** fixed on `bugfix/i046_unread_quest_file`; unit-tested (`QuestBookRestoreTests`, `OverworldStoreTests`) and tested with a real file that can't be read for a moment (`JSONQuestProgressRepositoryTests`).
- **Where:** `Packages/BeatBauCore/Sources/BeatBauCore/Ownership/QuestBook.swift` (`init`, `update`), `BeatBau/BeatBauApp.swift`.
- **Seen as:** reproduced in a throwaway test: a good file with two champions beaten, unreadable when the book was made and readable again after. The book started empty, and the next stop passed wrote a file with that one stop only; nothing was set aside.
- **Cause:** a file with damaged contents is set aside first, so saving is safe. Any other read error only logs and starts with no wins, and the next win saves over the good file. Rare: the file has to be unreadable for a moment, perhaps when iOS starts the app early after a restart, before the phone is first unlocked (not checked on a device).
- **Fix:** the book remembers that it couldn't read and doesn't write until it has (`restoreIfNeeded`). It tries again when the app becomes active and before every win it saves, then makes the wins from in between again on top of the saved ones, so the best stars of each stay and nothing is overwritten. When the wins come back as the app becomes active, the overworld shows them as they are; when a new win brings them back, its path grows once, to the furthest world.
- **Accepted:** if the file stays unreadable until the app closes, the wins of that session are gone, and the file is left as it is. A won dancer or a world's place chosen before shows as Bau in the studio until the next launch, since the dancer is read once, while the wins are still missing. `dancer.json` can still be overwritten by the next pick; it holds only which dancer, colour and place were chosen, no progress.
- **For `feature/f26_story`:** it changes `QuestBook.swift` too, so expect a small conflict there. Its `recordStory` goes through the same `update`, so stories seen are kept the same way.
