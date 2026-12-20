# F9 — The dancer on the TV, over AirPlay

> **Status: built on `feature/f9_airplay_tv` (2026-12-10) and seen on an Apple TV; the rest of the
> evaluation is open.** The TV pictures for the studio, the dancer picker and "Jetzt du!" are built
> and showed on an Apple TV with an iPhone 17 Pro on iOS 27.2.1; a TV button shows how to start
> mirroring. The TV lead (§5) waits for the measurement, and keeping the phone awake (§9,
> question 1) for your answer. The
> steps and their status are tracked in `docs/ROADMAP.md` §3.2, and the design as built is in
> `docs/ARCHITECTURE.md` §7; this file is the record of the research and the reasons.
> D14 (decided 2026-12-10): AirPlay first, as F9 in the alpha; the native Apple TV app (F17,
> `docs/apple-tv.md`) comes after the alpha, if F9's evaluation goes well. D10 still holds:
> AirPlay only, no Chromecast.
>
> Sources: the iOS 27.2 SDK in Xcode 27.2 (SwiftUI and UIKit interfaces, read directly), Apple's
> documentation and developer forums, listed at the end.

## TL;DR

- **What the family does:** a parent turns on **Screen Mirroring** in Control Center and picks an
  Apple TV or an AirPlay 2 TV. BeatBau then shows a **stage of its own** on the TV: the dancer, big,
  and in "Jetzt du!" the card and the counter. The phone keeps the studio. The sound plays on the TV.
- **How:** iOS 27's new **scene accessory**, in plain SwiftUI:
  `.sceneAccessory { ExternalNonInteractiveAccessory { TVStageView(…) } }`. Since the iOS 27 SDK
  the system no longer hands apps a TV scene by itself; registering an accessory is now the way.
  No UIKit app delegate, no third-party code.
- **iOS 27 and later.** On iOS 17–26 the TV keeps mirroring the phone, as it does today.
- **The app can't start AirPlay for the picture.** Only Control Center's Screen Mirroring can.
  The in-app AirPlay button (`AVRoutePickerView`) only moves the *sound*, so BeatBau won't show one.
  This corrects F9's earlier text ("the child picks a TV in the AirPlay menu").
- **Sync:** the TV picture reaches the screen later than the phone's own. The TV stage gets a small
  **lead on the same clock**; how much is measured on a real TV first. No second clock.
- **The stores, models and AvatarKit barely change:** one pure "TV playhead" helper. Size **M**.

## 1. What the family sees

1. Nothing new without a TV. The studio looks as it does today.
2. A parent opens Control Center → Screen Mirroring → the Apple TV or AirPlay TV.
3. The TV shows BeatBau's own stage straight away, not a copy of the phone. The phone still shows
   the whole studio, and the music moves to the TV.
4. The child builds the dance on the phone, presses play, and dances along to the big dancer on
   the TV. "Jetzt du!" puts the big card and the counter on the TV too.
5. Mirroring off, or the TV out of reach: the music stops (as with unplugged headphones), the
   phone carries on, and the next play uses the phone's speaker.

## 2. What the TV shows

Always landscape, sized to whatever the TV reports, with a margin against TV overscan. Text rule
unchanged: only move labels and "Jetzt du!".

| Phone is on | TV shows |
|---|---|
| Studio (and while the dancer picker is open) | The dancer, as big as fits; the count-in (5-6-7-8); a strip of the eight counts along the bottom with their card pictures, the current count lit |
| "Jetzt du!" | The dancer on one side, dancing the move; on the other the current card, big, the next card small, and the counter |
| Splash | The studio's picture: the studio is already built under the splash |
| The battle (F18) | Rex and the child's dancer, big, side by side; the rounds as dots above; the count-in; the drum's sparkle on every hit. The cards and the drum stay on the phone (`TVBattleView`, registered on the battle's cover) |

```
 Studio on the phone                              "Jetzt du!" on the phone
 ┌───────────────────────────────────────┐        ┌───────────────────────────────────────┐
 │                                       │        │                   ┌─────────────────┐ │
 │                 dancer                │        │      dancer       │   current card  │ │
 │                (5 6 7 8)              │        │                   │      (big)      │ │
 │                                       │        │                   └─────────────────┘ │
 │ [1] [2] [3] [4] [5] [6] [7] [8]       │        │                    next card · 3 / 8   │
 └───────────────────────────────────────┘        └───────────────────────────────────────┘
```

## 3. How iOS puts our own picture on the TV (iOS 27)

What the SDK and Apple's documentation say:

- **The API.** UIKit: `UISceneAccessory.externalNonInteractive(sceneConfiguration:)`, registered
  on a view controller with `registerSceneAccessory(_:)`. SwiftUI (iOS 27):
  `View.sceneAccessory { ExternalNonInteractiveAccessory(isEnabled:) { content } }`, with
  `.onAvailabilityChange { isAvailable in … }`. All iOS 27.0, not on Mac Catalyst, tvOS or visionOS.
- **When it shows.** "While your app presents the view controller, the registration is enabled,
  and an external display is available, the system connects" the scene. It disconnects when that
  view controller goes away or the display does.
- **AirPlay counts.** An external display "connects … using AirPlay or a physical cable."
- **More than one registration:** the one of "the topmost, most recently presented view
  controller" wins. So the studio, the dancer picker and "Jetzt du!" can each register their own
  TV content, and the TV follows the screen the child is on.
- **Why the old way is gone.** Release note quoted on Apple's forum: in apps built with the iOS
  27.0 SDK, `windowExternalDisplayNonInteractive` scenes "are no longer offered automatically".
  We build with the iOS 27 SDK, so the older scene-delegate recipe would show only a mirror.
- **Without our content** (iOS 17–26, or before a registration connects) the TV mirrors the phone.
- **Starting it.** Apps can't start screen mirroring or pick the TV for the picture. That's
  Control Center only; the iOS 27.2 SDK has no API for it (AVKit, AVRouting, UIKit checked).
  `AVRoutePickerView` offers AirPlay for media (sound), not the screen. On 2026-12-10 the first
  try on a real TV went through the AirPlay button and only moved the sound, so the app has a TV
  button that shows the Control Center steps in pictures instead (no words: the text rule), and is
  lit while the TV shows BeatBau. It stays on the stage, not behind a parental gate (decided
  2026-12-10): it links nowhere and buys nothing, so the Kids Category asks for no gate.
- **iPad.** iPads with extended display (Stage Manager) can show interactive windows on the
  display instead; D3 still says the iPad only has to work. To check in the spike.
- **The TV content can't be touched or focused.** That's fine: all controls stay on the phone.

## 4. Architecture

Nothing about the layers changes. The TV is a second view of the same stores, in the app target.

```
 StudioStore ──► playhead ──────────────► StageView (phone)            [one clock: the audio frame]
     │
     └────────► TV playhead = playhead + TV lead ──► TVStageView ──► .sceneAccessory → the TV
                (pure, BeatBauCore/Timing)              (app, Views/TV/)
 DancerStore ──► dancer ─────────────────► both stages
```

| Piece | Where | What it does |
|---|---|---|
| `TVStageView`, `TVNowYouView` | `BeatBau/Views/TV/` (iOS app target) | The TV pictures. Dumb views: they read store state, call no intents (the TV can't be touched) |
| The accessory | On `OverworldView` (F23), `StudioView`, `DancerPickerView`, `NowYouView`, the TV guide, the maps and the battles, behind `if #available(iOS 27, *)` | Registers the TV content for that screen, and logs it (category `TVStage`). The overworld's registration, under every other screen, tells `StudioStore` when the TV comes and goes (the studio's did until F23 made the studio a cover over the overworld) |
| TV button, `TVGuideView` | `StageView`, `BeatBau/Views/TV/` | The button lights up while `StudioStore.isTVConnected`; it opens three pictures: swipe down from the top-right corner, Screen Mirroring, the TV (or stop, once on) |
| **TV lead** | `BeatBauCore/Timing`, pure | The TV's playhead: the same audio frame moved ahead by the TV's picture delay (§5). Unit-tested on the Mac. **Not built yet:** it waits for the measured delay; until then the TV shows the same beat as the phone |
| `StudioStore` | unchanged intents | **Built:** what is danced now (`litCount`, `currentCard`, `upcomingCard`, `isOnLastBeat`, `isOnBeat`) moved here from the views, in `StudioStore+NowDancing`, so the phone and the TV read the same values. Later, with the lead: the TV's cue next to `stageCue`, from the same tick |
| `BeatBauApp` | composition root | Passes the measured TV lead into `StudioStore` as a value |
| AvatarKit | unchanged | `AvatarView` draws the dancer on both screens from a `StageCue` |
| Audio | unchanged | AirPlay is a route; the transport already reads its latency and handles a lost route |

- **One clock.** The TV picture is derived from the same audio frame as the phone's. The lead is
  a constant number of frames, not a timer, so nothing can drift.
- **No new I/O type**, except possibly keeping the phone awake while the TV shows (open question 1).
- **Dependency rules (§10) unchanged.** The views use the stores and AvatarKit's public API.

## 5. Sync: the main risk

**What happens to the sound.** With mirroring on, the music normally goes to the TV over AirPlay.
iOS reports that route's delay as `outputLatency`, and the playhead already subtracts it, so the
**phone's** stage keeps showing what is heard on the TV. (F9's old note "the phone's stage may need
to follow the TV" is already what the code does, if iOS reports the delay correctly.)

**What happens to the picture.** The TV's picture is captured on the phone, encoded, sent and
decoded, so it appears some time **V** after the phone draws it. The phone draws the beat that is
heard *now*, so without a correction the TV picture is late by V.

**The fix.** The TV stage draws the beat that will be heard when its picture arrives: the playhead
moved ahead by V (`V × 44,100` frames). The routine is fixed in advance, so the clock can say
exactly where the music will be. V isn't reported by iOS, so it's measured:

| Measurement (spike, then device check) | Tells us |
|---|---|
| Log the route and `outputLatency` with mirroring on, per TV | Whether the sound's delay is known |
| Film the TV at 240 fps with the sound on; compare the lit count with the kick | V on that TV |
| The same on the phone's own screen | That the phone's stage still matches the TV's sound |

If AirPlay holds the picture back to match its sound (as it does for video), V equals the sound's
delay and the lead is simply that delay. If the results differ a lot between TVs, the lead stays
one cautious value for the alpha and per-TV tuning waits for feedback.

**A latency jump.** Turning mirroring on *during* a routine moves the sound to the TV, and the
playhead jumps back by the new delay. The lit count and the dancer jump once. The spike shows how
it looks; if it's bad, the route change to AirPlay stops playback like a lost route.

## 6. Edge cases

| Event | What happens |
|---|---|
| Mirroring turned off, or the TV out of reach, mid-routine | Output lost → playback stops (`docs/ARCHITECTURE.md` §7); the TV content goes; the phone carries on |
| Mirroring turned on mid-routine | The TV stage appears in step; the sound moves to the TV (see "a latency jump") |
| The phone locks or the app goes to the background | Playback stops, as today; the TV falls back to the system's mirror |
| The child switches dancer or colour on the phone | The TV's dancer changes at once (same store) |
| The phone rotates | The TV stays landscape |
| Reduce Motion | The TV stage follows the same rules as the phone's |
| iOS 17–26 | Plain mirroring, as today; no code runs |
| VoiceOver | Stays on the phone; the TV content is hidden from it |

## 7. Testing

| What | Where |
|---|---|
| TV lead: zero lead equals the phone's playhead; a lead that crosses into the next count; a lead past the end of the routine; no routine playing | `Packages/BeatBauCore/Tests/Unit`, `swift test` |
| `StudioStore` exposes the TV cue from the same tick | `StudioStoreTests`, with the existing doubles |
| The TV views | Rendered at 1920 × 1080, then on an Apple TV (2026-12-10). No simulator can stand in: Xcode 27 replaced the Simulator app with Device Hub, which has no external display, and `simctl io … screenConfig` alone powers a display without connecting it to iOS. On a device, `xcrun devicectl device process launch --console` with `OS_ACTIVITY_DT_MODE` shows the `TVStage` log |
| The TV button | `StudioStoreTVTests` (on, off, the latest report wins, playback untouched); device check 29 |
| Real TVs | A new "TV over AirPlay" section in `docs/device-check.md`: an Apple TV and an AirPlay 2 TV; sync filmed at 240 fps; turning mirroring off and on mid-routine; locking; dancer switch while on TV; "Jetzt du!" readable from 2–3 m |
| CI | No new step: the iOS build already compiles the iOS 27 code behind `#available` |

UI tests can't attach an external display, so the TV views have no UI test.

## 8. Work plan

**Tracked in `docs/ROADMAP.md` §3.2**, with each step's size and status, so it lives in one place.
In short: 1 a throwaway spike on a real TV (does our own stage show over AirPlay, does it stay
through the picker and "Jetzt du!", the latency jump, the TV picture's delay V filmed at 240 fps);
2 the TV stage views; 3 the TV lead; 4 keeping the phone awake while on TV; 5 the docs.

## 9. Open questions

1. **Keep the phone awake while a TV shows BeatBau?** Recommended: yes. Otherwise the phone locks
   between dances and the TV drops back to the lock screen. Costs battery; only while on TV.
   **D19 (2026-12-20):** step 4 comes before the public TestFlight (R8), so families on a TV
   aren't dropped to the lock screen.
2. **The studio on the TV:** the dancer with the strip of eight counts (recommended), or the dancer
   alone?
3. **The phone while on TV:** unchanged for the alpha (recommended); a bigger train and shelf,
   since the TV shows the dancer, could come later.
4. **iOS 27 and later only?** Recommended: one code path, and testers update. Older iOS keeps
   plain mirroring.
5. **Hardware for the spike:** which Apple TV, and is there an AirPlay 2 TV (Samsung, LG, …) to try?

## Sources

- iOS 27.2 SDK (Xcode 27.2): SwiftUI `sceneAccessory(content:)`, `ExternalNonInteractiveAccessory`,
  `onAvailabilityChange`; UIKit `UISceneAccessory.h`, `UISceneAccessoryRegistration.h`,
  `UIViewController.registerSceneAccessory(_:)`, `UIWindowScene.h` (the external display role)
- Presenting content on a connected display (Apple): <https://developer.apple.com/documentation/uikit/presenting-content-on-a-connected-display>
- `UISceneAccessory.externalNonInteractive(sceneConfiguration:userInfo:)` (Apple): <https://developer.apple.com/documentation/uikit/uisceneaccessory/externalnoninteractive(sceneconfiguration:userinfo:)>
- "Presenting content on Connected Display not working on iOS 27" (Apple Developer Forums, with the release note): <https://developer.apple.com/forums/thread/836437>
- iPadOS extended display architecture (Apple Developer Forums, DTS on the SwiftUI API): <https://developer.apple.com/forums/thread/837091>
- AirPlay as a second screen needs Control Center's Screen Mirroring (Apple Developer Forums): <https://developer.apple.com/forums/thread/108068>
- iOS mirroring and programmatic AirPlay selection (Atomic Object): <https://spin.atomicobject.com/ios-mirroring-and-programmatic-airplay-selection/>
