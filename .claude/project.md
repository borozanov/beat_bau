# BeatBau — project context

## Goal
A kids' dance studio where the child is the choreographer: picture cards on an 8-count
"beat train", a character dances them to music, then "Jetzt du!" mode to dance along.
No scores, no levels, no failure state. German first, English second.
Current stage: moving from proof of concept to MVP (see "Roadmap" below).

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
Packages/AvatarKit/  the dancer (moves, rig, motion, skins, AvatarView); app talks to it via StageCue
BeatBau/
  Models/        Routine, Choreography (playhead → StageCue)              pure Swift, value types
  Timing/        BeatClock, PlayheadPosition, Transport + FrameTicker    pure Swift + protocols
  Audio/         SoundSynth (pure), AudioTransport, DisplayLinkTicker    I/O boundary
  Persistence/   RoutineRepository protocol, JSONRoutineRepository       I/O boundary
  Store/         StudioStore (@MainActor @Observable, all collaborators injected)
  Views/         SwiftUI views, no business logic
  BeatBauApp     composition root: the only place real audio/disk/display-link are created
BeatBauTests/
  Unit/          fast, no disk/audio/display
  Integration/   real JSON repository against a temp directory
  Support/       test doubles (stubs/mocks for Transport, FrameTicker, RoutineRepository)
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
   effect (moving onto an occupied slot swaps). Persisted formats need a migration path
   before they change; follow "Evolving a saved format" in `docs/ARCHITECTURE.md` §9
   (for example, new enum cases decode leniently).
6. **Text is minimal.** Only move labels and "Jetzt du!" are visible text; everything else is
   an icon with a localized VoiceOver label in `Localizable.xcstrings` (de + en).
7. **Touch targets ≥ 60 pt.**
8. **No force unwraps** outside tests. All error paths log via `os.Logger` and leave state valid.
9. Test names: `test_<method>_<condition>_<expectedOutcome>`.

## Commands
Run from the repository root (`BeatBau/`).

```bash
# Build
xcodebuild build -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro'

# Fast unit tests (no disk)
xcodebuild test -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:BeatBauTests -skip-testing:BeatBauTests/JSONRoutineRepositoryTests -skip-testing:BeatBauTests/JSONDancerRepositoryTests -skip-testing:BeatBauTests/StorageBootstrapTests

# Unit + integration
xcodebuild test -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:BeatBauTests

# AvatarKit package (Mac, fast)
cd Packages/AvatarKit && swift test
```

## CI
`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`: AvatarKit
`swift test` and the app's unit + integration tests, on the `xcode-27` runner with Xcode 27.2
and the iPhone 18 Pro (iOS 27.2) simulator. When the local Xcode changes, update `XCODE_APP`
there in the same commit. Actions are pinned to commit SHAs; keep it that way.

## Roadmap (PoC → MVP)
**The plan is `docs/MVP_PLAN.md`** (a kept document): what's done, what's left in order (M1 device
validation, M2 content and features, M3 release readiness), what's out of scope, and the open
decisions D1–D7. Update its status in the same pull request as the work.

In short:
- **Done:** Phase 0, AvatarKit (AV-1), app-wide dancer + versioned saves (AV-2 + A), review fixes,
  CI, B cancelled drags, C audio interruptions, simplified controls (routine v2), audio session off
  the main thread (device confirmation pending), BeatBauCore split (#8).
- **Skipped for now:** D endless loop.
- **Next:** device validation; decisions D1–D7; release-readiness items that don't depend on scope.
