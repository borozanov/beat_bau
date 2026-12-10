# BeatBau on the TV — research and integration plan

> **Status: parked until after the alpha, and only if F9's evaluation on real TVs goes well (D14,
> decided 2026-12-10). Nothing here is built.**
> D14 chose AirPlay first: F9, in the alpha (`docs/airplay-tv.md`). This file is the research and
> the plan for **F17**, BeatBau as an Apple TV app, listed in `docs/ROADMAP.md` §5. Its
> recommendation below (the Apple TV app first) was not taken; the rest stands. Check the facts
> again when F17 starts, since tvOS, the hardware and Apple's rules change every year. Branch then:
> `feature/f17_apple_tv_app`.
>
> Sources: Apple's tvOS 27.2 SDK in Xcode 27.2 on this Mac (what's available on tvOS was read from
> the SDK's own interfaces), a compile test of today's code for tvOS (§3), and the web pages listed
> at the end.

## TL;DR

- **Recommended: a native Apple TV app** (tvOS), built from the same Xcode target as the iPhone
  app, with the same bundle ID (one App Store purchase covers both). **tvOS 27 minimum**, which
  means the newest models: Apple TV 4K 2nd, 3rd and 4th generation.
- **Most of the code already runs on tvOS.** AvatarKit and BeatBauCore compile for tvOS 27 with no
  change. The app target fails on one thing: the card drag (`DragGesture` doesn't exist on tvOS).
- **The real work is four things:** TV screens driven by focus and the Siri Remote; saving to
  `UserDefaults`, since Apple TV apps get no lasting file storage; a tvOS icon and Top Shelf
  image; and one Xcode target for two platforms.
- **F8 makes the TV possible.** "Tap fills" becomes "click fills": focus a card on the shelf, click,
  and it rides to the next free wagon. Nothing in the stores changes.
- **The biggest risk is sync** between the dancer on the TV and the sound from TV speakers, a
  soundbar or HomePods. The one-clock rule still holds, but this has to be measured on a real
  Apple TV first (§6).
- **Size: M–L.** A short spike first (S) to measure sync and check saving on a real Apple TV.

## 1. Three ways onto the TV, all Apple-only

No third-party code in any of them (D10 already ruled out Chromecast).

| | **A. Apple TV app** (recommended) | **B. AirPlay second screen** (F9, D10) | **C. Apple TV app + iPhone as controller** |
|---|---|---|---|
| What it is | BeatBau runs on the Apple TV itself | The iPhone app draws a stage-only view on the TV through AirPlay | A, plus the phone becomes the studio over the home network |
| Hardware | Apple TV 4K (2nd gen or later) | iPhone + Apple TV or an AirPlay 2 TV (Samsung, LG, Sony, …) | Apple TV + iPhone |
| Builds the dance on | The TV, with the Siri Remote | The phone | The phone |
| Sound comes from | Apple TV → HDMI (TV, soundbar) or HomePods | The TV through AirPlay | Apple TV |
| Sync | One device makes sound and picture; the TV keeps them together over HDMI | Two devices; AirPlay audio is buffered (about 2 s); hardest | Like A |
| Shared code | Packages and audio unchanged; new TV screens | New external-display scene on iOS | Like A, plus a connection (`DeviceDiscoveryUI`, Network framework) |
| Fits the rules | Yes | Yes | **No, as written:** iron rule 4 says no network. Local network only, but it needs a decision |
| App Store | Adds tvOS to the same app record | Nothing new | Like A |
| Size | M–L | M–L | L, after A |

**Why A first.** The living room is where "Jetzt du!" shines: a big dancer and a big card, from
across the room, with no phone needed. Sound and picture leave the same box over the same HDMI
cable, so the TV's own lip sync keeps them together; with AirPlay the phone's picture and the TV's
sound travel different ways with different delays. And 90 % of the code is already shared.

B stays a good later step (F9) for families with a non-Apple TV. C waits for a decision on rule 4.

## 2. The hardware: "the newest models"

tvOS 27 (2026) runs on **Apple TV 4K 2nd generation or later**. It dropped the Apple TV HD (2015)
and the first Apple TV 4K (2017); those stay on tvOS 26.

| Model | Year | Chip | Notes |
|---|---|---|---|
| Apple TV 4K (4th generation) | 2026 | A19 | 128 GB, HDMI 2.1 (up to 4K at 60 fps), Wi-Fi 7, Bluetooth 6, Thread, Gigabit Ethernet; Siri Remote (4th generation); up to four HomePods |
| Apple TV 4K (3rd generation) | 2022 | A15 Bionic | Wi-Fi model and Wi-Fi + Ethernet model |
| Apple TV 4K (2nd generation) | 2021 | A12 Bionic | The oldest box on tvOS 27 |

**Proposal: tvOS 27.0 minimum** (`TVOS_DEPLOYMENT_TARGET = 27.0`). The iPhone app stays at iOS 17.

- It is exactly the three boxes above, and they all get tvOS 27, so testers will be on it.
- `AudioTransport` already uses the non-blocking session activation (`activate(options:)`) on
  iOS 27. On tvOS that API also starts at 27, so the audio code needs no tvOS-only branch.
- One OS version to test. Owners of an Apple TV HD or a first Apple TV 4K can't install it; accepted.

**The remote.** Apps can rely on the clickpad (swipe or press the edges to move focus, click to
choose), **Back** and **Play/Pause**. Back opens the screen above; at the top it goes to the
Home Screen (Apple's rule). The TV and Siri buttons belong to the system. BeatBau uses nothing
else, so it works the same with any Siri Remote, and game controllers move focus too, at no extra
cost.

**Simulator.** Xcode 27.2 has Apple TV 4K 2nd, 3rd and 4th generation devices, but the **tvOS 27.2
simulator runtime isn't installed** on this Mac (a download of several GB, through Xcode's
Components settings or `xcodebuild -downloadPlatform tvOS`). Compiling for tvOS doesn't need it.

## 3. What already works: a compile test (2026-12-10)

Today's code, built for tvOS 27.2 with Xcode 27.2. Only build settings were overridden on the
command line; no file was changed.

| Part | Result |
|---|---|
| AvatarKit | **Builds.** Canvas drawings, keyframe animations and its string catalog all work on tvOS |
| BeatBauCore | **Builds.** Stores, models, timing, codecs |
| App target | **One error:** `CardDrag.swift`, `DragGesture` is unavailable on tvOS |

New warnings on tvOS 27. They are the same on iOS 27; the iPhone build doesn't show them only
because it targets iOS 17:

| Warning | Replacement (iOS 27 / tvOS 27) |
|---|---|
| `AVAudioPlayerNode.play()` deprecated | `playAudio()`, which throws |
| `AVAudioEngine.connect(_:to:format:)` deprecated | `connectNode(_:to:format:)`, which throws |
| `AVAudioSession.InterruptionType` / `InterruptionOptions` deprecated | `AVAudioSessionDidBecomeInactiveNotification` and `AVAudioSessionResumptionRecommendationNotification` |
| No tvOS app icon | A layered "App Icon & Top Shelf Image" set (§7) |

The deprecated calls still work. Moving to the new ones touches the iPhone's audio path and its
device checks, so it has its own entry, I-024 in `issues/todo.md`, not part of F17.

### Compiles is not the same as works

| Area | iPhone today | On Apple TV | What changes |
|---|---|---|---|
| **Input** | Cards and wagons react to `onTapGesture` | Nothing is reachable without **focus**; a tap handler on a plain view never gets focus | TV screens use `Button`s with the system focus effect |
| **Drag and drop** | Place anywhere, swap, drag off | No `DragGesture` on tvOS | No drag on the TV: click fills (F8), click on a wagon removes. Moving a card between wagons is an open question (§9) |
| **Haptics** | `sensoryFeedback` ticks | Compiles (tvOS 17+), does nothing | Nothing; shared views can keep it |
| **Saving** | JSON files in `Application Support/` | Apps get **500 KB of lasting storage, in `UserDefaults` only**; everything else may be purged. A developer test on a tvOS 26.5 device found `Application Support` missing and not creatable | `UserDefaults`-backed repositories using the same codecs (§4.3) |
| **Screen** | Portrait and landscape, size classes | Always landscape, **1920 × 1080 points** (drawn at 2× on a 4K TV); keep content **60 pt** from the top and bottom and **80 pt** from the sides | A TV layout of its own (§5) |
| **Text** | Move labels at 15 pt | tvOS minimum is **23 pt** (body text 29 pt) | TV sizes for labels and the count-in |
| **Sheets** | Dancer picker as a sheet, Jetzt du! full screen | Both work; Back closes them | Back and Play/Pause wired in |
| **Audio** | `.playback` session, `AVAudioEngine` | Same APIs on tvOS; output is HDMI, a soundbar, Bluetooth headphones or HomePods | Same transport; sync to be measured (§6) |
| **Leaving the app** | Lock, call, background → stop | Home button, screen saver, sleep → the scene leaves `.active` → stop | Nothing: `BeatBauApp` already stops on that |
| **VoiceOver, Reduce Motion, de/en** | Labels in `Localizable.xcstrings` | The same | Nothing |

## 4. Architecture

The layers and rules stay as they are (`docs/ARCHITECTURE.md`): pure core, I/O behind protocols,
one composition root, one clock. Only the outer ring (views, the persistence adapters, the
composition root) learns about the TV.

```
                     ┌──────────── BeatBau app target: iPhone, iPad, Apple TV ─────────────┐
                     │ BeatBauApp      composition root; picks per platform:               │
                     │                 iOS  → JSON files + StorageBootstrap, StudioView    │
                     │                 tvOS → UserDefaults repositories,   TVStudioView    │
                     │ Audio/          AudioTransport, DisplayLinkTicker: shared, unchanged│
                     │ Views/          shared: StageView parts, MoveCardView, NowYouView,  │
                     │                 SplashView, Theme                                   │
                     │                 iOS only: StudioView, BeatTrainView, MoveTrayView,  │
                     │                 CardDrag, ControlsBar, DancerPickerView             │
                     │ Views/TV/       tvOS only: TVStudioView, TVTrain, TVShelf,          │
                     │                 TVControls, TVDancerPicker                          │
                     └───────────────┬─────────────────────────────────────┬───────────────┘
                                     ▼                                     ▼
                     BeatBauCore (iOS, tvOS, macOS)  ──────────►  AvatarKit (iOS, tvOS, macOS)
                     + KeyValue repositories                      unchanged
```

Which views are shared is a starting point: `ControlsBar` and `DancerPickerView` compile on tvOS
and may well be shared with TV sizes instead of copied. That is settled while building step 4,
not now.

### 4.1 One target, two platforms

Add Apple TV to the existing `BeatBau` target's supported destinations instead of adding a
second app target.

| Build setting (app target) | Today | With the TV |
|---|---|---|
| Supported destinations | iPhone, iPad | iPhone, iPad, **Apple TV** |
| `SUPPORTED_PLATFORMS` | from `SDKROOT = iphoneos` | `iphoneos iphonesimulator appletvos appletvsimulator` |
| `SDKROOT` | `iphoneos` | `auto` |
| `TARGETED_DEVICE_FAMILY` | `1,2` | `1,2,3` |
| `TVOS_DEPLOYMENT_TARGET` | — | `27.0` |
| `IPHONEOS_DEPLOYMENT_TARGET` | `17.0` | `17.0` |
| `PRODUCT_BUNDLE_IDENTIFIER` | `com.getbetter.guide.BeatBau` | **the same** (the bundle ID is final) |

- **Same bundle ID, one purchase.** Apple's universal purchase needs the same bundle ID on every
  platform: one App Store Connect record with an iOS and a tvOS platform, one TestFlight app.
- **Files for one platform only** use the synchronized folder's platform filters: `Views/TV/` builds
  for tvOS only; `CardDrag.swift` and the iPhone studio views for iOS only. No `#if os(tvOS)`
  scattered through views; the composition root is the one place that chooses.
- **Packages** declare tvOS next to iOS: `.tvOS(.v17)` in both `Package.swift` files (the same
  floor as iOS; the app sets 27). Nothing else changes there.
- **Test targets stay iPhone-only.** `BeatBauTests` and `BeatBauUITests` keep running on the
  iPhone 18 Pro simulator.
- *Considered and not proposed:* a separate `BeatBauTV` target. It would keep the iOS target
  untouched, but duplicate its build settings and Info.plist keys and need the `Audio/` files and
  shared views in two targets. One target with platform filters is less to keep in step.

### 4.2 The composition root picks per platform

`BeatBauApp` stays the only place concrete I/O types are made. It is also the only place with a
platform switch:

```swift
#if os(tvOS)
let routines = KeyValueRoutineRepository(store: UserDefaults.standard)
let dancers  = KeyValueDancerRepository(store: UserDefaults.standard)
// root view: TVStudioView(store:dancerStore:)
#else
// StorageDirectory + StorageBootstrap + JSON repositories, as today
// root view: StudioView(store:dancerStore:)
#endif
```

`StudioStore`, `DancerStore` and `SplashStore` don't change. Their intents are already what a
remote needs: `tapTrayCard`, `tapSlot`, `cycleRepeat`, `clearAll`, `undoClearAll`,
`togglePlayback`, `play`, `stop`, `setAvatar`, `setSkin`.

### 4.3 Saving on the Apple TV

Apple TV apps keep **500 KB** in `UserDefaults` for good; files elsewhere can be purged when space
runs low. BeatBau's files are tiny (`dancer.json` about 60 bytes, `routine.json` a few hundred),
and even an F4 gallery of 100 dances would stay far below the limit.

- New in `BeatBauCore/Persistence`: `KeyValueRoutineRepository` and `KeyValueDancerRepository`,
  behind the existing `RoutineRepository` and `DancerRepository` protocols. They store the
  **same versioned bytes** the JSON files hold, through `RoutineFileCodec` and `DancerFileCodec`,
  so §9's rules apply unchanged (a newer or damaged value is set aside under its own key, never
  overwritten).
- They talk to a small `KeyValueStore` protocol (`data(forKey:)`, `set(_:forKey:)`) that
  `UserDefaults` already satisfies; the unit tests use an in-memory double. Pure, tested with
  `swift test` on the Mac.
- No `StorageBootstrap` on tvOS: there are no old files to migrate.
- UI tests on the TV (later) get the same isolation as on the iPhone through a
  `UserDefaults(suiteName:)` per test, named by the existing `-storageFolder` argument.
- *Not proposed:* iCloud key-value storage or CloudKit. They would send data off the device
  (iron rule 4), and BeatBau doesn't need more than 500 KB.

### 4.4 Audio and the clock

`AudioTransport` and `DisplayLinkTicker` are shared as they are. The playhead keeps subtracting
the output latency tvOS reports (HDMI, Bluetooth or AirPlay to HomePods); `CADisplayLink` ticks
with the TV's refresh (usually 60 Hz, 50 Hz in some regions). No new clock, no `Timer`.

## 5. The TV screens (proposal, to be tuned in Xcode previews)

The child sits on the couch with the Siri Remote. Everything is reachable by moving focus and
clicking; nothing needs reading.

```
 ┌─ 1920 × 1080 pt; content kept 80 pt from the sides and 60 pt from top and bottom ──────────┐
 │                                                                                           │
 │  ┌──────────────── stage ────────────────┐      ┌──────────── shelf ─────────────────┐    │
 │  │ (face)                    [Jetzt du!] │      │  card  card  card  card  card      │    │
 │  │                                       │      │  card  card  card  card            │    │
 │  │              the dancer               │      └────────────────────────────────────┘    │
 │  │                                       │          [ play ]  [ ×1 ]  [ bin ]             │
 │  └───────────────────────────────────────┘                                                │
 │                                                                                           │
 │  ┌──────────────────── the beat train: 8 wagons in one row ─────────────────────────────┐ │
 │  │   [1]     [2]     [3]     [4]     [5]     [6]     [7]     [8]                       │ │
 │  └──────────────────────────────────────────────────────────────────────────────────────┘ │
 └───────────────────────────────────────────────────────────────────────────────────────────┘
```

- **The train runs the whole width**, eight wagons in one row like a real train: (1760 − 7 × 40) / 8
  = 185 pt per wagon, at Apple's 40 pt gap between focusable items.
- **Focus sections:** stage buttons, shelf, controls and train are each a `focusSection()`, so
  moving down from the shelf lands on the train, not on a random card. Focus starts on the first
  shelf card.
- **Focused items lift** with the system card style (scale, shadow, parallax). That replaces the
  60 pt touch rule on the TV: every control reachable by focus, clearly lifted when focused,
  40 pt apart.

| On the remote | Studio | Dancer picker | Jetzt du! |
|---|---|---|---|
| Swipe or press an edge | Move focus | Move focus | — |
| Click a shelf card | It rides to the next free wagon (F8); a full train shakes | Choose that dancer or colour | — |
| Click a filled wagon | Take its card off | — | — |
| Click play, repeat, bin | As on the iPhone | — | Play again |
| **Play/Pause** | Play or stop, from anywhere on the screen | — | Play or stop |
| **Back** | Home Screen (system) | Close | Close |

- **Jetzt du!** reuses `NowYouView` with TV sizes: the card and the counter fill the screen.
- **Text:** move labels at 23 pt or more; still the only visible text with "Jetzt du!" and the
  splash name (iron rule 6).
- **Reduce Motion:** no flight and no shake, as on the iPhone.

## 6. Sync on a TV (the main risk)

BeatBau draws each frame at the musical position being *heard* now: the audio clock minus the
output latency tvOS reports. On a TV the picture also has a delay of its own (TV picture
processing, often tens of milliseconds, less in game mode). What that means per sound output:

| Sound from | Expected | Why |
|---|---|---|
| TV speakers over HDMI | In sync | The TV delays its own sound to match its picture (lip sync), and both come from the Apple TV together |
| Soundbar or AV receiver over HDMI (eARC) | Probably in sync | HDMI lip sync, if the TV passes it on |
| HomePods (AirPlay) | To measure | Long buffer; correct only if tvOS reports it in `outputLatency` |
| Bluetooth headphones on the Apple TV | To measure | As on the iPhone: a constant offset if the device reports latency badly |

**How to check it.** Device check step 4 on the TV: film the TV at 240 fps with the sound
audible and compare the frame where a wagon lights with the kick, once per output above. A
constant offset can be fixed with a small visual lead per route, computed from the same clock
(like M1.3 on the iPhone), never with a second clock. Drift can't happen: there is only one clock.

## 7. App Store, TestFlight and assets

- **App record:** add the tvOS platform to the existing record (R7). Same privacy label and
  privacy manifest (R1): nothing leaves the device.
- **TestFlight:** tvOS builds are supported; testers install the TestFlight app on the Apple TV.
  How a public link reaches an Apple TV (Apple describes a code you redeem there) is to be checked
  with R8.
- **Kids Category on tvOS:** not confirmed by this research. Check in App Store Connect when the
  tvOS platform is added (R2, R7).
- **Icon (R5 grows):** tvOS icons are a layered image stack of 2 to 5 layers in Xcode (Icon
  Composer doesn't make tvOS icons), laid out at 800 × 480 px, with a safe zone because the
  parallax crops the front layers. Plus a Top Shelf image, 2320 × 720 pt (4640 × 1440 px at 2×).
- **Screenshots:** tvOS screenshots for the listing, with the App Store stage.

## 8. Testing

| What | Where | Notes |
|---|---|---|
| KeyValue repositories (save, load, newer version kept aside, damaged value kept aside) | `Packages/BeatBauCore/Tests/Unit` | `swift test` on the Mac |
| Stores | unchanged | Their existing tests already cover every intent the TV uses |
| **tvOS compile check** | CI `mac` job, one more step | `xcodebuild build -destination 'generic/platform=tvOS'`: needs **no tvOS simulator**, about a minute |
| TV views | Xcode previews on an Apple TV 4K preview device | Like the avatar drawings today |
| tvOS UI smoke tests | Later, a tvOS UI-test target with `XCUIRemote` | Needs the tvOS simulator runtime on CI; not in the first cut, to spare the scarce Mac (R10) |
| Device | A new "Apple TV" section in `docs/device-check.md` | Sync per output, focus feel from the couch, readable from 2–3 m, Back and Play/Pause, screen saver mid-dance |

## 9. Work plan for F17

Small steps, each one builds and passes its tests on its own. Nothing changes for the iPhone
until step 2, and step 2 only changes build settings and file membership.

| Step | What | Size | Needs |
|---|---|---|---|
| 0 | ~~D14 and F17 into `ROADMAP.md`; §12 in `ARCHITECTURE.md`~~ Done 2026-12-10 with D14; keep this file up to date | S | — |
| 1 | **Spike:** tvOS destination on a throwaway branch, a stage-only TV screen with a play button; measure sync on your Apple TV (§6); check where saving works on a real box | S | an Apple TV 4K; the tvOS simulator runtime |
| 2 | **Two platforms:** target settings (§4.1), platform filters, `.tvOS(.v17)` in both packages, the tvOS compile step in CI | S | — |
| 3 | **Saving:** KeyValue repositories with tests; the composition root picks per platform | S | — |
| 4 | **TV studio:** `TVStudioView`, shelf, train, controls, focus sections, Play/Pause | M | — |
| 5 | **TV dancer picker and Jetzt du!** | S–M | — |
| 6 | **Icon and Top Shelf image** | S | R5, D4 (art) |
| 7 | **Docs and device check:** README, ARCHITECTURE, ROADMAP, the Apple TV device checks | S | — |
| later | tvOS UI tests; moving cards between wagons on the TV; F9 AirPlay; C (iPhone as controller) | — | decisions |

**If the pivot happens (D13 in `docs/pivot_strategy.md`):** steps 1–3 and 6 don't depend on it.
Steps 4–5 follow whatever the studio becomes.

## 10. Open questions for you

1. ~~**D14: which way to the TV?**~~ **Decided 2026-12-10:** AirPlay first (B, F9, in the alpha);
   this app (A, F17) after the alpha; C not planned.
2. ~~**When?**~~ **Decided:** after the alpha.
3. **tvOS 27 minimum?** Recommended (§2). tvOS 26 would add the Apple TV HD and the first 4K, and a
   second audio code path.
4. **Moving cards between wagons on the TV:** leave it out at first (take off and click again), or
   design a "pick up, move, put down" focus mode?
5. **Hardware:** which Apple TV do you have for the spike and the device checks?
6. **Simulator:** may I download the tvOS 27.2 simulator runtime (several GB)?

## Sources

- Apple TV 4K technical specifications: <https://www.apple.com/apple-tv-4k/specs/>
- Apple TV 4K (4th generation): <https://support.apple.com/en-us/149359>
- Siri Remote (4th generation): <https://support.apple.com/en-jo/149440>
- New Apple TV 4K vs. the previous model (9to5Mac, 2026-10-13): <https://9to5mac.com/2026/10/13/new-apple-tv-4k-vs-previous-model-heres-everything-new/>
- tvOS 27 drops two Apple TV models (MacRumors): <https://macrumors.com/2026/06/08/tvos-27-compatible-apple-tv-models>
- HIG, layout (tvOS safe area and grid): <https://developer.apple.com/design/human-interface-guidelines/layout>
- HIG, typography (tvOS sizes): <https://developer.apple.com/design/human-interface-guidelines/typography>
- HIG, focus and selection: <https://developer.apple.com/design/human-interface-guidelines/focus-and-selection>
- HIG, remotes: <https://developer.apple.com/design/human-interface-guidelines/remotes>
- HIG, app icons (tvOS layered icons): <https://developer.apple.com/design/human-interface-guidelines/app-icons>
- HIG, Top Shelf: <https://developer.apple.com/design/human-interface-guidelines/top-shelf>
- App Programming Guide for tvOS (archived; 500 KB local storage): <https://developer.apple.com/library/archive/documentation/General/Conceptual/AppleTV_PG/>
- `path_provider_tvos` (a developer's tvOS 26.5 device test of writable folders): <https://pub.dev/documentation/path_provider_tvos/0.0.3/>
- TestFlight overview: <https://developer.apple.com/help/app-store-connect/test-a-beta-version/overview-of-testflight/>
- tvOS 27.2 SDK in Xcode 27.2: `SwiftUI`, `AVFAudio`, `QuartzCore` and `XCTest` (`XCUIRemote`) interfaces
