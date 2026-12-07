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
Packages/AvatarKit/    the dancer (moves, rig, motion, skins, AvatarView); app talks to it via StageCue
Packages/BeatBauCore/  platform-neutral app logic, builds and tests on macOS
  Models/ Timing/ Audio/ (SoundSynth, audio response rules) Persistence/ Store/ Studio/
  Tests/Unit/          all unit tests, test doubles in Support/
BeatBau/               iOS app target
  Audio/               AudioTransport, DisplayLinkTicker, reading AVAudioSession notifications
  Views/               SwiftUI views and the card drag gesture, no business logic
  BeatBauApp           composition root: the only place real audio/disk/display-link are created
BeatBauTests/          iPhone simulator only
  Integration/         JSON repositories + launch migration on the real iOS file system
  Platform/            iOS-only API tests (AVAudioSession notifications)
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
# Unit tests: fast loop, on the Mac, no simulator (~1 s)
cd Packages/BeatBauCore && swift test
cd Packages/AvatarKit && swift test

# Build the app
xcodebuild build -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro'

# Integration + iOS-only tests on the simulator
xcodebuild test -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:BeatBauTests
```

**Where code goes:** anything that doesn't need iOS (models, timing, persistence, stores, pure
rules) goes into `Packages/BeatBauCore` with its unit tests in `Tests/Unit`. Only iOS-only code
(audio engine, display link, AVAudioSession, views) stays in the app target, and only tests
that need the simulator go into `BeatBauTests` (`Integration/`, `Platform/`).

## CI
`.github/workflows/ci.yml`, on every pull request and push to `main`, in two stages:
1. `unit`: `swift test` for both packages on `xcode-27` (Xcode 27.2), with no simulator.
2. `integration`: `BeatBauTests` on the `xcode-27` runner (Xcode 27.2, iPhone 18 Pro iOS 27.2),
   only after `unit` passed.

When the local Xcode changes, update `XCODE_APP` there in the same commit. Actions are pinned
to commit SHAs; keep it that way. Both stages use the same Xcode on purpose: `macos-26`'s Xcode 26
doesn't compile String Catalogs in `swift test`, so AvatarKit's label tests failed there.

## Roadmap (PoC → MVP)
- **Phase 0 — Foundation:** project context ✅, bundle ID ✅, device validation of
  audio-visual sync (`docs/device-check.md`, pending). Gates the Phase 1 sync tuning.
- **Phase 1 — Hardening + avatar decoupling**, in this order:
  AV-1 extract AvatarKit package (no behaviour change) ✅ → AV-2 + A (built together):
  app-wide dancer, versioned save files, launch-time migration, unreadable files kept ✅ →
  B cancelled-drag cleanup ✅ → C audio interruption/route handling ✅ → simplified controls (repeat + play,
  count-in always on, routine format v2) ✅ → D endless loop.
  Visual lead for the beat hit waits for device results.
- **Phase 2 also gets:** sided move cards (for example wave left / wave right, built by
  mirroring poses in AvatarKit), avatar behaviours (idle, count-in, celebrate), keyframe tracks
  beyond A/B, a second avatar/skins as content.
- **Phase 2 — MVP features:** scope pending (multiple routines, tracks, more moves, art).
- **Phase 3 — Release:** privacy manifest, parental gate, accessibility, localization,
  icon, UI smoke tests, TestFlight.
