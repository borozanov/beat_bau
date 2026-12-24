# BeatBau — project context

## Goal
A kids' dance studio where the child is the choreographer: picture cards on an 8-count
"beat train", a character dances them to music, then "Jetzt du!" mode to dance along.
No scores, no levels, no failure state today. **D13 (2026-12-10):** it is becoming
**Dance-Off Quest**: the child battles rivals in short call-and-response rounds and wins their
dancers and moves. Goals and progress, never a failure screen; BeatBau judges memory and keeping
the beat, never the child's body or taste. Plan: `docs/quest_plan.md` (why: `docs/pivot_strategy.md`).
German first, English second.
Current stage: the MVP is done; building the **alpha**, a public TestFlight build (see "Roadmap" below).

## Tech stack
- Swift + SwiftUI, iOS 17 minimum, iPhone and iPad. Xcode 27.
- AVAudioEngine for audio, CADisplayLink for frame ticks, Observation (`@Observable`).
- Swift Testing for unit and integration tests. XCTest only for UI tests.
- No third-party dependencies.
- Bundle ID (final, decided 2026-12-07): `com.getbetter.guide.BeatBau`
  (tests: `.BeatBauTests`, `.BeatBauUITests`). Do not change it.

## Architecture
**Canonical description: `docs/ARCHITECTURE.md`.** It's a kept document: any change to module
boundaries, dependency rules, persisted formats or timing updates it in the same commit.
Quick map below.

**Open issues and review findings: `issues/todo.md`.** Also a kept document: new findings are
added there, and fixing one marks it `done` with its commit.

Layered, with one composition root and a single `@Observable` store per screen.

```
Packages/WorldKit/     how a world looks and sounds (D16, F22): world IDs and names, WorldMusic, the world sounds (WorldSound), SceneCue; no AvatarKit
Packages/AvatarKit/    the dancers Bau, boy, girl, dog, cat, robot, dino, penguin, gingerbread man, unicorn (moves, rig, motion, skins, figures, AvatarView); app talks to it via StageCue
Packages/BeatBauCore/  platform-neutral app logic, builds and tests on macOS
  Models/ Timing/ (BeatClock, PerformancePlayer) Audio/ (audio response and warm-up rules)
  Persistence/ Store/ Studio/ (TrainBoard: the train and tray for the studio and a Show, F24)
  Quest/ (the battle's pure rules, F18; the worlds' rules, F21; the overworld's islands, F23; a world's Show, F24)
  Ownership/ (QuestBook, which dancers the child owns: the starters and the rivals beaten, F18;
              QuestSession, what one launch remembers: the intro seen)
  Tests/Unit/          all unit tests, test doubles in Support/
BeatBau/               iOS app target
  Audio/               AudioTransport, DisplayLinkTicker, reading AVAudioSession notifications
  Views/               SwiftUI views and the card drag gesture, no business logic; TV/ what a TV on AirPlay shows (F9);
                       Battle/ the Dance-Off battle (F18); World/ the overworld, the first screen (F23), a world's map (F21)
                       and its Show, the practice field beside the path (F24)
  BeatBauApp           composition root: the only place real audio/disk/display-link are created
BeatBauTests/          iPhone simulator only
  Integration/         JSON repositories + launch migration on the real iOS file system
  Platform/            iOS-only API tests (AVAudioSession notifications)
BeatBauUITests/        UI smoke tests (XCTest) on the simulator, own storage folder per test
Tools/BrandKit/        a Mac tool, never part of the app: draws the app icon and the store graphics (R5)
```

## Iron rules
1. **The audio clock is the only clock.** All visual timing derives from
   `Transport.currentFrame` → `BeatClock`. Never add a `Timer`, `DispatchQueue.asyncAfter`
   or a second time source for anything that must line up with the music.
2. **Tempos must give a whole number of frames per beat** at 44.1 kHz
   (`44_100 * 60 / BPM` is an integer, e.g. 90, 100, 105, 120). No rounding drift.
3. **Model and timing types stay non-isolated, pure Swift.** UI and audio types are marked
   `@MainActor` explicitly. Do not reintroduce `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`.
4. **Nothing leaves the device.** No network, accounts, analytics or third-party SDKs.
   Kids Category rules apply.
5. **Never lose a child's work.** Routine edits autosave; a card is never deleted as a side
   effect (moving onto an occupied slot swaps), and "clear all" can be undone until the next
   change. Within a session only: every launch starts with an empty train (F11) until the
   routine gallery (F4) keeps dances. Persisted formats need a migration path
   before they change; follow "Evolving a saved format" in `docs/ARCHITECTURE.md` §9
   (for example, new enum cases decode leniently).
6. **Text is minimal.** Only move labels, "Jetzt du!" and the app's name on the splash are visible text; everything else is
   an icon with a localized VoiceOver label in `Localizable.xcstrings` (de + en).
7. **Touch targets ≥ 60 pt.**
8. **No force unwraps** outside tests. All error paths log via `os.Logger` and leave state valid.
9. Test names: `test_<method>_<condition>_<expectedOutcome>`.

## Commands
Run from the repository root (the folder that holds `BeatBau.xcodeproj`, not the `BeatBau/`
app folder inside it).

```bash
# Unit tests: fast loop, on the Mac, no simulator (~1 s)
cd Packages/BeatBauCore && swift test
cd Packages/AvatarKit && swift test
cd Packages/WorldKit && swift test

# Redraw the app icon (into the app) and the store graphics (into build/brand, not in git), and test the tool (not in CI)
cd Tools/BrandKit && swift run brandkit
cd Tools/BrandKit && swift test

# Build the app
xcodebuild build -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro'

# Integration + iOS-only tests on the simulator
xcodebuild test -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:BeatBauTests

# UI smoke tests on the simulator (minutes; real audio; each test has its own storage folder)
xcodebuild test -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:BeatBauUITests
```

UI tests launch the app with `-storageFolder <name>` (letters, digits, `-`, `_`) so they never
touch real files. A new UI test does the same, and finds elements by accessibility identifier.

**Where code goes:** anything that doesn't need iOS (models, timing, persistence, stores, pure
rules) goes into `Packages/BeatBauCore` with its unit tests in `Tests/Unit`. Only iOS-only code
(audio engine, display link, AVAudioSession, views) stays in the app target, and only tests
that need the simulator go into `BeatBauTests` (`Integration/`, `Platform/`).

## CI
`.github/workflows/ci.yml`, on every pull request and push to `main`, in three jobs:
- `changes` (Linux): a pull request that changes only docs (`*.md`, `docs/`, `issues/`) skips
  the Mac job; pushes to `main` and runs on demand always run it.
- `mac`: **one** `xcode-27` machine (Xcode 27.2, iPhone 18 Pro iOS 27.2) runs the stages as steps,
  in order: 1. unit tests for the CI scripts (`unittest`) and `swift test` for the three packages (no simulator); 2. `BeatBauTests`, only after all
  unit steps passed; 3. `BeatBauUITests` on the same machine, only on pushes to `main` and on
  demand (not on pull requests). One machine, not one per stage: GitHub's Xcode 27 pool often
  runs dry, and each extra job is one more request that can wait 15 minutes and fail (R10).
  One simulator for stages 2 and 3: "Boot the simulator" finds it (`.github/scripts/find_simulator.py`)
  and boots it once, with its own time limit; both stages run on it by its id, with no parallel
  clones, so the UI tests start on a running simulator (a cold one timed out twice, R10).
- `passed` (Linux): **CI passed**, green when every job passed or was skipped on purpose. It's
  required on `main` (R10, ruleset "main: CI passed"; the owner, as repository admin, may
  bypass it); a new job goes into its `needs`. Outside contributors' runs wait for approval.

`.github/workflows/retry-no-mac.yml` (Linux, from `main` only): when GitHub found no machine for a
job ("not acquired by Runner of type hosted"), it re-runs that job once, on this repository's own
branches, and only if no newer run of the branch exists.

One run at a time per pull request and one on `main`. A new push to a pull request cancels its
older run. On `main` a started run always finishes (cancelling it let a stream of merges cancel
every run, so `main` went untested); merges that come meanwhile wait, and only the newest of them
runs next.

When the local Xcode changes, update `XCODE_APP` there in the same commit. Actions are pinned
to commit SHAs; keep it that way. Every stage uses the same Xcode on purpose: `macos-26`'s Xcode 26
doesn't compile String Catalogs in `swift test`, so AvatarKit's label tests failed there.

## Roadmap (MVP → alpha → App Store)
**The plan is `docs/ROADMAP.md`** (a kept document, renamed from `MVP_PLAN.md`): the stages, the
alpha's scope and exit criteria, the work in order, what's later, and the decisions D1–D23. It holds
every tracked ID (`F*`, `M*`, `R*`, `D*`). Update its status in the same pull request as the work.

In short:
- **Done (the MVP, through #13):** the studio, sync, Jetzt du!, AvatarKit, versioned saves, CI,
  UI smoke tests, five dancers in a scrolling picker with six colours (F6), clear all (F7).
- **Alpha (now, D9):** F8 tap to fill, F1 sided moves, F2 dancer behaviours, F12 the robot, F13 its robot dance, F9 the TV over AirPlay (D14); device
  checks M1; release items R1, R3, R4, R5, R7, R8 (public TestFlight), R9, R10.
- **Quest (D13, decided 2026-12-10), in the alpha:** M4 the paper test with families (Gate A),
  F14 the dino as the first rival, F18 the Quest vertical slice (steps 1–7 built before Gate A:
  a child can battle Rex and win the dino, with UI tests, reworked after the first play-test; merged in #34, device checks 31–35 left); Gate B was to decide what came
  next; D18 dropped it, so F1's more cards and F3 music are the owner's call.
- **Two-beat moves (F20, D15, built, merged in #46–#51):** after the first test with 3-year-olds,
  the wave, the shake (and the robot dance with it), the jump and the spin are long cards over a
  pair of counts, in the studio and in battles; clap, stomp and sway stay one beat; step-touch
  waits for the move-hold test.
- **Worlds (D16, planned 2026-12-16, `docs/worlds_plan.md`):** each world a champion (locked
  until beaten, then it joins the crew), a backdrop and a world sound; worlds open in order; a
  third package, WorldKit, beside AvatarKit. F22 WorldKit and places, then F21 worlds, both now,
  before Gate B (since dropped, D18); the public TestFlight (R8) waits for the first
  two worlds, the jungle and Ice, so they are in the alpha, with F15 the penguin as Ice's
  champion (merged in #57; locked as Ice's champion since F21, built 2026-12-19). The robot's place is postponed.
  **D17 (2026-12-19):** an overworld of islands becomes the first screen (F23, the studio as the
  home island; merged in #65, 2026-12-20, waits for device check 47), and every
  world ends in the dance-off and has a Show level (F24, built on `feature/f24_show_level`: a practice
  field beside the path, danced by the child's own dancer, never judged; device check 48). **D18:** Gate B is dropped; what waited for it is the owner's call.
- **D19 (2026-12-20), the creative core first:** children make their own dances, get creative,
  and dance along with their dancer or watch it dance; worlds, quest and sounds serve that. The
  public TestFlight (R8) waits for F24 (the Show level), a first set of F19 sound effects (moved
  into the alpha) and F9's keeping the phone awake on a TV; then the alpha's scope is frozen (no new
  world, more cards, tempos or purchases before R8). Order: the code, the device checks (M1), the
  release items, R8 with 5–10 families. M4 is rescoped onto R8's observation sheet; F3 is reframed
  as tempos per world.
- **D20 (2026-12-20), a world is whole from the start:** an open world plays its whole band and
  shows its whole backdrop at every stop, in its Show and in the finale; nothing wakes (replaces
  F21's waking world). A world not open yet stays grey on the maps.
- **D21 (2026-12-24), Candy before R8:** the third world (F25, the gingerbread man, its champion,
  and his Cookie Hop; Candy's backdrop, sound and levels) joins the alpha, amending D19's freeze for
  this one world; built on `feature/f25_candy_world`, waits for device checks 49 and 50.
- **D23 (2026-12-24), Clouds before R8 too:** the fourth world (F16, the unicorn, its champion, and
  its Gallop; Clouds' backdrop, sound and levels) joins the alpha the same way; the long leap is kept
  for a later dancer; built on `feature/f16_unicorn_clouds`, waits for device checks 51 and 52.
- **Avatars with special moves (D12, decided):** F13 the robot's dance and the owner's badge
  (built, in the alpha); F14 dino and its roar (built; moved into the alpha by D13), F15 penguin and its waddle (built; in the alpha since
  D16, Ice's champion), F16 unicorn and its Gallop (built; in the alpha since D23,
  Clouds' champion), each with a move of its own.
- **Later:** F4 gallery, F5 art, F17 Apple TV app (`docs/apple-tv.md`), D8 skin tones, Kids Category listing;
  D endless loop skipped.
- **Project settings:** R11, the Xcode project on Xcode 27.2's recommended settings (built). When
  the local Xcode changes again, accept its recommended settings the same way.
