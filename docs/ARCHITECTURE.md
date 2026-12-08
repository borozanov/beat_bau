# BeatBau — Architecture

> **This document is kept up to date.** Every change to module boundaries, dependency rules,
> persisted formats or timing must update it in the same change. Sections marked
> **🟡 Proposed** are designed and approved but not built yet. Sections marked **⚪ Later** are
> designed only far enough that today's code doesn't block them. Sections marked
> **🟢 Current** describe the code as it is.
>
> Last updated: 2026-12-08 (UI smoke tests: §9 storage folder for UI tests, §11, §12; before
> that the documentation pass: §3.1 map, §4.1–4.2 contract, §9 file-format errors)

---

## 1. What the app is

BeatBau is a kids' dance studio where the child is the choreographer. The child puts move
cards on an 8-count "beat train" and an avatar dances them to music. Then, in "Jetzt du!"
mode, the child dances along. There are no scores, no levels and no failure state.
Everything runs on the device: no network, accounts, analytics or third-party code.

## 2. Architectural principles

| Principle | What it means here |
|---|---|
| **One clock** | The audio sample clock is the only source of musical time. Every visual is derived from it. No `Timer`s, no second clock. |
| **Pure core, thin I/O edges** | Models, timing math, synthesis and choreography are pure value types. Audio, disk and display-link live behind protocols at the edge. |
| **Composition root** | `BeatBauApp` is the only place concrete I/O types are created. Everything else receives them as protocols. |
| **The app speaks music; the avatar speaks motion** | The app says *what* is happening musically ("move X on beat 3, off-beat"). The avatar module decides *how* it looks. 🟢 |
| **Never lose a child's work** | Autosave every edit. Persisted formats are versioned and migrated, and an unreadable file is kept, not overwritten. 🟢 |
| **Unidirectional flow** | Views send intents to a store. The store changes value-type state. Views re-render from that state. |

## 3. Module map

### 3.1 🟢 Current

```
┌─ BeatBau app target (iOS only) ─────────────────────────────────────────────────┐
│ BeatBauApp   composition root: creates AudioTransport, JSON repositories,       │
│              DisplayLinkTicker, StorageBootstrap; hands them to the stores      │
│ Views/       StudioView, StageView → AvatarView, BeatTrainView, MoveTrayView,   │
│              MoveCardView, ControlsBar, NowYouView, CardDrag (gesture), Theme   │
│ Audio/       AudioTransport (AVAudioEngine), DisplayLinkTicker (CADisplayLink), │
│              AudioSessionEvent+Notification (reads iOS audio notifications)     │
└───────────────┬────────────────────────────────────────────┬────────────────────┘
                │ import                                      │ import
┌───────────────▼──────────────────────────────┐   ┌─────────▼────────────────────────┐
│ BeatBauCore (local Swift package, iOS+macOS) │──►│ AvatarKit (local Swift package)  │
│  Store/      StudioStore, DancerStore        │   │  Vocabulary: MoveID,             │
│  Models/     Routine, DancerSelection,       │   │   MoveCatalog, StageCue          │
│              Choreography (playhead → cue)   │   │  Rig, Motion, Performer          │
│  Timing/     BeatClock, Transport ◇,         │   │  Appearance: skins               │
│              FrameTicker ◇                   │   │  Avatars: Bau, AvatarCatalog     │
│  Audio/      SoundSynth, AudioSessionEvent   │   │  Rendering: AvatarView           │
│              (+ response rules)              │   └──────────────────────────────────┘
│  Persistence/ codecs, repositories ◇,        │
│              StorageBootstrap                │
│  Studio/     CardDragState                   │
└──────────────────────────────────────────────┘
◇ protocol (implemented in the app target)
```

**Why the split (2026-12-07):** everything in BeatBauCore and AvatarKit builds and tests on a
plain Mac with `swift test`, in about a second, with no iPhone simulator. Only code that needs
iOS (the audio engine, the display link, reading AVAudioSession notifications, the views)
stays in the app target.

### 3.2 Why the avatar moved out (AV-1, 2026-12-07)

Before AV-1 the avatar was tangled into the app:

| Where it was | Coupling | Effect |
|---|---|---|
| `Models/Move.swift` | One `Move` type held card identity (`emoji`) **and** animation (`poseA`/`poseB`). `MoveLibrary` was a hard-coded `switch` over an enum. | A new avatar couldn't animate a move differently; an unknown move ID made the whole save unreadable. |
| `Models/Choreography.swift` | `Routine.pose(at:)` turned the routine into joint angles. | The choreography model depended on one specific body. |
| `Store/StudioStore.swift` | Published `currentPose: Pose`. | The store knew about joints. |
| `Models/Routine.swift` | `characterColor` saved in every routine. | Appearance mixed into choreography. Fixed in AV-2. |
| `Views/StageView.swift` | `beatSpring` decided how the body moves. | Animation feel was a view constant. |
| `Views/CharacterFigure`, `CharacterSkeleton`, `Theme` | One hard-coded humanoid, colours in `Theme`. | No way to add a second avatar or skin. |

## 4. 🟢 AvatarKit — the avatar module

### 4.1 Responsibility

AvatarKit owns **everything about how the dancer looks and moves**:

- **Move vocabulary:** which moves exist, plus the card metadata the app shows (emoji, label, tint).
  Moves are either **core** (every avatar dances them) or **special** (owned by one avatar,
  each with a core **fallback**). See §4.7.
- **Rigs:** the body's joint model (`Pose`, `Limb`) and its geometry (skeleton proportions). Mirroring is a rig operation (`Pose.mirrored()`, built and tested). Sided moves defined with it (for example wave right = wave left mirrored) arrive with F1 in `docs/MVP_PLAN.md` 🟡.
- **Motion:** how each avatar performs each move (two keyframes today; longer keyframe
  tracks 🟡 Phase 2), and behaviors outside the dance 🟡 Phase 2: idle, count-in anticipation,
  finished/celebrate.
- **Appearance:** skins (palettes now; part artwork and accessories later).
- **Avatars:** the catalog of available avatars, each one a motion set and its skins (one humanoid rig and renderer shared by all for now).
- **Rendering:** a single public SwiftUI `AvatarView`.

It does **not** know about routines, slots, repeats, audio, persistence or the store.

### 4.2 Public API (the whole contract)

```swift
// Vocabulary — shared with the app
public struct MoveID: RawRepresentable, Hashable, Codable, Sendable   // "clap", "jump", …
                                                                       // a struct, not an enum: unknown IDs survive decoding
public struct MoveInfo: Identifiable {
    id: MoveID
    emoji: String                    // card picture (artwork later)
    label: LocalizedStringResource   // resolved from AvatarKit's own string catalog
    tint: Color
    owner: AvatarID?                 // nil = core move
    fallback: MoveID?                // special moves only; always a core move
    isCore: Bool                     // owner == nil
}
public struct MoveCatalog {          // a value, so it can be injected; tests build their own
    static let standard: MoveCatalog
    let moves: [MoveInfo]                                 // core and special, in tray order
    func info(_: MoveID) -> MoveInfo?                     // nil for an unknown move
    func card(for: MoveID) -> MoveInfo                    // "?" placeholder for an unknown move
    func trayMoves(for dancer: AvatarID) -> [MoveInfo]    // core + that dancer's specials
}

// What the app tells the avatar, derived from the audio playhead
public enum StageCue: Equatable, Sendable {
    case idle
    case countIn(beat: Int, beatDuration: Duration)
    case dance(DanceBeat)   // move: MoveID?, beat, isOffBeat, beatDuration
    // `.finished` (celebrate) is added with the Phase 2 behaviors.
}

// Choosing an avatar and a skin
public struct AvatarID: Hashable, Codable, Sendable
public struct SkinID:   Hashable, Codable, Sendable
public struct AvatarInfo: Identifiable { id, skins: [SkinInfo] /* picker order */, defaultSkin: SkinID }
public struct SkinInfo: Identifiable { id: SkinID, label: LocalizedStringResource, swatch: Color }
public enum AvatarCatalog { static func info(for: AvatarID) -> AvatarInfo? }   // nil = unknown avatar
// AvatarID.bau (the starter avatar); SkinID.sunny / .berry / .ocean (Bau's skins)
// 🟡 With the second avatar: AvatarCatalog.all and an avatar name label for a dancer picker.

// Rendering
public struct AvatarView: View { init(avatar: AvatarID, skin: SkinID, cue: StageCue) }
// An unknown avatar dances as Bau; an unknown skin shows the avatar's default skin.
```

Everything else (`Pose`, `Limb`, skeletons, keyframes, `Performer`, renderers) is `internal`.
The app cannot reach a joint angle, and that is the point. The compiler enforces it.

### 4.3 Internal structure

```
Packages/AvatarKit/
  Package.swift   iOS 17 (+ macOS 14 so `swift test` runs fast on the Mac), no dependencies
  Sources/AvatarKit/
    Vocabulary/   MoveID, MoveCatalog + MoveInfo, StageCue + DanceBeat          pure
    Rig/          Limb, Pose (+ VectorArithmetic), HumanoidSkeleton              pure
    Motion/       MoveAnimation (2 keyframes), MotionSet, Performer              pure
    Appearance/   Skin (palette), SkinInfo, AvatarInfo, skin IDs                 pure data
    Avatars/      AvatarID/SkinID, AvatarDefinition + AvatarCatalog, Bau         pure data
    Rendering/    AvatarView (public), CharacterFigure (Canvas renderer)        SwiftUI
    Resources/    Localizable.xcstrings (move + skin labels, de/en)
  Tests/AvatarKitTests/   catalog rules, Performer, avatar rules, pose maths, IDs, labels
```

### 4.4 How a beat becomes motion

```
audio frame ─► BeatClock ─► PlayheadPosition ─► Routine.cue(at: playhead, beatDuration:)   [app, pure]
                                                       │  StageCue
                                                       ▼
                                   Performer.pose(for: cue, by: dancer)                   [AvatarKit, pure]
                                                       │  Pose (own animation → special's fallback → neutral)
                                                       ▼
                                   AvatarView animates to it with the beat spring          [AvatarKit, SwiftUI]
                                                       │
                                                       ▼
                                   CharacterFigure draws HumanoidSkeleton + Skin           [AvatarKit, SwiftUI]
```

**Timing rule for avatars:** an avatar may animate *within* a beat, using the
`beatDuration` in the cue to scale its keyframes. It must re-anchor on every new cue and
must never run its own long-lived clock. Drift is therefore impossible: the worst case is
one beat of animation, which is corrected by the next cue.

### 4.5 Extension points (what "a new avatar" or "a new skin" costs)

| You want… | You add… | The app changes? |
|---|---|---|
| A new skin for an existing avatar | One `Skin` value (palette + label) in the avatar's definition | No (the picker reads `AvatarInfo.skins`) |
| A new humanoid avatar (other proportions, other dance style) | An `AvatarDefinition`: skeleton proportions, a `MotionSet` (its own keyframes per move), skins | No |
| A new core move | A `MoveInfo` in the catalog, plus a `MoveAnimation` in **every** motion set (a test enforces this) | No (the tray reads the catalog) |
| A new special move | A `MoveInfo` with `owner` and a core `fallback`, plus a `MoveAnimation` in the owner's motion set only | No |
| A non-humanoid avatar (4 legs, tail) | A new rig + renderer inside AvatarKit | No: the cue contract doesn't change |
| Artwork instead of shapes | A part-based renderer that draws skin-provided images per bone | No |

### 4.6 Rules

- The app depends on AvatarKit. **AvatarKit never imports the app.**
- Every avatar's motion set covers every **core** move plus its **own** special moves
  (enforced by a test).
- Every special move has a fallback, and the fallback is a core move (enforced by a test).
- An unknown `MoveID`, for example from a newer app version, plays the idle behavior and
  never crashes. It is **kept** in the routine on save and shown as a "?" card.
- Persisted identifiers (`MoveID`, `AvatarID`, `SkinID`) are stable strings. Never rename
  one. Retire it with a migration instead.
- An unknown `AvatarID` dances as the starter avatar; an unknown `SkinID` shows the
  avatar's default skin, which always exists by construction.

### 4.7 Core moves, special moves and who dances what

A routine is only a list of move IDs. It is never tied to an avatar: the avatars a routine
"needs" are worked out from its moves when required, never stored.

The routine is always danced by the **child's dancer** (§5). `Performer` decides how each
move is danced (pure, unit-tested):

| Move on the card | Dancer is the move's owner | Dancer is another avatar |
|---|---|---|
| Core move | its animation | its animation |
| Special move | **the special animation** | the **fallback** core move's animation; the card shows a small badge of the owning avatar (🟡 badge arrives with the first special move) |
| Unknown move (newer app) | idle | idle; the card shows "?" and is kept on save |

**Tray rule:** the tray shows `MoveCatalog.trayMoves(for: dancer)`: all core moves plus
the **current dancer's** special moves. Special cards already in a routine from other avatars
stay; they can be moved or removed, but not added from the tray. Switching dancers never
changes a routine; only how its cards are danced changes.

## 5. Dancer, ownership and unlocks (app side)

🟢 **The dancer belongs to the whole app**, not to a routine: one `DancerSelection { avatar, skin }`
held by `DancerStore` (separate from `StudioStore`) and saved in `dancer.json` (§9). Every
routine is danced by it. On load, `resolved()` repairs what this version can't show: an
unknown avatar becomes the starter dancer, a skin the avatar doesn't have becomes its default.

🟡 **Ownership** (built with the second avatar; with one avatar, "known" already means "owned") decides which avatars (and skins) a child can pick. It is app state, not
AvatarKit state. AvatarKit only describes what exists.

```
protocol AvatarOwnership {            // injected into the store; test doubles in tests
    func owns(_ avatar: AvatarID) -> Bool
    func owns(_ skin: SkinID) -> Bool
}
```

| Source | How it's obtained | Stored where |
|---|---|---|
| Starter | Bundled and owned from the first launch | Nothing to store |
| Earned | Unlocked through play in the app | Local progress file (on-device) |
| Purchased ("super premium") | In-app purchase via StoreKit 2, behind a **parental gate** | Verified StoreKit transactions; nothing of our own |

Ownership is made of these three sources combined. In the MVP, before earning or
purchasing exists, only the starter source is active.

**Rules**
- All avatar content (rigs, moves, skins) ships in the app. Ownership only unlocks it. That
  makes the guest preview for shared dances (§6) and offline use possible.
- **Earning never judges the dance.** There are no scores, levels or failure, so unlocks
  reward taking part (for example "made 3 dances", "danced Jetzt du! 5 times"), never quality.
  The exact rules are a Phase 2 design.
- Kids Category: every purchase prompt and "Restore purchases" sits behind the parental gate.
  There are no purchase nudges in the child's flow; a locked avatar is simply shown, calmly,
  with no urgency.
- If ownership is lost (refund, or progress lost on reinstall), the dancer resets to the starter avatar. Routines
  are unaffected because of the fallback rule (§4.7).
- StoreKit's link to Apple is the only exception to "nothing leaves the device". No third-party code is involved.

Open for Phase 2: the earning rules, and whether earned progress should survive a
reinstall (for example via iCloud key-value storage, which is Apple-only).

## 6. ⚪ Sharing (later, not in the MVP)

Designed now only so that Phase 1 formats don't block it.

- A shared dance is a file of the app's own type, sent with the system share sheet (behind
  the parental gate). There is no backend.
- Contents: `{ schemaVersion, routine, author: DancerSelection, requires: [AvatarID] }`.
  `requires` is a copy of information that could be derived, so that an older app version
  can still say "needs Dino" for moves it doesn't know.
- **Importing creates an editable copy.** The original file is never changed. On the receiving device:
  - it can be watched once with the **sender's avatar as a guest dancer** (the content is bundled, see §5);
  - it plays and can be danced along to (Jetzt du!) with the child's own dancer, using fallbacks;
  - it can be edited under the tray rule (§4.7).
- There is no read-only mode: the child is never told "you can't".
- An imported file is **untrusted input**: size limit, version check, unknown IDs kept but never trusted.

## 7. 🟢 Timing and audio–visual sync

- `SoundSynth` (pure) renders one 8-count bar and a 4-beat count-in as sample arrays.
- `AudioTransport` queues them back to back on an `AVAudioPlayerNode`, sample-exact.
- `DisplayLinkTicker` calls `StudioStore.tick()` every display frame. The store reads
  `Transport.currentFrame` (player sample time, advanced by host time since the last render,
  minus output latency), and `BeatClock` turns that into a `PlayheadPosition`.
- Lit slot, avatar cue and the Jetzt du! card are all derived from that one position.
- **Tempo rule:** `44_100 × 60 / BPM` must be a whole number, so there's no rounding drift.

**What the system does to audio.** `AudioTransport` listens for the system's audio
notifications. A pure `AudioSessionEvent` reads each one, and its `response` decides what happens
(unit-tested for every case):

| Event | Response |
|---|---|
| Interruption began (call, Siri, alarm) | Stop playback |
| Interruption ended | Get ready again in the background. BeatBau never resumes by itself; the child presses play |
| Output device lost (headphones unplugged) | Stop playback, so the music doesn't jump to the loudspeaker |
| Other route change (headphones plugged in, …) | Nothing; playback continues |
| Engine configuration change | Stop playback, then get ready again in the background |
| Media services reset | Stop, replace the engine and player, then get ready again in the background |

**The session is never activated on the main thread in normal use.** Activation blocks while
the system routes audio (longer with Bluetooth), so `prepare()` (at launch and after the events
above) runs it off the main actor: the asynchronous `activate(options:)` on iOS 27, a background
thread before that. Only if play is tapped before that finished does `start(clock:)` activate
on the main thread, and it logs that so device tests can spot it.

Stopping the player is all the store needs: `isPlaying` turns false and its next frame stops
playback, exactly as at the end of a routine.

## 8. 🟢 State and data flow

```
View intent ─► StudioStore.edit { Routine mutation (pure, throws on invalid) } ─► autosave via RoutineRepository
                         │
                         └──► @Observable state ─► Views re-render

Skin tap   ─► DancerStore.setSkin ─► autosave via DancerRepository ─► stage re-renders
```

- `Routine` is a value type that validates its own changes (`RoutineError`).
- A rejected change leaves state untouched and is logged.
- Changes made while playing (cards, skin) show up immediately; repeat applies at the next
  play. Every performance counts in (5-6-7-8); there is no switch for it.

## 9. 🟢 Persistence

Everything lives in `Application Support/` on the device. Every write is atomic.

| File | Current format | Codec |
|---|---|---|
| `routine.json` | v2: `{ "schemaVersion": 2, "routine": { "slots", "repeatCount" } }` | `RoutineFileCodec` (also reads v1, which had `isMirrored`/`hasCountIn`, and v0, the unversioned PoC format) |
| `dancer.json` | v1: `{ "schemaVersion": 1, "avatar": "bau", "skin": "ocean" }` | `DancerFileCodec` |

Both codecs are pure. They reject a file from a newer app version
(`FileFormatError.newerVersion`) and a version no app version writes: missing where one is
required, zero or negative (`FileFormatError.invalidVersion`). JSON is written with sorted keys,
so files are stable.

**Launch-time bootstrap.** `StorageBootstrap` runs in the composition root before any store
reads a file. A pure `StoragePlanner` looks at both files' contents and returns the actions:

| On disk | Actions, in order |
|---|---|
| Damaged or newer-version file | Set it aside as `<name>.unreadable-<UTC timestamp>.json` (never overwritten; the app starts fresh) |
| No current file of a kind (missing, or just set aside) and a kept copy this version can read | Restore the newest readable kept copy. A current file is never replaced, so if the child already started something new, the kept copy stays on disk (a future routine gallery can offer it) |
| v0 routine, no readable dancer | Write `dancer.json` with the old colour as Bau's skin, then rewrite the routine in the current format |
| v0 routine, dancer exists | Rewrite the routine in the current format |
| v1 routine | Rewrite it in the current format (v2 dropped the mirror and count-in switches) |
| Current files | Nothing |

The dancer is written before the routine, so a stop in between is finished by the next
launch; planning again after applying yields nothing (both are tested).

**Unknown move IDs** are kept as-is and round-tripped (§4.6).

**Evolving a saved format.** A file written by a newer build must never cost an older build
the child's cards (testers switch between TestFlight builds). So:

| Change | Rule |
|---|---|
| New optional field | Decode with `decodeIfPresent` and a default. No version bump. |
| New case in a saved enum | The enum decodes leniently: an unknown value becomes a documented default (`RepeatCount` → ×1). Identifiers (`MoveID`, `AvatarID`, `SkinID`) are string structs and already survive unknown values. |
| Renamed, removed or re-meant field | Bump `schemaVersion`, and teach the codec to read the old version and the planner to migrate it (with tests, like v0 → v1 and v1 → v2). |

An older build that reads a lenient default and then saves loses only that one value
(for example ∞ becomes ×1), never the routine. The same holds for the dancer: if an older
build doesn't know the saved avatar or skin, it shows the starter (or the default skin), and
the next skin tap saves that choice over the newer one. That is accepted; it only happens
when going back to an older build.

**After launch.** The repositories apply the same rule: a file that can't be read when a store
loads it is set aside first (`UnreadableFileKept` is thrown, the store logs it and starts fresh),
so a later autosave never overwrites it. The only remaining risk is the rename itself failing
(an I/O error), which is logged.

**UI tests keep their own files.** Launched with `-storageFolder <name>`, the app keeps its
files in `Application Support/UITests/<name>/` instead (`StorageDirectory`, chosen once in the
composition root). Each UI test starts empty and never touches a child's routine; relaunching
with the same name finds the files again. A name with anything but letters, digits, `-` and `_`
is ignored, so it can't point outside `Application Support/`.

🟡 **Ownership** (Phase 2): earned progress in its own local file; purchases from StoreKit (§5).

## 10. Dependency rules

| Module | May depend on | Must not depend on |
|---|---|---|
| AvatarKit | SwiftUI, Foundation | anything else in the project |
| BeatBauCore (package) | AvatarKit, Foundation, Observation, CoreGraphics, os | the app target, SwiftUI views, AVFoundation, iOS-only APIs (it must build on macOS) |
| … Models (Routine, DancerSelection) | AvatarKit vocabulary (`MoveID`, `StageCue`, `AvatarID`, `SkinID`) and read-only `AvatarCatalog` lookups | Store |
| … Timing | Foundation | everything else |
| … Persistence | Models, AvatarKit IDs | Store |
| … Stores (`StudioStore`, `DancerStore`) | Models, Timing protocols, repository protocols, AvatarKit public API (no `AvatarView`), `AvatarOwnership` protocol 🟡 | concrete audio/persistence types, each other |
| Ownership 🟡 | AvatarKit IDs, StoreKit (purchase source only), Persistence | Store, Views |
| App: Audio | BeatBauCore protocols and rules, AVFoundation, QuartzCore | Store internals, Views |
| App: Views | BeatBauCore public API, AvatarKit public API | concrete I/O types |
| BeatBauApp | everything (composition root) | — |

## 11. Testing strategy

| Suite | Location | Runs | Covers |
|---|---|---|---|
| **Unit: BeatBauCore** | `Packages/BeatBauCore/Tests/Unit` | `cd Packages/BeatBauCore && swift test` (Mac, no simulator, ~0.1 s) | Routine, BeatClock, SoundSynth, StudioStore and DancerStore with test doubles, StageCue mapping, DancerSelection, file codecs, storage planner, drag state, audio response rules, the UI tests' storage folder |
| **Unit: AvatarKit** | `Packages/AvatarKit/Tests` | `cd Packages/AvatarKit && swift test` (Mac, no simulator) | Pose maths, mirroring, Performer cue→pose and fallback, catalog and avatar rules, labels from the package catalog |
| **Integration** | `BeatBauTests/Integration` (tag `integration`) | iPhone simulator, before a PR / in CI | JSON repositories and the storage bootstrap (migration, setting aside, restoring) on the real iOS file system |
| **Platform** | `BeatBauTests/Platform` | iPhone simulator, with the integration tests | Reading AVAudioSession notifications (types that only exist on iOS) |
| **UI smoke** | `BeatBauUITests` (XCTest) | iPhone simulator: CI after every merge to `main`, on demand, and before release | build → play (count-in, stops at the end) → Jetzt du! (counts, offers play again, closes) → relaunch restores cards, repeat and skin. Real audio; each test has its own storage folder (§9) |
| Device | `docs/device-check.md` | per release | sync, latency per output, drag feel, interruptions |
| **CI** | `.github/workflows/ci.yml` | every pull request and push to `main` | Stage 1 `unit`: both packages with `swift test` on `xcode-27` (Xcode 27.2), no simulator. Stage 2 `integration`: the app's tests on iPhone 18 Pro / iOS 27.2 (`xcode-27`, Xcode 27.2), **only after stage 1 passed**. Stage 3 `ui`: the UI smoke tests after stage 2, on pushes to `main` and on demand only, not on pull requests; one simulator (no parallel clones), and a failed run prints each failed test's message and timed steps in the log (`.github/scripts/print_test_failures.py`) |

**Where a new test goes:** pure logic → the package's `Tests/Unit` (runs on the Mac). Only a
test that needs the iOS file system, an iOS-only API or the running app goes into
`BeatBauTests` (simulator). Keep the simulator suite small; it needs scarce Xcode 27 machines.

Rules: Swift Testing, AAA, one behavior per test, `test_<method>_<condition>_<outcome>`,
stubs for input and mocks for side effects, never mock value types.

## 12. Decision log

| Date | Decision | Status |
|---|---|---|
| 2026-11 | Audio clock is the single time source; no Timers | 🟢 Accepted |
| 2026-11 | `SWIFT_DEFAULT_ACTOR_ISOLATION` removed; `@MainActor` explicit | 🟢 Accepted |
| 2026-11 | Mirror implemented once, as a pose transform | 🟢 Accepted (moves into AvatarKit) |
| 2026-12-07 | Bundle ID `com.getbetter.guide.BeatBau` is final | 🟢 Accepted |
| 2026-12-07 | Avatar decoupled into AvatarKit; app ↔ avatar contract is `StageCue` | 🟢 Built (AV-1) |
| 2026-12-07 | `MoveID` is a string struct, not an enum, so unknown moves survive a load and save | 🟢 Built (AV-1) |
| 2026-12-07 | Starter avatar ID `bau`; its skins keep the old colour IDs `sunny`/`berry`/`ocean` so AV-2's migration is 1:1 | 🟢 Built (AV-1) |
| 2026-12-07 | AvatarKit packaging: local Swift package (compiler-enforced boundary, fast `swift test`) | 🟢 Accepted |
| 2026-12-07 | One shared humanoid rig now; other rigs later behind the same cue contract | 🟢 Accepted |
| 2026-12-07 | The dancer (avatar + skin) belongs to the whole app, not to a routine | 🟢 Accepted |
| 2026-12-07 | Avatars have special moves with a core fallback; a routine is never tied to an avatar | 🟢 Accepted |
| 2026-12-07 | Tray shows core moves + the current dancer's special moves | 🟢 Accepted |
| 2026-12-07 | Avatars are starter, earned in the app, or bought ("super premium", parental gate) | 🟢 Accepted |
| 2026-12-07 | Sharing is after the MVP; imports become editable copies (no read-only mode) | 🟢 Accepted |
| 2026-12-07 | AV-2 and A built together: one launch-time migration serves both | 🟢 Built |
| 2026-12-07 | `DancerStore` separate from `StudioStore` | 🟢 Built (AV-2) |
| 2026-12-07 | Versioned save files; old formats migrated and unreadable files set aside once, at launch, by a pure planner | 🟢 Built (A) |
| 2026-12-07 | Ownership store and avatar picker wait for the second avatar | 🟢 Accepted |
| 2026-12-07 | CI on GitHub Actions: `xcode-27` runner pinned to Xcode 27.2, read-only token, actions pinned to commits, runs on every pull request and on `main` | 🟢 Built |
| 2026-12-07 | Controls simplified to repeat + play: count-in always on, no mirror switch (sides become move cards); routine format v2 | 🟢 Built |
| 2026-12-07 | Platform-neutral app code moved into the BeatBauCore package; unit tests run on a plain Mac, only integration and iOS-only tests on the simulator; CI runs unit first, simulator after | 🟢 Built |
| 2026-12-08 | Unit CI stage on `xcode-27`, not `macos-26`: Xcode 26's SwiftPM doesn't compile String Catalogs, so AvatarKit's label tests failed; same toolchain as local now | 🟢 Built |
| 2026-12-08 | UI smoke tests (R6) with real audio and a storage folder per test (`-storageFolder`); in CI after integration on `main` and on demand, not on pull requests, to spare the scarce simulator machines | 🟢 Built |
