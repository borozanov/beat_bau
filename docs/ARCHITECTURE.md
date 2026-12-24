# BeatBau — Architecture

> **This document is kept up to date.** Every change to module boundaries, dependency rules,
> persisted formats or timing must update it in the same change. Sections marked
> **🟡 Proposed** are designed and approved but not built yet. Sections marked **⚪ Later** are
> designed only far enough that today's code doesn't block them. Sections marked
> **🟢 Current** describe the code as it is.
>
> Last updated: 2026-12-24 (F16: Clouds, the fourth world: `WorldID.clouds` with its backdrop and
> sound in WorldKit (`CloudsScene`, `CloudsBackdrop`, `CloudsSound`, a harp and a swish voice); the
> unicorn, a tenth dancer, locked as Clouds' champion (`RivalScript.unicorn`, `WorldScript.clouds`),
> and its Gallop, the fifth special move; a dancer's canvas reaches past its space, so nothing is cut
> off (I-043): §3.1, §4.3, §4.7, §4.8, §5, §9, §11, §12). Before that, the same day (F25: Candy, the third world: `WorldID.candy` with its backdrop and
> sound in WorldKit (`CandyScene`, `CandyBackdrop`, `CandySound`, a pop and a crunch voice; the note
> patterns of all three worlds share one helper, `Pattern`); the gingerbread man, a ninth dancer,
> locked as Candy's champion (`RivalScript.gingerbread`, `WorldScript.candy`), and his Cookie Hop,
> the fourth special move and the first with a second count of its own; a test's `-questSeed` counts
> every champion before the named one as beaten; with Reduce Motion a backdrop stands still
> (I-042): §3.1, §4.7, §4.8, §5, §7, §8, §9, §11, §12). Before that, 2026-12-20 (F24: the Show, a world's practice field beside its path: `WorldShow`,
> `ShowVisit`, `StopID.show`, `ShowStore`, `ShowView`, `TVShowView`; the studio's train, tray,
> card drag and TV strip work over any `TrainBoard`: §3.1, §8, §9, §10, §11, §12). Before that, the
> same day (D20: a world is whole from the start: an open world plays its whole
> band and shows its whole backdrop at every stop, nothing wakes; `WorldStop`, `BattleGoal`,
> `WorldBattle` and `BattleStore` lose their layers, and `WorldPath.layers` only says how a world
> looks on the maps: §3.1, §3.3, §8, §12). Before that, the same day (F23: the overworld, the app's first screen: `Overworld`,
> `OverworldStore`, `OverworldView`, `TVOverworldView`; the stage's home button; the audio warm-up
> and the TV's comings and goings on the overworld: §3.1, §7, §8, §10, §11, §12). Before that,
> 2026-12-19 (D18: purchasing no longer waits for Gate B, §5). Before that, the same
> day (D17: the overworld, proposed in §12). Before that, the same day (I-039: the penguin's flippers lean on the upper arm, so they turn
> smoothly instead of flipping round when the hand passes the shoulder; the waddle flicks a flipper
> out on every step: §4.7, §4.8, §11, §12). Before that, the same day (I-038: the penguin reshaped so it no longer looks like a person in a
> costume: one bowling-pin body with no shoulders, short orange legs with no knee, stiff flippers
> with no elbow: §4.5, §4.8, §11, §12). Before that, the same day (I-037: a stop's win plays the woken world at once, with no count-in,
> while the champion stands by; only the finale counts in to the champion's dance: §3.3, §11, §12).
> Before that, the same day (F21: Ice as world 2: `WorldID.ice` with its backdrop and sound in
> WorldKit (`IceScene`, `IceBackdrop`, `IceSound`, a bell voice); the penguin locked as Ice's
> champion (`RivalScript.penguin`, `WorldScript.ice`), so the starters are six again; the path knows
> the world a child is in and its neighbours; the map walks on to the next world and back; places
> open with their world (`PlaceAccess`, `OpenPlaces`); VoiceOver words per champion
> (`ChampionLabels`): §3.1, §3.3, §5, §8, §9, §11, §12). Before that, 2026-12-18 (F21, in progress: the jungle as the first world: `WorldScript`,
> `WorldPath`, `StopID`, `BattleGoal`, stops saved in `quest.json`, `WorldMapStore` and the map
> screen, battles that wake their world: §3.3, §5, §8, §9, §10, §11, §12). Before that, 2026-12-18 (F15: the penguin, an eighth dancer in a knitted hat and scarf in the
> chosen colours, and its waddle, the third special move, seen from the front and falling back to
> sway; a starter until F21 makes it Ice's champion: §3.1, §4.2, §4.3, §4.5, §4.7, §4.8, §5, §9, §11, §12).
> Before that, 2026-12-16 (I-036, from the owner's play-test: after the win one ✓ finishes the
> battle, the unlocked dance shows (`unlockedMove`), the child's dancer steps off and the rival
> dances alone; `BattleStore.rematch()` removed: §8, §11, §12). Before that, the same day (F22, step 7, from the owner's play-test: Rex battles in the jungle,
> `RivalScript.world`, its backdrop and its music fully awake: §3.1, §7). Before that, the same day
> (F22, step 5: the studio's place, chosen in the dancer picker, saved in
> `dancer.json` as an optional `place`, and played by `StudioStore.play(in:)`: §3.1, §5, §9, §11).
> Before that, the same day (F22, step 4: the jungle, its sound in layers and its backdrop; the
> synth's building blocks (`Voices`, `Mix`) shared by the studio's and the jungle's sound: §3.1, §11).
> Before that, the same day (F22, step 3: `BackdropView` draws the stage in the studio, in battles and
> on the TV, the studio's gradient moved from the app's `Theme` into WorldKit: §3.1). Before that,
> the same day (F22, step 2: `WorldCatalog` with VoiceOver labels from WorldKit's own
> string catalog, `SceneCue` from the playhead for the studio and battles: §3.1, §7, §11). Before
> that, the same day (F22, step 1: WorldKit, the third package, with the world vocabulary and
> the world sounds; `SoundSynth` moved in, `Transport.start` takes a `WorldMusic`: §3.1, §3.3,
> §7, §10, §11). Before that, the same day (D16: worlds planned, a third package WorldKit for how a world looks
> and sounds: §3.3, §9, §10, §12; the plan is `docs/worlds_plan.md`). Before that, 2026-12-15 (I-035: the spin's quarter turns in §4.4's "Turning" and the timing
> diagram, after a docs check). Before that, the same day (F20: spin and jump long, a long move's second count of its own
> (`MotionSet.secondCounts`), battles with long cards (`PhraseLayout`): §4.4, §8, §11, §12). Before
> that, 2026-12-14 (I-034: a thin darker edge round the clothes of the cat, the dog, the boy and the
> girl, in `Skin.shade`: §4.8, §11, §12).
> Before that, the same day (F20: the shake is long too, and the robot dance with it, as its fallback:
> §4.4, §12. Before that, the same day, F20: long waves in a row swap hands again, a long move switching sides
> once per move (`DanceBeat.moveLength`, `moveNumber`): §4.2, §4.4, §12. Before that, the same day,
> F20, wave first: a long card over a pair of counts, built. `MoveLength`,
> `MoveInfo.length` and `DanceBeat.countInMove` in §4.2, a long move's side in §4.4, tap, drop and
> swap in §8, `placements` in `routine.json` v2 (an optional field, no new version) in §9, the tests
> in §11, the decision built in §12. Before that, the same day, R10: one simulator for the
> integration and UI tests, booted once before them: §11, §12. Before that, the same day, D15:
> F20's two-beat moves planned: §12.
> Before that, 2026-12-11, I-029: the dino's body and legs get the thin darker edge too: §4.8, §11, §12.
> Before that, the same day, F18, step 7: the last docs for the slice's pull request: Quest built in §1
> and §5, `QuestSession` in §10, §11 brought up to date. Before that, the same day, I-028: the battle's
> X rests while "Jetzt du!" shows, with a UI test: §8, §11, §12. Before
> that, the same day, F18: the how-to-play intro once per app launch, `QuestSession`: §3.1, §8,
> §11, §12. Before that, the same day, F18: a shorter phrase shows itself, the lost cards puffing away and a wand
> over the rival: §8, §11, §12. Before that, the same day, "Jetzt du!" after the tutorial and at a rematch's start; no count-in
> after it or for a Copy answer, the drum keeps it: §8, §11, §12. Before that, the same day, I-027: the stomp and the roar are stamps that finish in their own count: §4.4,
> §4.7, §4.8, §11, §12. Before that, the same day, F18 after the owner's first play-test: guided battles with the
> how-to-play intro, the rival's cards in view, a replay after a miss, the rival's move as the prize,
> the locked avatar greyscale: §5, §8, §11, §12.
> Before that, 2026-12-10 (F18, the Quest slice, steps 1–6 on `feature/f18_quest_vertical_slice`:
> `PerformancePlayer` out of `StudioStore`; the battle's pure rules (`Quest/`); progress in
> `quest.json` and avatar ownership, the dino locked until Rex is beaten; `BattleStore`; the battle's
> screens and its TV picture; UI tests for the battle: §3.1, §5, §7, §8, §9, §10, §11, §12.
> Before that, the same day, F14: the dino, a seventh dancer, and its roar, the second special move,
> seen from the side with a stomping stride; legs drawn without the turn's squash; a leg swung
> forward keeps its depth (I-025): §3.1, §4.2, §4.3, §4.4, §4.5, §4.7, §4.8, §5, §9, §11, §12.
> Before that, the same day, F9: the TV over AirPlay, built: its own stage on a mirrored TV through iOS
> 27's scene accessory; what is danced now moved into the store: §3.1, §7, §8, §11, §12. Before that,
> the same day, D14).
> Before that, 2026-12-09 (I-023: UI smoke tests wait until the splash is gone and check that playback
> runs the whole routine: §11. Before that, F13: the robot dances turned to the side; arms can reach forward;
> turns take the short way: §4.3, §4.4, §4.7, §11, §12. Before that, F13: the robot dance, the first special
> move; the owner's badge; mechanical moves; the tray's fifth column: §3.1, §4.2, §4.3, §4.4, §4.7, §4.8, §8, §9, §12.
> F12: the robot, a sixth dancer: §3.1, §4.2, §4.3, §4.5, §4.8, §5, §9, §12.
> R10: docs-only pull requests skip the Mac stages, the "CI passed" check; a started run on
> `main` always finishes, only the newest waiting merge runs next; one Mac per run, and a retry
> when GitHub finds no Mac: §11, §12.
> Before that, 2026-12-08: I-015 train and shelf look: §12; F8 tap to fill: §5, §8, §11, §12; the plan is now `docs/ROADMAP.md`; F6: the cat, six shared colours, a scrolling dancer picker: §3.1,
> §4.2, §4.3, §4.5, §4.8, §5, §9, §12; before that the boy, the girl and the dog, figures, the
> picker, and the UI smoke tests)

---

## 1. What the app is

BeatBau is a kids' dance studio where the child is the choreographer. The child puts move
cards on an 8-count "beat train" and an avatar dances them to music. Then, in "Jetzt du!"
mode, the child dances along. The studio has no scores, no levels and no failure state.
Everything runs on the device: no network, accounts, analytics or third-party code.

🟢 **Dance-Off Quest (D13, 2026-12-10; its first slice, F18, built).** A child battles rivals in
short call-and-response rounds and wins their dancers and moves; the studio stays as the place to
use them. Goals and progress replace "no scores, no levels, no failure", but there is never a
failure screen, and BeatBau judges memory and keeping the beat, never the child's body or taste.
The slice has one rival, Rex the dino (`docs/quest_plan.md` §3): the battle's data flow is in §8,
earned ownership in §5, `quest.json` in §9.

## 2. Architectural principles

| Principle | What it means here |
|---|---|
| **One clock** | The audio sample clock is the only source of musical time. Every visual is derived from it. No `Timer`s, no second clock. |
| **Pure core, thin I/O edges** | Models, timing math, synthesis and choreography are pure value types. Audio, disk and display-link live behind protocols at the edge. |
| **Composition root** | `BeatBauApp` is the only place concrete I/O types are created. Everything else receives them as protocols. |
| **The app speaks music; the avatar speaks motion** | The app says *what* is happening musically ("move X on beat 3, off-beat"). The avatar module decides *how* it looks. 🟢 |
| **Never lose a child's work** | Autosave every edit. Persisted formats are versioned and migrated, and an unreadable file is kept, not overwritten. "Clear all" can be undone until the next change. Within a session; every launch starts with an empty train (F11), until the routine gallery (F4) keeps dances. 🟢 |
| **Unidirectional flow** | Views send intents to a store. The store changes value-type state. Views re-render from that state. |

## 3. Module map

### 3.1 🟢 Current

```
┌─ BeatBau app target (iOS only) ─────────────────────────────────────────────────┐
│ BeatBauApp   composition root: creates AudioTransport, JSON repositories,       │
│              DisplayLinkTicker, StorageBootstrap; hands them to the stores      │
│              (one AudioTransport for the studio and every battle), the          │
│              QuestBook and a factory for fresh BattleStores (F18)               │
│              and the OverworldStore of the first screen (F23)                   │
│              and a factory for fresh ShowStores (F24)                           │
│ Views/       StudioView, StageView → AvatarView, DancerPickerView,              │
│              BeatTrainView, WagonSlot, MoveTrayView, MoveCardView,              │
│              ControlsBar, NowYouView, CardDrag (gesture), Theme                 │
│ Views/World/ OverworldView, the first screen (F23); WorldMapView (F21);         │
│              ShowView, a world's practice field (F24)                           │
│ Views/Battle/ BattleView, BattleStageView, AnswerTrainView,                     │
│              BattleTrayView, DrumPadView, VictoryPanel                          │
│              (F18)                                                              │
│ Views/TV/    TVStageView, TVNowYouView: what a TV connected by AirPlay shows    │
│              (F9); `.tvStage` registers them, iOS 27 and later (§7);            │
│              TVGuideView: how to start mirroring, in pictures                   │
│              TVBattleView: the battle on the TV (F18)                           │
│              TVWorldMapView, TVOverworldView: the maps on the TV (F21, F23)     │
│              TVShowView: the Show on the TV (F24)                               │
│ Audio/       AudioTransport (AVAudioEngine), DisplayLinkTicker (CADisplayLink), │
│              AudioSessionEvent+Notification (reads iOS audio notifications)     │
└───────────────┬────────────────────────────────────────────┬────────────────────┘
                │ import                                      │ import
┌───────────────▼──────────────────────────────┐   ┌─────────▼────────────────────────┐
│ BeatBauCore (local Swift package, iOS+macOS) │──►│ AvatarKit (local Swift package)  │
│  Store/      StudioStore, DancerStore,       │   │  Vocabulary: MoveID,             │
│              SplashStore, BattleStore (both  │   │   MoveCatalog, StageCue          │
│              + what is danced now),          │   │  Rig, Motion, Performer          │
│              WorldMapStore, OverworldStore,  │   │  Appearance: skins, figures      │
│              ShowStore (F24)                 │   │                                  │
│  Models/     Routine, Placement (F20),       │   │  Avatars: Bau, boy, girl, dog,   │
│              Choreography (playhead → cue)   │   │   cat, robot, dino, penguin,     │
│              DancerSelection, QuestProgress  │   │   gingerbread man, unicorn,      │
│  Timing/     BeatClock, PerformancePlayer,   │   │   AvatarCatalog                  │
│              Transport ◇, FrameTicker ◇      │   │  Rendering: AvatarView, Portrait │
│                                              │   └──────────────────────────────────┘
│  Audio/      AudioSessionEvent               │
│              (+ response rules), AudioWarmUp │
│                                              │
│  Persistence/ codecs, repositories ◇,        │
│              StorageBootstrap                │
│  Studio/     CardDragState, TrayLayout,      │
│              TrainLayout, TrainBoard (F24)   │
│  Quest/      Battle, RivalScript,            │
│              PhraseLayout, AnswerTrain,      │
│              CopyCheck,                      │
│              GrooveJudge, Stars, BattleTray  │
│              WorldScript, WorldPath (F21),   │
│              Overworld (F23), WorldShow (F24)│
│  Ownership/  QuestBook, AvatarOwnership,     │
│              OwnedAvatars, QuestSession      │
└──────────────────────────────────────────────┘
◇ protocol (implemented in the app target)
```

🟢 **WorldKit** (F22, D16), the third local package, sits beside AvatarKit: BeatBauCore and the
app import it, and it imports nothing of the project. Built so far (steps 1–7): `WorldID` (`"studio"`, `"jungle"`),
`WorldLayers`, `WorldMusic` and `WorldSound`, which renders a world's bar and the count-in
(`SoundSynth`, the studio's sound, moved in from BeatBauCore unchanged); `WorldCatalog` and
`WorldInfo`, with VoiceOver names from the package's own string catalog (de, en); `SceneCue`, what a
backdrop needs to follow the music; `BackdropView`, which every stage draws behind the dancers
(the studio, the battle, the TV), so far always the studio's sky-blue-to-lilac gradient, moved in
from the app's `Theme`. **The jungle** (step 4), the first world: its sound (`JungleSound`) is a
log-drum pulse on every count that never sleeps, so the beat can always be found, and four layers
over it: a marimba bass, hand drums with a shaker, a marimba tune and birds, in C major pentatonic.
Its backdrop (`JungleBackdrop`) is a sky over hills, a volcano, big leaves, flowers and fireflies;
asleep it is grey and still, each layer brings back one part (`JungleScene`: the leaves with the
bass, the volcano with the drums, the flowers with the tune, the fireflies with the birds), and on
the beat the leaves sway, the volcano puffs, the flowers bob and the fireflies take turns. Both
sounds are built from shared voices (`Voices`, `Mix`). The studio ignores layers: it is always
awake. **Ice** (F21), the second world: its sound (`IceSound`) is a soft kick on every count that
never sleeps and four layers over it: a round bass, crisp hi-hats with a brush, a glockenspiel tune
(a bell voice, `Voices.bell`) and high chimes, in D major pentatonic. Its backdrop (`IceBackdrop`)
is a polar evening over icy mountains and a sea with two icebergs, the northern lights, stars and
snow; asleep it is grey and the northern lights are dark, and each layer brings back one part
(`IceScene`: the ice with the bass, the northern lights with the drums, the stars with the tune,
the snow with the chimes); on the beat the northern lights flare, the icebergs rise on the
off-beat, the stars twinkle in turn and the snow drifts side to side. The sky stays light near the
ice, so the dancers stand out. **Candy** (F25), the third world: its sound (`CandySound`) is a kick
on every count that never sleeps and four layers over it: a bouncy bass that hops up an octave
where the tune rests, the crunch of a biscuit (`Voices.crunch`) on every second count with a light
hi-hat between, a skipping tune of bubbly pops (`Voices.pop`) and a fizz of tiny bubbles, in G major
pentatonic; pops, not struck bars, so it sounds like neither the jungle's marimba nor Ice's
glockenspiel. Its backdrop (`CandyBackdrop`) is a mint sky with clouds of candy floss over striped
candy hills, lollipops at the sides, gumdrops on the icing and sprinkles in the air; asleep it is
grey and still, and each part has one layer (`CandyScene`: the hills with the bass, the lollipops
with the drums, the gumdrops with the tune, the sprinkles with the fizz); on the beat the lollipops
dip and lean from side to side, the gumdrops hop and the sprinkles pop in turn. Its parts are
measured by the shorter side, so a lollipop keeps its shape on a tall map, a wide stage and a TV.
**Clouds** (F16), the fourth world: its sound (`CloudsSound`) is a soft kick on every count that
never sleeps and four layers over it: a round bass with an airy pad that changes harmony every two
counts, a swish of air (`Voices.swish`) on every second count with a light shaker between, a harp
(`Voices.harp`) that runs up and floats down again, and bells falling where the harp rests, in F
major pentatonic. The harp's voice is the costliest to work out (a bar takes about twice as long as
the slowest world before it), which is why its notes are short and its overtones few. Its backdrop
(`CloudsBackdrop`) is a strong blue sky with a rainbow over soft clouds, a sun and raindrops; asleep
it is grey and still, and each part has one layer (`CloudsScene`: the clouds with the bass, the
rainbow with the drums, the sun with the tune, the raindrops with the bells); on the beat one colour
of the rainbow lights up, from the outside in, the sun turns a step, a third of the raindrops glint
in turn and the clouds sink a little. The sky is a stronger blue than the unicorn's white coat needs
to stand out.
With Reduce Motion every world stands still: `BackdropView` hands it a still cue
(`SceneCue.calmed(byReduceMotion:)`, I-042). The worlds play their tunes through one helper
(`Pattern`: notes on counts and off-beats, once per bar). **The place** (step 5): `DancerSelection.place` is where the studio dances, the studio or a
world's place, chosen in the dancer picker's third row (`DancerStore.places`, `setPlace`) and
saved with the dancer. The views hand it to `StudioStore.play(in:)` and `togglePlayback(in:)`, as
the tray hands over the dancer, and the studio, "Jetzt du!" and the TV draw its backdrop; a new
place while a routine plays starts it again in the new music (`changePlace(to:)`). Since F21 a
world's place opens with its world (`PlaceAccess`, below). **A battle's world** (step 7, after the owner's
play-test): `RivalScript.world` is where a rival battles, Rex in the jungle; `BattleStore.world`
draws its backdrop behind both dancers (also on the TV) and every performance in the battle plays
its music, fully awake. §3.3 has the rest.

🟢 **The worlds' rules (F21; the jungle, Ice and Candy built).** In BeatBauCore: a world as data
(`WorldScript`: its champion's `RivalScript` and its stops, each a `WorldStop` with one round,
named by a `StopID`), the walk through the worlds (`WorldPath`, pure, read from
`QuestProgress`: the first world always open, the next when the previous champion is beaten; in a
world the stops open in order and the finale after the last; every step stays open once the
champion is beaten), and what a battle is for (`BattleGoal`: a stop, or the finale against the
champion; `WorldBattle` carries the script and the goal). **A world is whole from the start
(D20, 2026-12-20):** an open world plays its whole band and shows its whole backdrop at every stop,
in its Show and in the finale; nothing wakes. (F21 had a world start asleep, grey with only its
kick drum, and each stop wake a layer; the owner found it empty.) `WorldPath.layers(of:progress:)`
now only says how a world looks on the maps: whole once open, asleep (grey and still) before, its
calm lock (D16). `BattleStore+World` plays a battle to its world's whole band and records the stop
or the champion in the `QuestBook`; only the finale gives a dancer (`wonDancer`) and unlocks a
move. `WorldMapStore` shows one world's path (each step's kind, state and whether it is next) and
gives the battle for an open step. **The path is a plain 1-2-3 (I-045):** every step is one round,
saved the moment it is passed, and the finale's is one no stop had (`WorldScript.validate` refuses a
repeated phrase, `finaleRepeatsStop`); until then the finale replayed both stops first, and the
quest looked reset. The jungle (`WorldScript.jungle`): a Copy stop (4 counts shown twice) and a
Groove stop (8 counts), then Rex's own battle, a 6-count Copy. A stop's win is never the
champion joining (I-037): the world plays one bar at once, with no count-in, while the champion
stands by as the host (`playVictory`, `rivalCue`); only the finale counts in to the champion's own
dance, its prize.
Ice (`WorldScript.ice`): the penguin's (`RivalScript.penguin`, in berry) Copy stop (4 counts shown
twice, ending in a long wave) and Groove stop (8 counts), then
its own battle, a 6-count Copy with a long shake and spin.
Candy (`WorldScript.candy`, F25): the gingerbread man's (`RivalScript.gingerbread`, in blue) Copy
stop (4 counts shown twice, ending in a long jump) and Groove stop (8 counts; 6 beats pass it, one
more than before), then his own battle, a 6-count Copy with a long jump and shake.
He is the one who hops, so each of his rounds has a jump.
Clouds (`WorldScript.clouds`, F16): the unicorn's (`RivalScript.unicorn`, in berry) Copy stop (6
counts) and Groove stop (8 counts; 5 beats pass it), then its own battle, an 8-count
Copy. Its phrases are the longest, so each comes back to its first two moves, like a refrain. Its row of
cards sets a phrase over 6 counts closer together, so every picture still fits (`RivalCardsView`).
`WorldPath.alpha` walks the jungle, Ice, Candy, then Clouds. The path also says which world the child is in now (`currentWorld`: the first
whose champion isn't beaten, or the last), the worlds before and after one, and which world a
locked dancer opens (`world(toWin:in:)`: its champion's once open, the world on the way before).
`WorldMapStore` can walk to the next world once its champion is beaten, and back
(`goToNextWorld`, `goToPreviousWorld`). `OwnedAvatars.rivals` are the worlds' champions
(`WorldPath.alpha.champions`).

🟢 **The overworld (F23, D17).** `Overworld` (Quest/, pure, over a `WorldPath`) lays out the
islands in path order (`Island`, named by an `IslandID`): the studio first and always open, each
world open, beaten (with its dance-off's stars) or closed by the path's rules, whole once open and
grey before (D20), then the fog, which never opens; the world the child is in now (`currentWorld`) carries the
dancer. It says what a tap opens (`IslandDestination`: the studio, or an open world's map; nothing
for a closed island or the fog) and which world a new champion's win opened (`arrival`, the world
after the furthest champion beaten since a given set; none at launch, after a rematch or after the
last champion). `OverworldStore` reads the shared `QuestBook` and remembers, for one launch only,
the champions beaten when the overworld last showed (`show()`); until then the arrival is held back
as it was (closed, the dancer on the world before, nothing to tap), so the path grows to it once,
when the overworld shows again. Nothing new is saved.

🟢 **The Show (F24, D17, D19).** Every world has a Show: its practice field, beside its path, not a
step on it (the owner, 2026-12-20). `WorldShow` (Quest/) is a world's Show as data, the world's
cards (core moves only, so every dancer dances them and the champion's own move stays the
finale's prize; `WorldScript.validate` checks it), in `WorldScript.show`: the jungle's stomp,
clap, jump and spin, Ice's sway, clap, wave, shake and spin, Candy's jump, clap, stomp, spin and
shake. `WorldPath.showState` says where it
stands (open from the start in an open world, passed once danced, closed in a closed world) and
`showVisit` gives the `ShowVisit` to open; nothing on the path waits for it, so the finale opens
after the stops alone. `ShowStore` (Store/, `@MainActor @Observable`) holds the Show's train, a
`Routine` edited by the studio's rules but not saved (like a battle's answer), and plays it once
after the count-in through its own `PerformancePlayer` on the one audio engine, to the world's
whole band (D20). The child's own dancer dances it (the view hands over `DancerStore.dancer`; a
dancer still to be won stays locked). Nothing is judged: ▶ shows from the first card, and the
first dance played to its end records the stop `StopID.show` with the most stars in the
`QuestBook` (`isDanced`, the stone's tick); an interruption or the X records nothing. Rejected:
the Show as a third battle round (none of the battle's demo, guidance, hints, shorter phrase or
wobble applies, and `BattleStore` would pass its size). **`TrainBoard`** (Studio/) is what the
train, the tray, their drag and the TV's count strip need from a store (the routine, the playhead,
the full-train taps, the card intents); `StudioStore` and `ShowStore` conform, and the lit counts
and drop targets moved from the studio into its extension, so both screens light and drop alike.

**Why the split (2026-12-07):** everything in BeatBauCore, AvatarKit and WorldKit builds and tests on a
plain Mac with `swift test`, in about a second, with no iPhone simulator. Only code that needs
iOS (the audio engine, the display link, reading AVAudioSession notifications, the views)
stays in the app target.

🟢 **BrandKit, a Mac tool beside the app (R5, 2026-12-24).** `Tools/BrandKit` is a Swift package with
a command, `brandkit`, that draws the app icon and the store and Facebook graphics. The app never
links it. It shows dancers through AvatarKit's public `AvatarView` and compiles the app's own
`Theme.swift` through a symbolic link, so a changed dancer or colour is in the pictures after one
run; `Theme.swift` may therefore import only SwiftUI. `BrandAsset` lists every picture with its
exact size and the store's safe area, `BannerLayout` (pure) keeps the name and the middle wagon's
faces inside it, `AssetRenderer` draws straight into a bitmap of its own (`ImageRenderer.cgImage`
came out one colour step apart from run to run) and `AssetFolder` saves. The icon goes into
`AppIcon.appiconset`, which git keeps; everything else goes into `build/brand`, which git ignores.
The launch screen is the colour `LaunchBackground` in the asset catalog, named in
`BeatBau-Info.plist` (Xcode adds the generated keys to that file); a test keeps it equal to
`Theme.background`.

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

### 3.3 🟡 Proposed: WorldKit, a package for the worlds (F22, D16, 2026-12-16)

Designed and decided. F22 is built (§3.1: the package, the studio's and the jungle's sound and backdrop, the place); F21, the worlds and their rules, is next. The plan, the contract sketch, the steps and the tests are in
`docs/worlds_plan.md` §6–§7.

```
App target ──► BeatBauCore ──┬──► AvatarKit   how a dancer looks and moves   (unchanged)
   │                         └──► WorldKit    how a world looks and sounds   (new)
   └──► AvatarKit, WorldKit   (views only: AvatarView, BackdropView)
```

- **WorldKit** owns how a world looks and sounds: the world vocabulary (`WorldID`, a string
  struct like `AvatarID`; `WorldCatalog`; `WorldLayers`, the parts of a world's band and picture;
  since D20 the quest plays them all, and only a world not open yet shows asleep), the
  backdrops (`BackdropView`, drawn in code like the dancers) and the world sounds (`WorldSound`,
  synthesized; `SoundSynth` moves in as the studio's sound). The app tells a backdrop what happens
  musically with a `SceneCue`, derived from the same playhead as `StageCue`: one clock. It knows
  nothing of AvatarKit, routines, stops, progress or ownership, and it builds and tests on the Mac.
- **The rules stay in BeatBauCore:** `WorldScript` (a world, its stops and its champion's
  `RivalScript`), `WorldPath` (worlds open in order), `WorldMapStore`. `OwnedAvatars.rivals` comes
  from the worlds' champions.
- `"studio"` is today's stage and beat, so nothing changes until a child picks another place.
- `Transport.start` learns the world and its layers; `AudioTransport` renders `WorldSound`.

## 4. 🟢 AvatarKit — the avatar module

### 4.1 Responsibility

AvatarKit owns **everything about how the dancer looks and moves**:

- **Move vocabulary:** which moves exist, plus the card metadata the app shows (emoji, label, tint).
  Moves are either **core** (every avatar dances them) or **special** (owned by one avatar,
  each with a core **fallback**). See §4.7.
- **Rigs:** the body's joint model (`Pose`, `Limb`) and its geometry (skeleton proportions). Mirroring is a rig operation (`Pose.mirrored()`, built and tested). 🟢 F1: one-sided moves switch sides every count with it (§4.4); a move is defined once, on one side.
- **Motion:** how each avatar performs each move (two keyframes today; longer keyframe
  tracks 🟡 Phase 2), and behaviors outside the dance 🟡 Phase 2: idle, count-in anticipation,
  finished/celebrate.
- **Appearance:** figures and skins. A **figure** is what an avatar looks like on the shared
  humanoid skeleton (Bau's round body; a child's hair and clothes). A **skin** is the colours a
  picker changes (a main and a second colour), and the figure decides where they go (§4.8).
  Part artwork and accessories later.
- **Avatars:** the catalog of available avatars, each one a figure, a motion set and its skins
  (one humanoid skeleton and one set of moves shared by all for now).
- **Rendering:** two public SwiftUI views: `AvatarView` (the dancer) and `AvatarPortrait` (head
  and shoulders, for a button).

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
    fallback: MoveID?                // special moves only; always a core move, as long as the move
    length: MoveLength               // .one or .two counts (F20); the wave is .two
    isCore: Bool                     // owner == nil
    func badge(for dancer: AvatarID) -> AvatarID?   // the owner, when another avatar dances it (§4.7)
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
    case dance(DanceBeat)   // move: MoveID?, beat, isOffBeat, beatDuration,
                            // countInMove (0, or 1 on a long move's second count, F20),
                            // moveLength (the card's .one or .two); moveNumber picks the side
    // `.finished` (celebrate) is added with the Phase 2 behaviors.
}

// Choosing an avatar and a skin
public struct AvatarID: Hashable, Codable, Sendable
public struct SkinID:   Hashable, Codable, Sendable
public struct AvatarInfo: Identifiable {
    id: AvatarID
    label: LocalizedStringResource    // the avatar's name, for VoiceOver only
    skins: [SkinInfo]                 // picker order
    defaultSkin: SkinID
}
public struct SkinInfo: Identifiable { id: SkinID, label: LocalizedStringResource, swatch: Color }
public enum AvatarCatalog {
    static var all: [AvatarInfo]                       // picker order, the starter first
    static func info(for: AvatarID) -> AvatarInfo?     // nil = unknown avatar
}
// AvatarID.bau (the starter avatar), .boy, .girl, .dog, .cat, .robot, .dino, .penguin,
// .gingerbread, .unicorn
// SkinID.sunny / .berry / .ocean / .leaf / .grape / .pebble: yellow, pink, blue, green, purple,
// grey; every avatar offers all six, in that order

// Rendering
public struct AvatarView: View { init(avatar: AvatarID, skin: SkinID, cue: StageCue) }
public struct AvatarPortrait: View { init(avatar: AvatarID, skin: SkinID) }   // head and shoulders, still
// An unknown avatar shows as Bau; an unknown skin shows the avatar's default skin.
```

Everything else (`Pose`, `Limb`, skeletons, keyframes, `Performer`, figures, renderers) is `internal`.
The app cannot reach a joint angle, and that is the point. The compiler enforces it.

### 4.3 Internal structure

```
Packages/AvatarKit/
  Package.swift   iOS 17 (+ macOS 14 so `swift test` runs fast on the Mac), no dependencies
  Sources/AvatarKit/
    Vocabulary/   MoveID, MoveCatalog + MoveInfo, StageCue + DanceBeat          pure
    Rig/          Limb, Pose (+ VectorArithmetic), HumanoidSkeleton, Turn        pure
                  (how a spin looks: body keeps depth, limbs close in, far arm behind;
                  the head stays round and the face slides across it; a limb can
                  swing forward, `Limb.forward`, which a turn shows across the screen)
    Motion/       MoveAnimation (2 keyframes, a style), MotionSet, Performer,    pure
                  StandardMotion (the moves every avatar dances), RobotMotion,
                  DinoMotion, PenguinMotion, GingerbreadMotion and UnicornMotion
                  (the standard moves plus the avatar's own)
    Appearance/   Skin (2 colours + ink) and the shared colours, SkinInfo,       pure data
                  AvatarInfo, skin IDs; Figure + ChildLook + DogLook + CatLook +
                  RobotLook + DinoLook + PenguinLook + GingerbreadLook +
                  UnicornLook (what an avatar looks like)
    Avatars/      AvatarID/SkinID, AvatarDefinition + AvatarCatalog, Bau,        pure data
                  Children (the boy and the girl), Dog, Cat, Robot, Dino, Penguin,
                  Gingerbread, Unicorn
    Rendering/    AvatarView + AvatarPortrait (public), CharacterFigure          SwiftUI
                  (Canvas, larger than the dancer's space so nothing is cut off, I-043;
                  places the figure, sway and the turn), Swirl (the
                  streaks round a spinning dancer, behind and in front), FigureLayout (pure
                  framing: full body or portrait), Sketch (shared shapes, face),
                  Garment (the T-shirt the boy and the dog share, the dress the
                  girl and the cat share), Bau's drawing, ChildDrawing,
                  DogDrawing, CatDrawing, RobotDrawing, DinoDrawing, PenguinDrawing,
                  GingerbreadDrawing, UnicornDrawing
    Resources/    Localizable.xcstrings (move, skin and avatar labels, de/en)
  Tests/AvatarKitTests/   catalog rules, Performer, avatar rules (every look different),
                          pose maths, framing, IDs, labels
```

### 4.4 How a beat becomes motion

```
audio frame ─► BeatClock ─► PlayheadPosition ─► Routine.cue(at: playhead, beatDuration:)   [app, pure]
                                                       │  StageCue
                                                       ▼
                                   Performer.transition(for: cue, by: dancer)             [AvatarKit, pure]
                                                       │  PoseTransition: Pose (own animation → special's fallback
                                                       │  → neutral), curve, duration = half a beat
                                                       │  (a mechanical move: a quarter beat, then it holds;
                                                       │   a stamp's off-beat: the same, easing in)
                                                       ▼
                                   AvatarView animates to it over that half-beat,          [AvatarKit, SwiftUI]
                                   turning the short way (the spin, a quarter turn at a time, forward)
                                                       │
                                                       ▼
                                   CharacterFigure draws HumanoidSkeleton + Figure + Skin  [AvatarKit, SwiftUI]
```

**Timing rule for avatars:** an avatar may animate *within* a beat, using the
`beatDuration` in the cue to scale its keyframes. It must re-anchor on every new cue and
must never run its own long-lived clock. Drift is therefore impossible: the worst case is
one beat of animation, which is corrected by the next cue. Each transition lasts exactly
the half-beat until the next cue, so the body is always moving and never freezes between
keyframes (I-016). Accent moves ease out of the beat; flowing moves ease in and out.
**Mechanical** moves (the robot dance, F13) are the one exception: they snap into each keyframe
at an even speed in half of the half-beat (`Performer.mechanicalSnapDivisor`) and hold still for
the rest, on the beat and off it, like a robot. **Stamps** (the stomp and the roar, I-027) lift on
the beat like an accent, then stamp down in half of the off-beat's half-beat, easing in
(`Performer.stampDivisor`), and hold still: the foot has landed a quarter of a beat before the
next count, whatever move it is. The duration still comes from the cue's `beatDuration`, so the
one-clock rule holds.

**Turning (F13).** `AvatarView` moves into each pose's spin by `Pose.shortestTurn(after:)`:
the equivalent angle nearest the last one, so a dancer turned to the side turns straight back
rather than all the way round; exactly half a turn goes forward. The spin, a long card (F20), turns
a quarter turn every half-beat, never more than half a turn ahead, so it always turns the same way. A limb can swing forward out of the body's plane
(`Limb.forward`, 0 out to the side, 90 straight ahead). Facing the viewer that reach is hidden;
`HumanoidSkeleton.turned(by:)` moves each joint sideways by its depth as the body turns
(`Turn.depthShift`), so an arm pointing ahead points across the screen once the dancer is turned.
Legs reach forward the same way: the dino's roar is a stride, one foot ahead and one behind
(F14). A leg keeps its depth when it is placed under the hip (I-025: before F14 no move swung a
leg forward, and the depth was lost).
The drawings don't change: they draw the turned skeleton.

**Moves switch sides every beat (F1).** `Performer` dances a move as authored on even beats and
mirrored (`MoveAnimation.mirrored()`, both keyframes through `Pose.mirrored()`) on odd ones,
using the cue's `beat`. The count-in has an even number of beats (4), so counts 1, 3, 5, 7 lead
with the authored side and 2, 4, 6, 8 with the other: two stomps in a row stamp one foot, then
the other; a sway goes left, then right. A symmetric move (clap, jump) is its own mirror image.
Mirroring keeps the way the dancer faces (`Pose.spin`): the robot, turned to the side for its
dance, swaps its arms without swinging round, the dino's roar steps with the other foot, and the
spin turns forward on every beat. A turned move doesn't lean: a mirrored lean would tip the dancer
backwards on every other count. F1 needed no new
field in the cue and nothing in the app: a routine stays a list of move IDs. A move's keyframes
are tuned for this: from one beat's off-beat into the next beat's mirrored pose stays within the
calm limit (I-016). A stamp (the stomp, the roar) finishes in its own count (I-027): it lifts a
foot on the beat and stamps it down early in the off-beat, so it reads next to any move; on the
next count the other foot does the same.

**A long move switches sides once per move (F20).** The cue says which count of the move it is
(`countInMove`) and how long the move is (`moveLength`). The side comes from `DanceBeat.moveNumber`,
the beat the move started on divided by its length, instead of the beat: a one-count move still
switches every beat, a long one every other beat. So a long wave waves one hand on both its counts,
its keyframes once per beat, and the next long wave the other hand, as two one-count waves do. A long
shake and a long robot dance work the same way: one side for both counts. Long
cards start on count 1, 3, 5 or 7, so the first long move of a bar leads with the authored side.

**A long move's second count can have keyframes of its own (F20).** `MotionSet.secondCounts` holds
them, and `animation(for:countInMove:)` picks them on the second count; a move without one dances
its first count again (the wave, the shake). The spin turns once over its two counts, a quarter
turn per keyframe (90°, 180°, 270°, 360°), each no more than half a turn ahead, so
`Pose.shortestTurn(after:)` keeps it going forward; the jump goes up on its first count and lands
on its second ("ta-da": knees bent, arms out wide), standing on both feet by the off-beat. The
robot's and the dino's sets add their own moves with `MotionSet.adding(_:)`, which keeps the
standard second counts.

### 4.5 Extension points (what "a new avatar" or "a new skin" costs)

| You want… | You add… | The app changes? |
|---|---|---|
| A new skin for an existing avatar | One `Skin` value (two colours + label) in the avatar's definition | No (the picker reads `AvatarInfo.skins`) |
| A new avatar with an existing look (another child) | An `AvatarDefinition`: an `AvatarID`, a label, a `ChildLook`, `MotionSet.standard`, skins | No (the picker reads `AvatarCatalog.all`) |
| A new look on the humanoid skeleton (like the dog and the cat, standing up to dance, or the robot) | A `Figure` case and its drawing in `Rendering/` (like `DogDrawing`, `CatDrawing`, `RobotDrawing`), then the avatar's definition | No (the picker scrolls, so it has room) |
| Its own dance style or other proportions | A `MotionSet` of its own (keyframes per move); proportions per avatar need the skeleton to take them as a value (today they are shared constants). A drawing can change how long limbs look without that: the dino's big body covers the tops of its legs (F14), and the penguin's covers all but a short stretch of its legs, drawn straight with no knee (I-038) | No |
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
| Special move | **the special animation** | the **fallback** core move's animation; the card shows a small badge of the owning avatar (🟢 F13: `MoveInfo.badge(for:)`, the owner's face in the dancer's colour, on the card in the train) |
| Unknown move (newer app) | idle | idle; the card shows "?" and is kept on save |

**Tray rule:** the tray shows `MoveCatalog.trayMoves(for: dancer)`: all core moves plus
the **current dancer's** special moves. Special cards already in a routine from other avatars
stay; they can be moved or removed, but not added from the tray. Switching dancers never
changes a routine; only how its cards are danced changes.

🟢 **The first special move (F13)** is the robot's `robotDance` ("Roboter" / "Robot", 🤖), seen
from the side: the robot turns 60° (its screen face stays in view) and its arms point ahead. Off
the beat both arms stick straight out in front; on the beat the upper arms open out a little, one
forearm points up and the other down, bent at right angles, with a small lean. The raised hand
rises beside the face, never over it (a test keeps it so). Like every one-sided move, the forearms
swap every count (F1, §4.4) while it keeps facing the same way. It is mechanical (§4.4). Every other dancer dances
`shake`, its fallback, in the shake's own style. The robot's motion set is the standard one plus
this move (`MotionSet.robot`).

🟢 **The second special move (F14)** is the dino's `roar` ("Brüllen" / "Roar", 🦖), also seen
from the side: the dino turns 60°, like the robot, so its stride and its arms show while its face
stays in view. Its arms are dino hands, T-rex style, swung forward. Off the beat they tuck up in
front of the chest and a knee comes up on the beat; early in the off-beat that foot stamps down a
step ahead, the other foot is behind, and both clawed hands thrust forward ("rawr!"), so the roar
has finished before the next count (I-027). On the next count the other foot stamps (F1), so the
dino stomps forward, always facing the same way. No lean (§4.4). It is a stamp (§4.4), like
`stomp`, its fallback, which every other dancer dances instead. A playful roar,
not a scary one. The dino's motion set is the standard one plus this move (`MotionSet.dino`).

🟢 **The third special move (F15)** is the penguin's `waddle` ("Watscheln" / "Waddle", 🐧), the
penguin walk every child knows, **seen from the front**: it faces the viewer, so the rock reads
(ROADMAP §3.3). On the beat it leans 15° over one foot and shifts 0.05 that way, the other foot
comes up a little with a bent knee, about half as high as a stomp, and the flipper on the lifted
foot's side flicks out, as if balancing, while the other stays at its side (livelier since I-039;
the flippers stood still before). On the off-beat both feet are down, it stands upright again and
both flippers are tucked at its sides. The flippers stay straight, and the flick stops short of
level even with the lean (72° plus 15°), so it never looks like F1's planned Airplane. The next
count is mirrored (F1), so card after card it rocks from foot to foot, flicking one flipper, then
the other. One count and flowing, like `sway`, its fallback, which
every other dancer dances instead (the robot and the dino too). Calm: the largest joint swing is
70°, also into the mirrored next count. It looks unlike every card on the beat: the sway's arms go
up, the stomp lifts its foot twice as high with fists up, the step-touch's arms swing bent and it
barely leans. The penguin's motion set is the standard one plus this move (`MotionSet.penguin`).

🟢 **The fourth special move (F25)** is the gingerbread man's `cookieHop` ("Kekshopser" / "Cookie
Hop", 🍪), **stiff as a biscuit** and seen from the front: the arms stick straight out and no elbow
or knee bends. On the beat the whole of him tips 16° over one foot in one piece, with a little hop
(0.05) and a small shift (0.04); on the off-beat he stands upright on both feet. The rig tilts only
the upper body, so the legs turn by the same angle in the pose: the leg he hops on points straight
down, the other stands out. It is a long card (F20), like `jump`, its fallback, which every other
dancer dances instead, and the first special move with a second count of its own: over one foot,
then over the other (`MotionSet.adding(_:secondCounts:)`). The next Cookie Hop is mirrored (F1), so it
starts over the foot the last one ended on. An accent. Calm: no joint swings more than 16°. It looks
unlike every card on the beat: no other holds its arms level there, and no knee comes up as in the
waddle and the stomp. F1's planned Airplane had that shape, so it needs another (ROADMAP §3.3). The
motion set is the standard one plus this move (`MotionSet.gingerbread`).

🟢 **The fifth special move (F16)** is the unicorn's `gallop` ("Galopp" / "Gallop", 🦄), **a pony
prancing**, seen from the front. On the beat it skips off the ground (0.09, lower than the jump) with
one knee as high as a stomp's, and both front hooves hang straight down from raised elbows, the one
over the lifted knee higher; it leans 6° away from that knee and shifts a little towards it. On the
off-beat it lands softly on both feet. A long card (F20), like `jump`, its fallback, which every
other dancer dances instead: one knee, then the other (its second count is the mirrored first). An
accent. It looks unlike every card on the beat: the stomp lifts a knee too, but stands on the other
foot with its fists up, and no other move lets its hands hang. The motion set is the standard one
plus this move (`MotionSet.unicorn`). A long leap was drawn too and is kept for a later dancer (D23).

**Where the badge shows:** only on cards in the train, the one place a special card can sit
while another avatar dances (the tray offers only the dancer's own). The face is
`AvatarPortrait` in a small white circle in the card's top corner, in the dancer's colour, as
the picker shows avatars. VoiceOver reads the count, the move and whose own move it is
("Robot, Robot's own move"). The floating and flying copies of a card carry no badge.

**A dancer's own cards in the tray:** they come after the core cards. On a narrow board (four
columns) the tray then takes a fifth column, with its cards a little closer together, so it
keeps two rows and every card stays at least 60 pt wide on a 375 pt-wide iPhone; a third row
would not fit there. A wide board keeps eight columns and grows a row. `TrayLayout` holds the
rule (pure, unit-tested). More cards than two rows of five is F1's bigger tray.

### 4.8 The avatars

| Avatar | ID | Figure | Skins (main / second colour) |
|---|---|---|---|
| Bau, the starter | `bau` | Round body | Body / arms and legs |
| Boy | `boy` | Short hair with a fringe, ears; T-shirt and shorts, red trainers; a thin darker edge round the T-shirt and sleeves (I-034) | T-shirt / shorts (denim; navy with the blue T-shirt) |
| Girl | `girl` | Centre parting and pigtails; dress with a sash, plum shoes; a thin darker edge round the dress and sleeves (I-034) | Dress / sash and hair ties |
| Dog | `dog` | Standing up to dance: golden fur, floppy ears, a patch round one eye, muzzle and tongue, a tail; the fur stays; a thin darker edge round the T-shirt and sleeves (I-034) | T-shirt / neckerchief |
| Cat | `cat` | Standing up to dance: black and white ("tuxedo") fur, pointy ears, white muzzle and blaze, whiskers, white paws, a long tail with a white tip; the fur stays; a thin darker edge round the dress and sleeves (I-034) | Dress (puffed sleeves, the girl's cut) / bow on its head |
| Robot | `robot` | Silver head (a short upright cylinder) with a dark screen face, glowing eyes and smile, an antenna with a bulb and a disc on each side; boxy body with a silver panel on the chest; silver arms and legs, dark bolts at shoulders, elbows and knees, round hands, boxy feet; the metal and the screen stay | Body / the heart on its chest and the antenna bulb |
| Dino | `dino` | A cute baby dino, standing up to dance: a round head with a wide snout, two nostrils, big shiny eyes, rosy cheeks and a long grin with two little fangs; rounded fins on the sides of its head and three soft bumps on top; a big, chubby body that covers the tops of its short legs, with a cream belly; three little toes on each foot and three little claws on each hand (dino hands); a long tail along the floor with rounded plates; a thin darker edge round the arms, the legs and the body and along the tail, so each shows against the others (I-029), none on the head or the feet; the belly, toes, claws and cheeks stay | The dino itself / its fins, bumps, plates, edges and nostrils |
| Penguin | `penguin` | Standing up to dance, shaped like a penguin, not a person in a costume (I-038): one bowling-pin body with no shoulders, in a dark slate blue coat (head, back, flippers) with a white belly; a round head with a heart-shaped white face, big shiny eyes, rosy cheeks and a small orange beak; stiff flippers, one paddle each with no elbow, shorter than an arm and tapering to a rounded tip, with a thin darker edge so they show against the body; short orange legs with no knee and wide orange webbed feet pointing a little outwards; a knitted bobble hat and a scarf with its end hanging down the chest; a thin edge in the skin's shade round the scarf (I-034); the coat, belly, face, beak, legs and feet stay | The hat and the scarf / the hat's brim, the bobble and the stripes on the scarf's end |
| Gingerbread man | `gingerbread` | A flat biscuit cut from a tin (F25): a head wider than high, a thick neck, a chubby body that covers the tops of his legs, short arms and legs that widen into round ends, no hands or shoes. Baked: a thin dark edge, a toasted crust of three rings that lighten inwards (`GingerbreadLook.crust`), a golden middle, specks of spice; piped white icing with a soft shadow in wavy lines at his wrists and ankles and across his forehead, and an icing smile; big shiny eyes and rosy cheeks; the biscuit, icing and cheeks stay | The bow tie and three buttons, each stuck on with a blob of icing / the bow's knot |
| Unicorn | `unicorn` | A white pony standing up to dance (F16): a big golden horn with grooves, the highest point of any dancer, so its round portrait moves down and shows a little more until the tip is clear of the rim round it (`Figure.portraitReach`, `FigureLayout.portraitRim`); pointed ears, a pink muzzle, big shiny eyes, rosy cheeks; a rainbow mane in six colours, from red to purple, that falls over one shoulder, and a rainbow tail that swings up in a hop; a thin lilac edge round the coat, which would vanish on a light background, and a darker one round the hair; hooves at the hands and feet; the coat, horn, mane, tail and cheeks stay | The star on a ribbon round its neck and the hooves / their edges |

- **All ten dance the standard moves** (`MotionSet.standard`) on the shared skeleton, so every
  routine looks right with every dancer. The robot also dances its own robot dance (F13, the
  first special move), the dino its roar (F14), the penguin its waddle (F15), the
  gingerbread man his Cookie Hop (F25) and the unicorn its Gallop (F16), §4.7. 🟡 Later: the dog's
  could be a tail wag.
  Each special move has a core fallback.
- **Every avatar offers the same colours in the same order** (`sunny`, `berry`, `ocean`, `leaf`,
  `grape`, `pebble`: yellow, pink, blue, green, purple, grey; the swatch is the main colour), so
  the chosen colour stays when the child switches dancer. `Skin.sharedOthers` lists them after
  the default; the boy swaps in his own second colours (the shorts).
  A future avatar may offer others; switching to it then shows its default skin (§5).
- **A figure is not a skin.** Skin tone and hair colour belong to the child's look, and the
  dog's and the cat's fur, the robot's metal and screen, the dino's belly and the penguin's coat,
  face, beak and feet to their looks; none of them changes with the colour. The penguin stays
  black and white in every colour, its hat and scarf take the colour (the owner's choice, F15): a
  penguin in the skin's colours would read as a chick in yellow. One per child for now; a skin-tone choice is decision D8 in
  `docs/ROADMAP.md`.
- **Drawing order** is back to front: legs and shoes, the clothed body (tilted with the body),
  the head with hair and face (tilted), then the arms. Shoes are drawn so their soles sit where
  Bau's round feet touch the ground, so jumps and crouches land the same for every figure.
  Seen from behind (mid-spin), a child's head is all hair, the dog shows only fur and ears, and
  the cat its fur, ears and bow. The dog's and the cat's tails are drawn behind the body, and in
  front of it when seen from behind. The cat's tail curls out wide, clear of its black arm.
  The robot's head keeps its outline from every side; its screen slides across it like a face
  and is cut off at the head's edge (I-020), and from behind it shows plain metal, the antenna
  and the discs. Its chest panel and heart only show from the front.
  The dino's head works like the dog's: its snout slides across with the face, its fins move in
  towards the middle but keep their size, and the far fin goes behind the head. Its tail grows
  out from behind the body and, seen from behind, is drawn in front of it, with a row of bumps
  down the back; the tail's outline stops where it meets the body. The body's edge runs across the
  tops of the legs it covers, and the feet cover the ends of the legs' edges (I-029). The dino's **legs and feet are
  drawn without the turn's sideways squash** (`Turn.bodyScale`), like a head, so they don't get
  thin as it turns, and a little wider side on, where a thigh is seen from its widest side
  (`DinoDrawing.legWidth(turn:)`, unit-tested).
  The penguin is drawn back to front: the flippers behind, its short legs, its bowling-pin body
  over their tops (each leg starts inside the body, `PenguinDrawing.legTop(of:)`, unit-tested in
  every pose that leans or lifts a knee), the feet over the body so a lifted foot shows, the head
  with its hat, the scarf, then the flippers in front. Its face (the white mask, cheeks and eyes)
  slides across the head and is cut off at the head's edge like the robot's screen, while its beak
  sticks out side on like the dino's snout. The hat sits on top and looks the same from every side;
  its bobble and brim stay inside a portrait (`PenguinDrawing.hatReach`, `brimReach`, unit-tested).
  The scarf's band wraps the neck over the bottom of the head and keeps its width as the penguin
  turns, like the head; its end hangs down the chest and only shows from the front, and from behind
  the penguin is all coat. A flipper is one stiff paddle
  (`PenguinDrawing.flipper(along:)`, I-038), always as long and never bending at the elbow. It
  points along the upper arm turned towards the hand, the upper arm counting one and a half times
  as much (`flipperDirection(along:)`, I-039): it follows the hand without pointing straight at
  it, so when the clap folds the hand past the shoulder (I-018) it turns smoothly instead of
  flipping round in one frame, as pointing at the hand did. A segment a turn makes too short to
  point anywhere takes the other's direction, or straight down (unit-tested). The shoulders are inside the body, so the flippers grow out of it,
  and a round shoulder in the coat's colour hides the outline there.
  The gingerbread man is one piece: all of him is drawn in the edge colour first, then in each ring
  of the crust, a little smaller every time, and in the biscuit's colour last, so the crust runs
  round the whole of him and never between a leg and the body. An arm in front is drawn once more in
  a layer of its own, its upper arm faded out at the shoulder, so its crust shows where it crosses
  the body and it still grows out of him. His arms are the skeleton's with a shorter forearm
  (`GingerbreadDrawing.stub(of:)`), so they bend for a clap but end in a stub, and tipped over with
  them straight out he still fits the figure's width; his feet are thicker than everyone's and
  raised by the difference (`leg(of:)`), so his soles touch the ground where theirs do (both
  unit-tested). The bow tie is drawn last, over the shoulders. As he turns, it, the buttons and the
  specks slide round his front with the face; from behind he is plain biscuit with his icing lines.
  The unicorn is drawn back to front like the cat, the tail behind the body and the mane between body
  and head; seen from behind the tail is in front and the mane covers the back of the head. The mane
  and the tail are one shape each, striped by the same rule (`Tress`, unit-tested).
- **The canvas is larger than the dancer's space** (`FigureLayout.bleed`, I-043), above it and at both
  sides, because a canvas cuts off what is drawn outside it. Layouts still see the space alone.
- **Small circles** go through `Sketch.ellipse`, which scales the canvas rather than the path:
  SwiftUI draws a very small ellipse as a rectangle (I-041, unit-tested on the drawn pixels).

## 5. Dancer, ownership and unlocks (app side)

🟢 **The dancer belongs to the whole app**, not to a routine: one `DancerSelection { avatar, skin }`
held by `DancerStore` (separate from `StudioStore`) and saved in `dancer.json` (§9). Every
routine is danced by it. On load, `resolved()` repairs what this version can't show: an
unknown avatar becomes the starter dancer, a skin the avatar doesn't have becomes its default.

🟢 **The place** (F22) belongs to the dancer too: `DancerSelection.place`, the studio or a world's
place, saved in `dancer.json`; an unknown place resolves to the studio (§3.1).

🟢 **The dancer picker.** The stage shows the dancer's face (`AvatarPortrait`) at the top left;
tapping it opens `DancerPickerView`, a sheet with one card per avatar (`DancerStore.avatars`,
each shown in the colour it would wear, `selection(as:)`; the chosen one waves, a still
`.dance(wave)` cue, since nothing in the picker follows the music) and the
current avatar's colour swatches. Both rows scroll sideways and snap to whole items, so more
avatars and colours fit; the next item peeks in at the edge, and the picker opens scrolled to
the current choice. Cards are a fixed size (smaller where the height is compact, iPhone in
landscape). The rows are plain `HStack`s, not lazy ones, so every item stays reachable for
VoiceOver and the UI tests. Colour swatches are 72 pt, above the 60 pt minimum, because young
children aim less precisely. A pick is fun to make: the dancer's card hops and lands with a
squash, a colour pops, and the phone gives a light selection haptic. The tray gives the same
haptic each time a tap adds a move card to the train (§8). These are SwiftUI keyframe
animations triggered by the selection, not timed by a clock; nothing here follows the music, so
the one-clock rule (§7) is untouched. With Reduce Motion on, nothing moves; the selection frame
still shows the choice. A pick sound is not built (it would need a second player node in the
audio engine and an injected effect player). Every tap calls `DancerStore.setAvatar` or `setSkin`, which
saves straight away; the stage behind updates at once, also while a routine plays. Switching
avatar keeps the colour if the new avatar has it, otherwise it wears its default skin. There
is no text: avatar and colour names are VoiceOver labels.

🟢 **Ownership** decides which avatars a child can pick (F18, built 2026-12-10). It is app state,
not AvatarKit state. AvatarKit only describes what exists. `DancerStore` gets it injected as an
`AvatarOwnership`. The app's is `OwnedAvatars`: the six starters (Bau, the boy, the girl, the
dog, the cat and the robot) plus each avatar won from a rival (`OwnedAvatars.rivals`, the worlds'
champions, F21: Rex, who gives the dino in the jungle's finale, the penguin, who gives itself in
Ice's, the gingerbread man, who gives himself in Candy's, F25, and the unicorn, which gives itself
in Clouds', F16; the penguin was a starter from
F15 until Ice locked it, as the owner decided on 2026-12-18).
It reads the shared `QuestBook`, so a win unlocks the dancer at once. `setAvatar` refuses
an avatar the child doesn't own; at launch, a saved dancer the child doesn't own (picked before the
dino was locked, or a lost win) becomes the starter dancer, and the file changes with the next
pick. `avatars` still lists all ten, so the picker can show a locked one; `isOwned` tells which.
A unit test keeps every avatar within reach: each is a starter or some rival's reward.
The picker shows a locked avatar calmly: in greyscale and faint, with its rival's face in the
corner, and no lock, price or nudge. A tap on it closes the picker and
opens that rival's world's map (F21), or the world on the way while that one is closed; VoiceOver
says whom to beat for it (`ChampionLabels.winFrom`).

🟢 **Places** open the same way (F21): `DancerStore` gets a `PlaceAccess` injected, and the app's
`OpenPlaces` opens the studio always and a world's place once the world is open on the path (the
jungle from the start, Ice once Rex is beaten), reading the shared `QuestBook`. `places` lists only
open places, `setPlace` refuses a closed one, and a saved place that isn't open shows the studio.

```
@MainActor protocol AvatarOwnership: AnyObject {   // injected into DancerStore; a double in tests
    func owns(_ avatar: AvatarID) -> Bool
}
```

Every skin is owned: `owns(_ skin:)` joins the protocol with the first skin to earn or buy.

| Source | How it's obtained | Stored where |
|---|---|---|
| Starter | Bundled and owned from the first launch | Nothing to store (`OwnedAvatars.starters`) |
| Earned | Beating a rival in Dance-Off Quest (F18) | `quest.json` on the device, through `QuestBook` (§9) |
| Purchased ("super premium") | In-app purchase via StoreKit 2, behind a **parental gate** | Verified StoreKit transactions; nothing of our own |

Ownership is made of these three sources combined. The starter and earned sources are built;
purchasing waited for Gate B (D13); since D18 (Gate B dropped) it is the owner's call.

**Rules**
- All avatar content (rigs, moves, skins) ships in the app. Ownership only unlocks it. That
  makes the guest preview for shared dances (§6) and offline use possible.
- **Earning never judges the child's body or taste** (D13, 2026-12-10; replaces "earning never
  judges the dance"). 🟢 A rival is earned by winning its battle (F18): Copy rounds check memory
  (the answer equals the rival's phrase), Groove rounds check keeping the beat, with generous
  windows, hints and retries, and never a failure screen. Nothing judges how a child dances or
  what they make in the studio. The rules: `docs/quest_plan.md` §3.
- Kids Category: every purchase prompt and "Restore purchases" sits behind the parental gate.
  There are no purchase nudges in the child's flow; a locked avatar is simply shown, calmly,
  with no urgency.
- If ownership is lost (refund, or progress lost on reinstall), the dancer resets to the starter avatar. Routines
  are unaffected because of the fallback rule (§4.7).
- StoreKit's link to Apple is the only exception to "nothing leaves the device". No third-party code is involved.

Open: whether earned progress should survive a reinstall (for example via iCloud key-value
storage, which is Apple-only). The earning rules are built (`BeatBauCore/Quest`, F18).

## 6. ⚪ Sharing (later, after the App Store release)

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

- `WorldSound` (WorldKit, pure) renders one 8-count bar of a world's music (`WorldMusic`: the
  world and its layers) and a 4-beat count-in as sample arrays. `PerformancePlayer.play` hands the
  music to `Transport.start(clock:music:)`; the studio and the battles play the studio's beat
  (`WorldMusic.studio`) for now. `AudioTransport` renders each world's bar the first time it is
  needed and keeps it; the count-in is the same in every world.
- The backdrop (D16) follows the same playhead: `SceneCue(at:beatDuration:)` turns it into
  `.still` or the half beat being heard (its number from the start, off-beat, count-in), like the
  dancer's `StageCue`. `StudioStore.sceneCue` and `BattleStore.sceneCue` publish it. A battle
  plays its rival's world's music (`RivalScript.world`, Rex's jungle).
- `AudioTransport` queues them back to back on an `AVAudioPlayerNode`, sample-exact.
- `DisplayLinkTicker` calls `PerformancePlayer.tick()` every display frame. The player reads
  `Transport.currentFrame` (player sample time, advanced by host time since the last render,
  minus output latency), and `BeatClock` turns that into a `PlayheadPosition`.
- **`PerformancePlayer`** plays one performance: the count-in (left out only for a replay the child
  asked for: the battle's 👁), then the bar as often as asked. It
  tells whoever started it when the performance ends by itself (`finished` or `interrupted`); a
  stop isn't an end. `StudioStore` plays the child's routine through one, so its `playhead` and
  `isPlaying` are the player's. The battle (F18) gets a player of its own on the same transport:
  one audio engine, one performance at a time. A Groove tap is judged by the frame the player
  hears when it arrives (`heardBeatFrame()`), on the same clock.
- Lit slot, avatar cue and the Jetzt du! card are all derived from that one position. The store
  says what is danced now (`litCount`, `currentCard`, `upcomingCard`, `isOnLastBeat`, `isOnBeat`,
  in `StudioStore+NowDancing`), so every view that follows the music reads the same values.
- **Tempo rule:** `44_100 × 60 / BPM` must be a whole number, so there's no rounding drift.

**The TV (F9).** With Screen Mirroring on (Control Center; apps can't start it), a TV connected by
AirPlay shows a picture of its own instead of a copy of the phone: `TVStageView` (the dancer, the
eight counts) under the studio and the dancer picker, `TVNowYouView` (the dancer, the big card,
the counter, the next card) under Jetzt du!. `View.tvStage` registers them with iOS 27's scene
accessory (`sceneAccessory` with `ExternalNonInteractiveAccessory`); the system shows the one of
the screen on top while a display is connected. Since the iOS 27 SDK the system no longer offers an
external-display scene by itself; older iOS versions just mirror. The TV pictures read the same
stores and the same playhead as the phone: one clock, nothing to keep in step. The music follows
the mirroring to the TV, and the playhead already subtracts that route's latency. The TV picture
itself reaches the screen later than the phone's; drawing it that much ahead (a constant from the
same clock, measured on real TVs) is planned, not built (`docs/ROADMAP.md` §3.2). Losing the TV is
a lost output device: playback stops (see the table below).

**The battle on the TV (F18).** The battle's full-screen cover registers `.tvStage(.battle)`:
`TVBattleView` shows Rex and the child's dancer large, side by side, the rounds as dots, the
count-in and the drum's sparkle on every hit. The cards and the drum stay on the phone. It reads
the same `BattleStore`, so the phone and the TV show the same beat.

**The Show on the TV (F24).** A world's Show registers `.tvStage(.show)`, and its dancer picker
`.tvStage(.dancerPicker)` with the same picture: `TVShowView` shows the child's dancer large in the
world's backdrop (the phone's `ShowStage`, with a bigger count-in) and the eight counts underneath
(`TVCountStrip`, over any `TrainBoard`), from the same `ShowStore` and playhead.

The overworld's registration (F23) stays under every other screen (the studio, its picker and
Jetzt du!, the maps and the battles), so its `onAvailabilityChange` hears the TV come and go on
every screen and tells `StudioStore.tvAvailabilityChanged`; a screen registered while the TV is on
first hears `false`, then `true`, which is why only the overworld's reports (the studio's did until
the studio became a cover over the overworld). While the overworld shows, the TV shows
`TVOverworldView`: the same sea, islands and dancer, standing still.
`StudioStore.isTVConnected` lights the TV button on the stage, which opens `TVGuideView`:
three pictures (swipe down from the top-right corner, Screen Mirroring, the TV, or stopping it
once on), lit in turn by a plain animation, since nothing there follows the music. Every
registration logs (category `TVStage`) when it registers, when the TV comes or goes and when its
picture shows or leaves, so a device's console tells whether iOS offered the TV at all.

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

**Audio is never warmed up on the main thread.** Activating the session blocks while the system
routes audio (longer with Bluetooth), and building the engine's output (`mainMixerNode`),
preparing and starting it all wait for the audio server too: for seconds when it stalls (I-014,
I-022). So a warm-up does all of it off the main actor: at launch (`prepare()`), after the
events above, and when play finds the engine stopped. The transport hands its engine and player
(`Sendable` in the iOS 27 SDK) to the warm-up and doesn't touch them until it hands them back.
A pure `AudioWarmUp` in BeatBauCore decides (unit-tested):

- A prepare joins a warm-up that is already running, and leaves a running engine alone.
- A play during a warm-up waits for it and starts as soon as the audio is ready. Meanwhile
  `isPlaying` is true and `currentFrame` is `nil`, so the store simply waits for the first frame.
  The log says when a play had to wait, so device tests can spot it.
- A stop, interruption or lost output cancels a waiting play: music never starts by surprise.
- A failed warm-up is logged and drops a waiting play (the store sees `isPlaying` false and
  stops); the next play or prepare tries again.
- A warm-up that finishes after a media services reset is thrown away; its engine is stopped
  and released in the background, like the one the reset replaced.

There is no time limit on a warm-up: it couldn't cancel a call that waits for the audio server,
and it would add a second time source. If the server never answers, AudioToolbox ends the app on
purpose (`_ReportRPCTimeout`); no app code can prevent that. Off the main thread, a slow server
only delays the first count-in instead of freezing the UI or tripping the launch watchdog.

Stopping the player is all the store needs: `isPlaying` turns false and its next frame stops
playback, exactly as at the end of a routine.

## 8. 🟢 State and data flow

```
View intent ─► StudioStore.edit { Routine mutation (pure, throws on invalid) } ─► autosave via RoutineRepository
                         │
                         └──► @Observable state ─► Views re-render

Tray card tap ─► StudioStore.tapTrayCard ─► Routine.add (first empty count) ─► the count it landed on
                         └─ train full: nothing changes, fullTrainTaps goes up ─► the train shakes

Launch: SplashStore.run ─► waits 3 s on the injected clock ─► isShowing = false ─► the splash fades

Dancer picker: avatar tap ─► DancerStore.setAvatar ─┐
               colour tap ─► DancerStore.setSkin   ─┴► autosave via DancerRepository ─► stage re-renders

Battle (F18): BattleStore.start ─► PerformancePlayer: the intro (first battle) ─► onEnd ─► Battle.handle ─► "Jetzt du!"
              tray tap ─► Battle.addToAnswer ─► ▶ playAnswer ─► the child's dancer performs ─► onEnd ─► Battle.handle
              drum tap ─► PerformancePlayer.heardBeatFrame ─► GrooveJudge ─► sparkle (each beat counted once)
              "Jetzt du!" ─► BattleStore.playReady waits on the injected Clock ─► Battle.handle ─► the first phrase
              reaction ─► BattleStore.playReaction waits on the injected Clock ─► Battle.handle ─► the next phrase
              last round passed ─► QuestBook.recordWin ─► quest.json (once) ─► OwnedAvatars ─► the dino unlocks
```

- `Routine` is a value type that validates its own changes (`RoutineError`).
- A rejected change leaves state untouched and is logged.
- **Tap fills, drag places (F8).** Tapping a tray card adds it to the first empty count
  (`Routine.firstEmptySlot`, so a gap left by a removed card fills first). There is no picked
  card and no mode to remember. A copy of the card glides from the tapped card to its count,
  frame to frame, ending exactly where the slot draws the card (`CardDragState.startFlight`;
  the slot holds its card back until the flight lands, I-021), and the phone ticks. A full train changes nothing: the store counts the tap (`fullTrainTaps`), the
  train shakes and the phone gives a soft bump. With Reduce Motion on there is no flight and no
  shake. Tapping a filled count takes its card off. Dragging is unchanged: put a card on any
  count, swap two cards, drag a card off the train to remove it.
- **Long cards (F20).** `Routine` stores its cards as `placements` (a move, its first count and
  its `MoveLength`), sorted and validated in one place: inside the eight counts, a long card on a
  pair starting at count 1, 3, 5 or 7, no two on one count. `slots` (the move on each count) is
  derived, so `CopyCheck`, `AnswerTrain`, the cue and the TV keep reading counts. The routine
  doesn't know which moves are long: the store passes `MoveInfo.length` from the catalogue. A tap
  puts a long card on the first free pair (`firstFreeStart(for:)`); with none the train shakes,
  as when full. Tapping either count takes the whole card off. A drop snaps to the pair under the
  finger (`Routine.dropTarget(for:at:)`; the view lifts that pair while dragging). From the tray
  it replaces the cards it lands on; from the train it swaps them into the counts it left, keeping
  their order, and when they don't fit there (a short card on a long one whose other half has no
  room) nothing moves (`RoutineError.doesNotFit`) and the card goes back. The pair stays lit for
  both beats (`litCounts`), with two dots filling one per beat (`countInLitMove`), and "Jetzt du!"
  shows the card after the long one as next. The train lays its wagons out with `TrainLayout` on a
  `Grid`, a long wagon over two columns.
- **Long cards in battles (F20).** A rival's phrase is written as cards in order; `PhraseLayout`
  lays them on the bar once, with the catalog, a long card on a pair. A long card that would start
  on count 2, 4, 6 or 8, shown once or again, is refused (`RivalScriptError.misaligned`), and the
  first round must open with two one-count cards, which the intro shows going on one per count
  (`.introNeedsShortMoves`). `Battle.phrase` stays count by count (a long card on both its counts,
  as in `Routine.slots`), so `CopyCheck`, hints, ticks and the drum are unchanged;
  `phrasePlacements` gives the cards. The rival's routine places a long card once over its pair;
  the intro's joy jump is one long card over counts 7–8; a phrase made shorter after two misses
  ends on a whole card (`PhraseLayout.wholeCards`). The tray offers long core cards with their
  mark; the answer train lays out `BattleStore.answerWagons` like the studio's train, and Rex's
  row shows a long card twice as wide, lit for both its counts (`litRivalCard`).
- **Splash (F10).** At launch Bau hops above the app's name for at least 3 s
  (`SplashStore.minimumDuration`, waited on a `Clock` the composition root passes in, so tests
  don't wait). The studio is built underneath at once, so the audio gets ready meanwhile, and
  is hidden from VoiceOver until the splash fades. A cancelled wait still hides the splash. It
  only shows once per launch; coming back from the background doesn't show it. Bau stands still
  with Reduce Motion. The name is the one visible text besides move labels and "Jetzt du!".
- Changes made while playing (cards, dancer, colour) show up immediately; repeat applies at
  the next play. Every performance counts in (5-6-7-8); there is no switch for it.
- **Clear all** (the bin in the controls) takes every card off the train in one edit; the repeat
  setting stays. The store keeps the routine as it was, and the same button, now an arrow, puts
  it back (`undoClearAll`). Any other change to the routine ends the undo, adding a card with a
  tap included. The undo lives in memory only, so a relaunch forgets it. Undo rather than a
  confirmation question, because the children can't read one.
- **The battle (F18, `BattleStore`).** It drives the pure `Battle` (§3, `Quest/`) with a
  `PerformancePlayer` of its own: every performance is an ordinary count-in and bar on the one
  clock, and the cues for the rival and the child's dancer (`BattleStore+NowDancing`) come from
  its playhead, so the phone and the TV agree. The count-in is left out where nothing needs
  getting ready: the first phrase after "Jetzt du!", 👁's replay, and the child's Copy answer; the
  drum's turn keeps it. The rounds flow by themselves: after the intro (or, when the intro was
  seen earlier in this launch, at the start) "Jetzt du!" shows (`Battle.Phase.ready`) and the first phrase follows, and after the rival's
  reaction the next phrase (or, after a miss, the same one again) starts. Nothing else
  starts by itself: ▶ plays the child's answer (it shows only with a card on every answer count),
  and after an interruption ▶ shows the rival again; a stopped child's turn goes back to building
  the answer, with no miss. A drum tap is judged on the frame heard as it arrives. A reaction
  shows for `BattleStore.reactionDuration` and "Jetzt du!" for `BattleStore.readyDuration`, waited
  on the injected `Clock` by `playReaction()` and `playReady()` (`BattleStore+Moments`), which the
  view runs while one shows (the splash's pattern): no timer, and no animation completion moves
  the battle on. A cancelled wait leaves the moment to show again. The X, which skips the intro and
  then closes the battle, rests while "Jetzt du!" shows (`isCloseEnabled`, I-028), so a quick second
  tap after the skip, or a tap as the intro ends, doesn't close the battle.
  The win is recorded in the `QuestBook` the moment the last round is passed (during the rival's
  last amazement, `Battle.earnedStars`), once per battle; a rematch can only raise the stars.
- **The intro once per launch; guided battles, then from memory (F18, after the first play-test).**
  The first battle against a rival in each launch of the app opens with the how-to-play intro, one
  bar (`Battle.Intro`: the rival dances the first two moves of round 1, the cards go on the train,
  the child's dancer copies them, both jump for joy); later battles in that launch open with
  "Jetzt du!". `QuestSession`, one instance from the composition root and never saved, remembers
  the rivals whose intro has ended or was skipped (`BattleStore.send`); a battle closed during
  the intro leaves it unseen. Until the rival is beaten once the battle is guided
  (`Battle.Guidance`): the rival's phrase stays in view as cards (`rivalCards`, its danced card
  lit), and the tray holds only the moves in play and one more (`BattleTray`). Rematches are from
  memory: the cards hidden until a miss, every core move. When two misses make the phrase shorter, the change shows while
  the rival counts in to it (`isShowingShorter`, from `Battle.droppedAnswer` and `droppedPhrase`):
  the lost wagons and the rival's lost cards puff away in sparkles (`PuffAway`, resting gone like
  the drum's sparkle) and a magic wand twinkles over the rival (`ShorterWand`, no circle round it;
  VoiceOver: "makes it shorter"). After any Copy miss the rival dances the phrase again, after the count-in (a moment to look
  up). On the child's turn 👁 replays it at once, without the count-in, and ? replays the intro (`BattleStore+Help`); the X skips the intro. Right cards get a ✓ as the
  child's dancer dances them (`rightAnswerCounts`). In the Groove demo a finger taps the drum on
  every beat and eight dots fill (`demoDrumBeat`, `filledBeats`). The rival's own move is never a
  phrase: it is the prize, its victory dance; the victory shows its card as unlocked
  (`unlockedMove`), and it is on the shelf once the child dances as the rival's dancer.
- **The overworld, the first screen (F23).** The splash fades into `OverworldView`, which the
  composition root builds with an `OverworldStore` and gives the studio to open. A sea with the
  islands along a dotted path, up from the bottom in portrait and across in landscape
  (`OverworldMap`, shared with the TV): the studio a round window onto a little stage with a house
  badge; each world a round window onto its backdrop, whole once open (D20; `BackdropView`, still),
  with its champion's face and, once beaten, its stars (they left the stage); a closed world and the
  fog grey and faint, the fog with no face. The way to a closed island is faint. The child's dancer
  stands on the current world, which breathes (not with Reduce Motion). A tap asks the store for the
  destination: the studio opens as a full-screen cover, a world's map as another; a closed island,
  the fog or an arrival held back is disabled. The audio engine warms up under the splash, on the
  overworld (`StudioStore.prepareAudio()`, from the composition root), so the studio and the first
  battle start on time. The stage's bottom left is a home button (a map; VoiceOver "Karte"), which
  stops the studio and closes its cover: one audio engine, and the overworld is quiet. The overworld
  calls `show()` when it appears and whenever a cover closes; when an arrival is waiting, inside an
  animation (after a short pause, so the cover has gone), so the way's bright dots grow along it
  (`trim`), the island wakes from grey and the dancer moves onto it; with Reduce Motion, at once.
- **The worlds' maps (F21).** A world's island on the overworld (F23), or a locked dancer in the
  picker (after the picker has closed; from the studio, which stops first), opens that world's
  map: `WorldMapView` shows over the overworld or the studio in a full-screen cover, with a
  `WorldMapStore` from the composition root. The map draws the world's whole backdrop (D20) and
  its path of stones: passed ones with a tick and stars, the next one
  pulsing (not with Reduce Motion), later ones faint and not tappable, the finale with the
  champion's face. A tap opens that step's battle over the map; a stop's ✓ closes back onto the
  map, the finale's ✓ also closes the map, back onto the overworld, where the path grows to the next
  world (or the studio, for a map opened from the picker; the path grows when the child goes home). A round window at
  the top right shows the next world (grey until open, whole after), with an arrow; it is faint and not
  tappable until this world's champion is beaten, then shows that world's map in place. One at the
  bottom left leads back to the world before. VoiceOver names each champion in its own words
  (`ChampionLabels`: German builds "Rex' Tanz" and "Tanz des Pinguins" differently, so every
  champion has its own strings). On a TV the map shows the world with its champion
  (`TVWorldMapView`).
- **A world's Show (F24).** The map's bottom right holds the world's Show, off the dotted path: a
  stone with the studio's little stage (`LittleStage`, shared with the overworld), open from the
  start, with a tick and no stars once danced (VoiceOver "Übungsplatz: dein eigener Tanz",
  value "geschafft"). A tap opens `ShowView` over the map with a fresh `ShowStore` from the
  composition root (`makeShow`, threaded like `makeBattle` through the overworld and the studio):
  the close button and the dancer's face on the stage (`DancerButton`, shared with the studio's
  stage; it opens the dancer picker without its places row), ▶ under it once a card is on the
  train (it stops a dance), then the studio's `BeatTrainView` and `MoveTrayView` over the
  `ShowStore`, with the studio's card drag (`cardDragOverlays`, shared). The first dance done
  sparkles over the stage and VoiceOver says "Geschafft!"; the X goes back to the map. The TV shows
  `TVShowView` (`.tvStage(.show)`): the dancer big in the world's backdrop and the eight counts.
- **The battle screen (F18).** A step on the map opens the battle: a fresh `BattleStore` from the
  composition root's factory, for a `WorldBattle`, shows in a full-screen cover. One `AudioTransport` serves the studio and every battle, one performance at a
  time. `BattleView` starts the rival on appear, stops on disappear and when the app leaves the
  foreground, and runs `playReaction()` in `.task(id: phase)`. The rival's reactions are keyframe
  animations on the view around `AvatarView`, triggered by the phase; with Reduce Motion nothing
  moves, and a plain star over the rival still shows its amazement (no circle round it, so it
  never looks like a button). A wobble shows no sign: the orange hint and the replay say "try again".
  The answer train is the studio's train (`WagonSlot`); the drum reacts on touch-down (a
  zero-distance drag, not a button, which fires on release) and sparkles on every hit. After the
  win the child's dancer steps off the stage and the rival dances its own move alone (I-036); the
  victory panel shows the stars, the unlocked dance (the rival's own move card in a gold frame
  with an open padlock and sparkles, popping in once; not a button, a tap does nothing) and one
  green ✓, which sets the won dancer as the child's and closes the battle. A rematch is a new battle from the Dance-Off stone on the rival's map, not a button here. The tray is disabled
  while it isn't the child's turn (VoiceOver says dimmed; the UI tests wait for it). UI tests can't
  win Groove: `-questSeed <rival>` counts that rival as beaten, and every champion before it, since
  worlds open in order (F25), only together with a `-storageFolder`.
- **Every launch starts with an empty train (F11).** `StudioStore` doesn't read the saved
  routine back (repeat ×1 too); the first edit autosaves over it. The dancer and its colour are
  still restored. Coming back from the background keeps the train as it was. Keeping dances
  is the routine gallery's job (F4).

## 9. 🟢 Persistence

Everything lives in `Application Support/` on the device. Every write is atomic.

| File | Current format | Codec |
|---|---|---|
| `routine.json` | v2: `{ "schemaVersion": 2, "routine": { "placements", "slots", "repeatCount" } }`. `placements` (F20) is optional: each card's `move`, `start` and `length` (1 or 2). `slots` is still written, so a build from before F20 reads a long card as its move on both counts. Read: `placements` when valid and matching `slots`, otherwise every move in `slots` as a one-count card, so nothing is lost | `RoutineFileCodec` (also reads v1, which had `isMirrored`/`hasCountIn`, and v0, the unversioned PoC format) |
| `dancer.json` | v1: `{ "schemaVersion": 1, "avatar": "bau", "skin": "ocean", "place": "jungle" }`; `place` (F22) is optional: missing means the studio, and a place this version doesn't know, or a world's place not open yet (F21), shows the studio until the next pick saves over it; the places are `"studio"`, `"jungle"`, `"ice"`, `"candy"` (F25) and `"clouds"` (F16); the avatars are `"bau"`, `"boy"`, `"girl"`, `"dog"`, `"cat"`, `"robot"`, `"dino"`, `"penguin"`, `"gingerbread"` and `"unicorn"` (an older build dances an unknown one as Bau), the colours `"sunny"`, `"berry"`, `"ocean"`, `"leaf"`, `"grape"` and `"pebble"` (each added as a new value, no format change) | `DancerFileCodec` |
| `quest.json` (F18) | v1: `{ "schemaVersion": 1, "beaten": { "dino": 3 }, "worlds": { "jungle": { "stops": { "copy": 3 } } } }`: each beaten rival (`RivalID`) with its best stars and, since F21, each stop passed on a world's path (`WorldID`, `StopID`) with its best stars; since F24 also a
world's Show, as the stop `"show"`, written the first time a dance there is danced to its end (with
3 stars: nothing is judged), so no new version. `worlds` is optional and written only once a stop is passed, so a file from before F21 reads as no stops passed and a build from before F21 ignores them. Rivals, worlds and stops this version doesn't know are kept and written back (an older build keeps the rivals `"gingerbread"`, F25, and `"unicorn"`, F16, and the worlds `"candy"` and `"clouds"`, so no new version); stars are brought into 1–3. Saved the moment a win or a stop is recorded | `QuestFileCodec` |

The codecs are pure. They reject a file from a newer app version
(`FileFormatError.newerVersion`) and a version no app version writes: missing where one is
required, zero or negative (`FileFormatError.invalidVersion`). JSON is written with sorted keys,
so files are stable.

**Launch-time bootstrap.** `StorageBootstrap` runs in the composition root before any store
reads a file. A pure `StoragePlanner` looks at the files' contents and returns the actions:

| On disk | Actions, in order |
|---|---|
| Damaged or newer-version file | Set it aside as `<name>.unreadable-<UTC timestamp>.json` (never overwritten; the app starts fresh) |
| No current file of a kind (missing, or just set aside) and a kept copy this version can read | Restore the newest readable kept copy. A current file is never replaced, so if the child already started something new, the kept copy stays on disk (a future routine gallery can offer it) |
| v0 routine, no readable dancer | Write `dancer.json` with the old colour as Bau's skin, then rewrite the routine in the current format |
| v0 routine, dancer exists | Rewrite the routine in the current format |
| v1 routine | Rewrite it in the current format (v2 dropped the mirror and count-in switches) |
| Current files | Nothing |

The dancer is written before the routine, so a stop in between is finished by the next
launch; planning again after applying yields nothing (both are tested). `quest.json` (F18) gets the
first two rows like `dancer.json`: set aside when unreadable, and the newest readable kept copy
restored when there is no current one, so a win that was set aside comes back.

**The routine file is written, not read back (F11).** Every edit still autosaves `routine.json`
and the bootstrap still migrates it, but `StudioStore` starts each launch with an empty train,
so the next edit replaces the last session's routine. `JSONRoutineRepository.load()` stays for
the routine gallery (F4).

**Unknown move IDs** are kept as-is and round-tripped (§4.6). A new move is a new value, not a
format change: `"robotDance"` (F13), `"roar"` (F14), `"waddle"` (F15), `"cookieHop"` (F25) and `"gallop"` (F16)
read in this version, and an older one shows them as a "?" card and keeps them.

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
so a later autosave never overwrites it. That covers contents a store can't use. When the file
itself can't be read (an I/O error, or the rename failing), it is logged, and `QuestBook` writes
nothing until it has read the file (I-046): it tries again when the app becomes active and before each
save (`restoreIfNeeded`), then makes the wins from in between again on top of the saved ones.
`dancer.json` has no such retry: the next pick saves over it, and only a choice is lost.

**UI tests keep their own files.** Launched with `-storageFolder <name>`, the app keeps its
files in `Application Support/UITests/<name>/` instead (`StorageDirectory`, chosen once in the
composition root). Each UI test starts empty and never touches a child's routine; relaunching
with the same name finds the files again. A name with anything but letters, digits, `-` and `_`
is ignored, so it can't point outside `Application Support/`.

🟢 **Ownership** (F18): earned progress in `quest.json`, read through `QuestBook`; purchases from StoreKit come later (§5).

## 10. Dependency rules

| Module | May depend on | Must not depend on |
|---|---|---|
| AvatarKit | SwiftUI, Foundation | anything else in the project |
| WorldKit (D16, F22) | SwiftUI, Foundation | anything else in the project, AvatarKit included. BeatBauCore and the app's Audio (`WorldSound`) depend on it; when backdrops are built, the app's Views (`BackdropView`) and Quest's rules (`WorldID`, `WorldLayers`) too (`docs/worlds_plan.md` §6.6) |
| BrandKit (`Tools/BrandKit`, a Mac tool, R5) | AvatarKit's public API, the app's `Theme.swift` by link, SwiftUI, ImageIO; its tests also BeatBauCore (who is a starter) | the rest of the app. Nothing depends on it |
| BeatBauCore (package) | AvatarKit, WorldKit, Foundation, Observation, CoreGraphics, os | the app target, SwiftUI views, AVFoundation, iOS-only APIs (it must build on macOS) |
| … Models (Routine, DancerSelection, QuestProgress) | AvatarKit vocabulary (`MoveID`, `StageCue`, `AvatarID`, `SkinID`) and read-only `AvatarCatalog` lookups; WorldKit's IDs and `SceneCue` (`WorldID`, F22, F21) and read-only `WorldCatalog` lookups | Store |
| … Timing | Foundation, WorldKit's `WorldMusic` (what a performance sounds like); `PerformancePlayer` also Observation and os | everything else |
| … Quest (`Battle`, `RivalScript`, `PhraseLayout`, `AnswerTrain`, `CopyCheck`, `GrooveJudge`, `Stars`; F18; `WorldScript`, `WorldPath`, `StopID`, `BattleGoal`; F21; `Overworld`; F23; `WorldShow`, `ShowVisit`; F24) | Models (`Routine`, `QuestProgress`), `BeatClock`, AvatarKit vocabulary (`MoveID`, `AvatarID`) and read-only `MoveCatalog` lookups, WorldKit's IDs (`WorldID`, `WorldLayers`) | Store, Persistence, `PerformancePlayer`: the rules stay pure values; the battle's store plays them and reports what happened |
| … Persistence | Models, AvatarKit IDs | Store |
| … Stores (`StudioStore`, `DancerStore`, `SplashStore`, `BattleStore`, `WorldMapStore`, `OverworldStore`, `ShowStore`) | Models, Timing protocols, repository protocols, AvatarKit public API (no `AvatarView`), `AvatarOwnership` protocol; `BattleStore` also the Quest rules, `PerformancePlayer` and `QuestBook`; `WorldMapStore` and `OverworldStore` the Quest rules and `QuestBook` (F21, F23); `ShowStore` the Quest rules, `PerformancePlayer` and `QuestBook` (F24) | concrete audio/persistence types, each other |
| … Ownership (`QuestBook`, `AvatarOwnership`, `OwnedAvatars`, `QuestSession`; F18; `PlaceAccess`, `OpenPlaces`; F21) | AvatarKit IDs, Models (`QuestProgress`), the `QuestProgressRepository` protocol, Quest's `RivalScript` (which rival gives which avatar) and `RivalID`, Observation, os; later StoreKit (purchase source only) | Store, Views, concrete persistence |
| App: Audio | BeatBauCore protocols and rules, WorldKit's `WorldSound`, AVFoundation, QuartzCore | Store internals, Views |
| App: Views | BeatBauCore public API, AvatarKit public API | concrete I/O types |
| BeatBauApp | everything (composition root) | — |

## 11. Testing strategy

| Suite | Location | Runs | Covers |
|---|---|---|---|
| **Unit: BeatBauCore** | `Packages/BeatBauCore/Tests/Unit` | `cd Packages/BeatBauCore && swift test` (Mac, no simulator, ~0.1 s) | Routine, BeatClock, PerformancePlayer (playing with or without the count-in, following the music, ending by itself or by an interruption and saying which, a stop that isn't an end, the frame heard now, the world's music handed to the transport), the backdrop's `SceneCue` from the playhead (stopped, count-in, an off-beat; the studio's and the battle's), StudioStore (including clear all and its undo), DancerStore (switching avatar, colour and place, F22; a place kept when switching avatar) and SplashStore (on a test clock) with test doubles, StageCue mapping, what is danced now (`StudioStore+NowDancing`: the lit count, the current and next card, the last beat, on the beat), whether a TV shows the app (`isTVConnected`: on, off, the latest report wins, playback untouched), DancerSelection, file codecs, storage planner, drag state, the tray's columns (`TrayLayout`), long cards (F20: placements snapped to a pair, replaced from the tray, swapped or refused when they don't fit, cleared whole; the saved `placements` with their fallback to `slots`; the cue's count in a long move; the lit pair and the next card after it; a flight onto both counts; the train's wagons and rows, `TrainLayout`, also over fewer counts; battles with long cards: a phrase laid on pairs (`PhraseLayout`), a misaligned long card and the intro's two one-count cards refused, a long card answered, a one-count card where it belongs hinted at its first count, a shorter phrase ending on a whole card, the joy as one long jump, the tray with long cards, Rex's row and the answer train's wagons, Rex's phrases), audio response and warm-up rules, the UI tests' storage folder, the battle's store (F18: the intro, then "Jetzt du!" and the first phrase, the cues for the rival and the child's dancer, the answer and ▶, a wrong answer's hint, the shorter phrase shown at once, the drum on and off the beat and a beat counted once, a reaction waited on the test clock and a cancelled wait, the X resting while "Jetzt du!" shows (after a skip, as the intro ends, at a rematch, a cut-short wait; I-028), a full win, the win saved once the moment the last round is passed and a failed save, interruptions during the rival's and the child's turns, a transport that won't start, the answer wagon lit while the rival shows the phrase), Quest progress and ownership (F18: the best stars never go down, `quest.json` v1 with unknown rivals kept and newer or invalid versions refused, `quest.json` at launch, a win saved once and still counted when saving fails, the starters and the dino after a win, every avatar within reach, `DancerStore` refusing a locked dancer and falling back to the starter at launch), the Quest rules (F18: the answer train, the Copy check, judging drum taps inside and outside the window, twice on a beat, in the count-in and with the touch's own delay, every battle transition with hints, the phrase two counts shorter after two misses and never under two, Groove retries, interruptions and the victory, the stars, the rival scripts and their checks, the rival's colour, the UI tests' quest seed only in a test's own folder and with every champion before the named one (F25), guided and from-memory battles: the intro once per launch (`QuestSession`; seen when it ends or is skipped, not when the battle closes during it), the intro's routines, cards and joy, skipping and replaying it, "Jetzt du!" after it and at a rematch's start (waited on the clock, then the phrase without a count-in), a Copy answer without a count-in and the drum's with one, the rival's cards in view or hidden until a miss, the replay after a miss and on request, the right cards ticked, the guided tray, the drum's demo and dots, the victory dance and the dance it unlocks (`unlockedMove`, none for a rival without a move of its own), the lost counts and cards of a shorter phrase shown during its count-in); the worlds (F21): `WorldScript`, `WorldPath` (worlds and stops in order, the current world and its neighbours, the world a locked dancer opens), `WorldMapStore` (walking on and back), `OpenPlaces` and places in `DancerStore`, the penguin's script; Candy (F25): the gingerbread man's script (its rounds and the 6 beats that pass Groove, a jump in every round, a colour he has, his Cookie Hop filling the victory bar), Candy closed until the penguin is beaten, he locked until beaten; Clouds (F16): the unicorn's script (its rounds, every phrase coming back to its first two moves, core moves only, a colour it has, its Gallop filling the victory bar), Clouds closed until the gingerbread man is beaten and the last world, it locked until beaten; a stop's win playing the world's bar at once without a count-in while the champion stands by, and the finale still counting in to the champion's own dance (I-037); a world whole from the start (D20: every battle to the whole band, a stop waking nothing, the maps showing an open world whole and a closed one asleep); the overworld (F23): `Overworld`'s islands in path order at first launch, after Rex and after every champion, the fog never open and the studio always, an open world whole and a closed one grey, the dancer on the current world, what a tap opens (nothing for a closed world, the fog, a world the path lacks or one held back), the arrival after a new win (none at launch, after a rematch or after the last champion), and `OverworldStore` following the book, holding the arrival back until `show()` and growing the path to it only once; the Show (F24): every world's Show and its checks (no cards, a card twice, the champion's own or an unknown move), its state beside the path (open from the start, passed once danced, closed in a closed world, the path not waiting for it), its visit, `quest.json` with the stop `"show"`, and `ShowStore` (the world's cards on the tray, ▶ from the first card, one bar after the count-in to the whole band, the first dance done recorded once with three stars, nothing recorded on an interruption or a stop, the cards kept, the lit pair of a long card through `TrainBoard`, tapping, dropping and a full train) |
| **Unit: AvatarKit** | `Packages/AvatarKit/Tests` | `cd Packages/AvatarKit && swift test` (Mac, no simulator) | Pose maths, mirroring, Performer cue→pose and fallback (the robot dance; mechanical moves snap and hold; stamps lift on the beat and land early in the off-beat; moves switch sides every beat), the calm limit within a beat and across a side switch, the stomp's foot height and both feet down by the end of its count, arms reaching forward and how a turn shows them, turning the short way, the robot dance turned to the side with its raised hand beside its face, the dino's roar (turned to the side, T-rex arms, a stride with both feet down by the end of its count, falling back to stomp), the penguin's waddle (F15: faces the viewer, straight flippers held down and out, the one on the lifted foot's side flicked out on the beat and both tucked the same off it (I-039), a lean and shift over the standing foot, a foot lifted clear but lower than a stomp's, both feet down and upright on the off-beat, calm into the mirrored next count, flowing, falling back to sway for every other dancer), the penguin's shape (I-038: a stiff flipper shorter than the arm, leaving a bent arm's elbow out and the same paddle however the arm bends, finite when the hand is at the shoulder; I-039: its direction along a straight arm and between the upper arm and the hand of a bent one, turning smoothly through the clap and never flipping between two frames from any keyframe into another; the shoulders inside the body; each leg's top inside the body in every pose that leans or lifts a knee, and the ankles below it) and its flippers' edge darker than its coat, legs that keep their depth, the dino's leg width as it turns and its edge colour darker than the dino in every colour (I-029), the clothes' edge (`Skin.shade`) darker than the clothes for the cat, the dog, the boy and the girl in every colour, also when the boy's second colour is his shorts (I-034), and round the penguin's scarf (F15), a long move keeping one side for both its counts and the next one taking the other side (F20), the long spin turning forward a quarter turn per keyframe and the long jump landing on both feet, the calm limit into a long move's second count, the robot, the dino and the penguin keeping the standard second counts (F20), catalog and avatar rules (each move's length, a special move as long as its fallback, picker order, every look different, shared colours, stable IDs, the owner's badge, the robot's, the dino's and the penguin's motion sets, the waddle's owner, fallback, length and tray), full-body and portrait framing (the dino's fins and bumps, the penguin's bobble and brim), labels from the package catalog (the penguin and the waddle in de and en); the unicorn (F16: its horn higher than any other head and, like its chin, clear of the rim round its portrait, the rainbow's order, an edge darker than its coat, the tail inside the figure's width and swinging up from its root) and its Gallop (both front hooves hanging, off the ground but lower than the jump, a knee as high as a stomp's and the other one on the second count, both feet down on the off-beat, calm, falling back to the jump); the canvas's room past the dancer's space (I-043: the horn in a jump and a hand in a sway stay inside) |
| **Unit: WorldKit** | `Packages/WorldKit/Tests` | `cd Packages/WorldKit && swift test` (Mac, no simulator) | The studio's bar and count-in: length, full scale, the same samples every time, sound on every beat, and the same samples as before the move from BeatBauCore (F22); an unknown world sounding like the studio; `WorldID` as a plain string, unknown worlds kept; the catalog (the studio first, no world twice, unknown worlds), every world's name in de and en; the jungle's bar (length, full scale, the same every time, the pulse on every beat while asleep, each layer adding sound, unlike the studio's), the studio ignoring layers; the jungle's backdrop rules (each part waking with its own layer, the sky's awakeness, the leaves swaying side to side and holding through the off-beat, the volcano puffing on the beat, the flowers bobbing on the off-beat, the fireflies taking turns), colours mixed; every world's bar (F21, `WorldBarTests`, the jungle, Ice and Candy: length, full scale, the same every time, the pulse while asleep, each layer adding sound, unlike the studio's), Ice unlike the jungle, Ice after the jungle in the catalog, Ice's backdrop rules (each part waking with its own layer, the northern lights with the drums, the icebergs rising on the off-beat, the northern lights flaring on the beat, the stars twinkling in turn and holding through the off-beat, the snow drifting side to side); Candy (F25) unlike the jungle and Ice, asleep and with any layer, its pop springing up into its note and in tune, its crunch within full scale, its backdrop rules (`CandySceneTests`: each part with its own layer, the lollipops dipping on the beat and leaning to one side, then the other, the gumdrops hopping one after the other, the sprinkles popping in turn), a cue standing still with Reduce Motion (I-042); Clouds (F16) unlike every other world, its harp in tune and silent at its end, its swish within full scale, its backdrop rules (`CloudsSceneTests`: each part with its own layer, one colour of the rainbow after the other, the sun a step further with each beat, every raindrop glinting once in its turn, the clouds sinking on the beat); every world's bar almost faded at its end, so it repeats without a click |
| **Integration** | `BeatBauTests/Integration` (tag `integration`) | iPhone simulator, before a PR / in CI | JSON repositories and the storage bootstrap (migration, setting aside, restoring) on the real iOS file system, `quest.json` included (F18) |
| **Platform** | `BeatBauTests/Platform` | iPhone simulator, with the integration tests | Reading AVAudioSession notifications (types that only exist on iOS) |
| **UI smoke** | `BeatBauUITests` (XCTest) | iPhone simulator: CI after every merge to `main`, on demand, and before release | tapping cards fills the counts in order, a full train keeps its cards, the wave covers counts 1 and 2 in one wagon and comes off whole (F20) → clear all and bring the cards back → play (runs the whole routine on the audio clock, then stops) → Jetzt du! (counts, offers play again, closes) → choose the dog in blue in the dancer picker → relaunch restores cards, repeat and dancer → the battle (F18): copy Rex's first phrase on the answer train and reach the drum (a UI test can't drum on the audio clock: Groove is unit-tested), a double tap on the X during the intro skips it and stays in the battle (I-028), the dino locked in the picker without a win and its battle opened from there, and with `-questSeed dino` the dino picked and kept after a relaunch without the seed; the worlds (F21): the jungle's map opening only the Copy stop, the Copy stop passed opening the Groove stop, the way to Ice closed at the start, with Rex beaten Ice's island opening Ice and the way back showing the jungle with every step open, the locked penguin opening the jungle before Rex is beaten; Candy (F25): with `-questSeed penguin` its island opening Candy, with the way to Clouds closed, and the locked gingerbread man opening Candy from the picker; Clouds (F16): with `-questSeed gingerbread` its island opening Clouds, with no world after it, and the locked unicorn opening Clouds from the picker; the jungle picked as the place and kept after a relaunch (F22); the overworld (F23): the jungle open with the dancer on it and Ice and the fog closed at launch, with `-questSeed dino` Ice open and the jungle's star, home from the studio; the Show (F24): open from the start beside the closed Groove stop, a dance danced there to its end ticking its stone without opening a stop, its dancer picker without places. The studio's tests open it from its island (one shared helper, `launchApp`); the maps' tests start on the overworld and open a world from its island. Real audio; each test has its own storage folder (§9) and waits until the splash is gone (an island can be tapped) before it starts (I-023) |
| Device | `docs/device-check.md` | per release | sync, latency per output, drag feel, interruptions |
| **CI** | `.github/workflows/ci.yml` | every pull request and push to `main` | Job `changes` (Linux): a pull request that changes only docs (Markdown files, `docs/`, `issues/`) skips the Mac job; pushes to `main` and runs on demand always run it. Job `mac`: **one** `xcode-27` machine (Xcode 27.2, iPhone 18 Pro / iOS 27.2) runs stages 1 to 3 as steps, in order. Stage 1: the CI scripts (`unittest`) and the three packages with `swift test`, no simulator. Stage 2: the app's tests on the simulator, **only after all unit steps passed**. Stage 3: the UI smoke tests on the same simulator, on pushes to `main` and on demand only, not on pull requests. Stages 2 and 3 share one simulator, booted once before stage 2 in a step of its own (`.github/scripts/find_simulator.py` finds it), with no parallel clones, and a failed run prints each failed test's message and timed steps in the log (`.github/scripts/print_test_failures.py`). `passed` (Linux): one check, **CI passed**, green when every job passed or was skipped on purpose; required on `main` (R10). `retry-no-mac.yml` (Linux, from `main` only): a job GitHub found no machine for is re-run once, on this repository's own branches, if no newer run of the branch exists. One run at a time per pull request and one on `main`: a new push to a pull request cancels its older run; on `main` a started run always finishes and only the newest waiting merge runs next |
| **BrandKit** (R5) | `Tools/BrandKit/Tests` (`Unit`, `Integration`) | `cd Tools/BrandKit && swift test` by hand, on the Mac, before the pictures change; not in CI | Unit: sizes and alpha as the stores ask, the name, faces and wheels in place in every banner, the letters. Integration: every picture drawn in its exact size and none twice, the theme's colour kept, the file names the asset catalog expects, only starters in the wagons, the launch colour equal to the theme's, saving and its failure |

**Where a new test goes:** pure logic → the package's `Tests/Unit` (runs on the Mac). Only a
test that needs the iOS file system, an iOS-only API or the running app goes into
`BeatBauTests` (simulator). Keep the simulator suite small; it needs scarce Xcode 27 machines.

Rules: Swift Testing, AAA, one behavior per test, `test_<method>_<condition>_<outcome>`,
stubs for input and mocks for side effects, never mock value types.

Drawings have no unit tests beyond their pure parts (framing, catalog rules). Look at them in
the Xcode previews of `AvatarView.swift` (every avatar dancing, every portrait) and on the device.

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
| 2026-12-07 | Sharing is after the first release; imports become editable copies (no read-only mode) | 🟢 Accepted |
| 2026-12-07 | AV-2 and A built together: one launch-time migration serves both | 🟢 Built |
| 2026-12-07 | `DancerStore` separate from `StudioStore` | 🟢 Built (AV-2) |
| 2026-12-07 | Versioned save files; old formats migrated and unreadable files set aside once, at launch, by a pure planner | 🟢 Built (A) |
| 2026-12-07 | Ownership store and avatar picker wait for the second avatar | Picker built 2026-12-08; ownership built 2026-12-10 with the first earned avatar, the dino (F18) |
| 2026-12-07 | CI on GitHub Actions: `xcode-27` runner pinned to Xcode 27.2, read-only token, actions pinned to commits, runs on every pull request and on `main` | 🟢 Built |
| 2026-12-07 | Controls simplified to repeat + play: count-in always on, no mirror switch (sides become move cards); routine format v2 | 🟢 Built |
| 2026-12-07 | Platform-neutral app code moved into the BeatBauCore package; unit tests run on a plain Mac, only integration and iOS-only tests on the simulator; CI runs unit first, simulator after | 🟢 Built |
| 2026-12-08 | Unit CI stage on `xcode-27`, not `macos-26`: Xcode 26's SwiftPM doesn't compile String Catalogs, so AvatarKit's label tests failed; same toolchain as local now | 🟢 Built |
| 2026-12-08 | UI smoke tests (R6) with real audio and a storage folder per test (`-storageFolder`); in CI after integration on `main` and on demand, not on pull requests, to spare the scarce simulator machines | 🟢 Built |
| 2026-12-08 | Avatars differ by figure, not only colour: a boy and a girl (hair, clothes) next to Bau, on the shared skeleton with the shared moves; Bau stays the starter, so a new child's dancer has no gender | 🟢 Built (F6) |
| 2026-12-08 | A skin is two colours (main, second) whose place the figure decides; skin tone and hair belong to the figure | 🟢 Built (F6) |
| 2026-12-08 | Every avatar offers the same colours in the same order, so the colour stays when switching dancer | 🟢 Built (F6) |
| 2026-12-08 | All shipped avatars are starter avatars; no ownership store until the first avatar to earn or buy | Superseded 2026-12-10: the dino is earned (F18) |
| 2026-12-08 | Dancer picker: a sheet opened from the dancer's face on the stage; the colour swatches moved into it | 🟢 Built (F6) |
| 2026-12-08 | The dog stands up to dance on the same skeleton (a new figure), not a four-legged rig, so it dances every core move | 🟢 Built (F6) |
| 2026-12-08 | The dog's fur stays the same; its colours are a T-shirt and a neckerchief, so it offers the shared colours like everyone else | 🟢 Built (F6) |
| 2026-12-08 | "Clear all": one tap empties the train and the button turns into an undo that lasts until the next change (in memory only); no confirmation, since children can't read one | 🟢 Built (F7) |
| 2026-12-08 | The cat stands up to dance on the same skeleton, like the dog; black and white fur that stays, a dress and a bow in the chosen colours | 🟢 Built (F6) |
| 2026-12-08 | Six shared colours: `leaf`, `grape` and `pebble` (green, purple, grey) join `sunny`, `berry`, `ocean`, in that order, for every avatar | 🟢 Built (F6) |
| 2026-12-08 | The dancer picker scrolls sideways (avatars and colours) instead of shrinking cards, so the catalog can grow | 🟢 Built (F6) |
| 2026-12-08 | Picker feedback: 72 pt swatches; a hop, a pop and a selection haptic on pick, off with Reduce Motion; no sound for now | 🟢 Built (F6) |
| 2026-12-08 | The same selection haptic when a move card is picked in the tray (liked on the 17 Pro) | 🟢 Built (F6); since F8 it ticks when a tap adds a card |
| 2026-12-08 | The train and the tray look like different things, not one grid with a divider: wagons with wheels on a track (cards ride flat; empty wagons dashed) and a warm shelf of raised cards (I-015) | 🟢 Built |
| 2026-12-08 | "Tap fills, drag places" (F8): a tray tap adds the card to the first empty count; the picked-card mode (tap a card, then tap counts) is gone; a full train shakes and keeps its cards | 🟢 Built (F8) |
| 2026-12-09 | A launch splash (F10): Bau and the name for at least 3 s, a SwiftUI view over the studio (the system launch screen can't be held); the wait is on an injected clock, not `asyncAfter` | 🟢 Built (F10) |
| 2026-12-09 | Every launch starts with an empty train; the last session's routine is not restored and the first edit saves over it (F11). The dancer is still restored | 🟢 Built (F11) |
| 2026-12-09 | Docs-only pull requests skip the Mac stages: a Linux job compares the pull request's merge commit with its base. Pushes to `main` always run everything, because a merge cancels the run of the merge before it. One summing-up check, **CI passed**, is the one to require: a skipped matrix job doesn't report under its per-package names (R10) | 🟢 Built (R10) |
| 2026-12-08 | TV casting (F9, after the alpha) uses AirPlay only, as a second stage-only window scene on the external display; no Chromecast, since its SDK is third-party code (D10) | 🟡 Proposed |
| 2026-12-09 | The robot (F12) stands on the same skeleton and dances the standard moves; its metal and screen face stay, its body, chest heart and antenna bulb take the chosen colours. Its head is a cylinder, so it keeps its outline as it turns | 🟢 Built (F12) |
| 2026-12-09 | One-sided moves switch sides every count (F1): `Performer` mirrors a move on odd beats, from the cue's beat; no cue or app change. No left/right cards for now (the tray has no room; children of 6–8 often don't know left from right). Replaces the 2026-12-07 plan to make sides into cards | 🟢 Built (F1) |
| 2026-12-09 | The robot dances turned to the side (F13): a limb can swing forward (`Limb.forward`) and a turn shows the reach; turns take the short way, half a turn forward; mirroring keeps the facing. 60°, not side on, so the screen face stays in view | 🟢 Built (F13) |
| 2026-12-09 | The first special move (F13): the robot dance, falling back to shake. Mechanical moves snap into each keyframe in half the half-beat and hold, at an even speed; the owner's badge shows on special cards in the train while another avatar dances; a narrow tray takes a fifth column for a dancer's own card instead of a third row | 🟢 Built (F13) |
| 2026-12-09 | On `main` a started CI run always finishes; merges that come meanwhile wait, and GitHub keeps only the newest waiting run. Before, every merge cancelled the run before it, so a stream of merges cancelled every run: on 2026-12-09 seven runs on `main` started and none finished, and a cancelled UI run kept its machine about 5 more minutes. Pull requests still cancel their older runs (R10) | 🟢 Built (R10) |
| 2026-12-09 | One `xcode-27` machine per CI run: unit, integration and UI smoke are steps of one job, not three jobs on three machines. GitHub's Xcode 27 pool often runs dry, and a job that gets no machine within 15 minutes is cancelled ("not acquired by Runner of type hosted"): from 2026-12-07 to 12-09, 11 of 139 requests ended like that, all between 14:30 and 21:30 UTC, while at most one of our machines was busy, so it is GitHub's capacity, not our account's limit. One request per run instead of three or four, and one machine start. A failed unit step still stops the run before the simulator. A Linux workflow (`retry-no-mac.yml`) re-runs a job that got no machine once (R10) | 🟢 Built (R10) |
| 2026-12-10 | Dance-Off Quest (D13): goals and progress replace "no scores, no levels, no failure", but never a failure screen; earning judges memory and the beat, never the child's body or taste. The slice (F18) adds a battle screen with its own store, shares playback with the studio through a `PerformancePlayer` extracted from `StudioStore`, builds ownership's earned source (the dino, F14, locked until beaten) and a new `quest.json`. Rival reactions are state-triggered SwiftUI animations between phrases, so the one-clock rule is untouched. Plan: `docs/quest_plan.md` §3.2 | 🟡 Decided, not built |
| 2026-12-10 | The TV (D14): AirPlay first, as F9 in the alpha. With Screen Mirroring on, the TV shows a stage of its own through iOS 27's scene accessory (`sceneAccessory` with `ExternalNonInteractiveAccessory`), registered on each screen so the TV follows the one the child is on. Since the iOS 27 SDK the system no longer offers the external-display scene by itself, so this replaces the 2026-12-08 plan of a second window scene. iOS 17–26 keep plain mirroring. The TV stage draws the same playhead moved ahead by the TV picture's delay, a constant from measurement, not a second clock. The native Apple TV app (F17) comes after the alpha; its research and plan are in `docs/apple-tv.md`, and it goes ahead only if F9's evaluation on real TVs goes well | 🟢 Built (F9: the TV pictures, seen on an Apple TV with an iPhone on iOS 27.2.1, and the TV button, 2026-12-10); the lead waits for the measurement on real TVs (`docs/ROADMAP.md` §3.2) |
| 2026-12-10 | The dino (F14), the seventh avatar and the first Quest rival: a cute baby dino on the shared skeleton, its scales and fins in the chosen colours. Its big, chubby body covers the tops of its legs, so they look short without per-avatar skeleton proportions. Its legs and feet are drawn without the turn's squash, wider side on; its arms and tail have a thin darker edge so they show against the same-coloured body; its hands have little claws | 🟢 Built (F14) |
| 2026-12-10 | The second special move (F14): the roar, falling back to stomp. Turned 60° like the robot dance, T-rex arms forward, a stomping stride with the legs swung forward; no lean, because a mirrored lean would tip it backwards every other count. A leg swung forward now keeps its depth under the hip (I-025) | 🟢 Built (F14) |
| 2026-12-10 | Ownership built for its earned source (F18, step 3): `OwnedAvatars` is the six starters plus each rival's reward once beaten, read from one shared `QuestBook`; the dino is locked until Rex is beaten, a saved dancer the child doesn't own falls back to the starter at launch, and `AvatarOwnership` has only `owns(avatar)` until a skin is earned or bought. Progress is `quest.json` v1, in the launch bootstrap like `dancer.json`. Built before Gate A at the owner's request | 🟢 Built |
| 2026-12-10 | The battle's store (F18, step 4): `BattleStore` drives `Battle` with its own `PerformancePlayer` on the shared transport; the rounds flow by themselves, but nothing else starts by itself (▶ for the answer, and to see the rival again after an interruption); reactions wait on an injected `Clock` run by the view; the win is saved the moment the last round is passed, once per battle. Built before Gate A at the owner's request | 🟢 Built |
| 2026-12-10 | The battle's screens (F18, step 5): a full-screen cover opened from the rival's face on the stage (bottom left; the TV button kept bottom right) or a locked dancer in the picker; one `AudioTransport` shared with the studio, which stops first; the drum fires on touch-down; reactions are state-triggered keyframe animations with a sign that stays under Reduce Motion; the answer train reuses the studio's wagons (`WagonSlot`); its own TV picture (`TVBattleView`); `-questSeed` for UI tests. Built before Gate A at the owner's request | 🟢 Built |
| 2026-12-11 | Guided battles after the first play-test (F18): the how-to-play intro replaces the rival's show-off; the rival's own move is the prize (its victory dance), never a phrase; the rival's cards stay in view in the first battle and come back after a miss in rematches; a Copy miss always replays the phrase; 👁 and ? on the child's turn, the X skips the intro; right cards ticked; the Groove demo with beat dots; a small first tray; the locked avatar greyscale | 🟢 Built |
| 2026-12-11 | 👁's replay skips the count-in (the child asked, so the rival starts at once; the replay after a miss keeps it); the wobble's "try again" arrow removed: in a white circle it looked like a button that did nothing, and the orange hint and the replay already say it; the amazed star is a plain star with no circle (owner's play-test) | 🟢 Built |
| 2026-12-11 | A stamp finishes in its own count (I-027): the stomp and the roar lift a foot on the beat and stamp it down early in the off-beat (`MotionStyle.stamp`, `Performer.stampDivisor`), so they read next to any move. Rejected: looking ahead to the next count's move to lift the foot before the beat (the stamp would stay exactly on the beat, but the cue would carry the next move, every caller would change, and a jump into a stomp would land on one foot) | 🟢 Built |
| 2026-12-11 | "Jetzt du!" after the how-to-play intro and at a rematch's start (`Battle.Phase.ready`, waited on the injected clock like a reaction), then the rival's first phrase at once; the child's Copy answer starts at once too. The count-in stays only where it gets someone ready: the drum's turn, the rival's later phrases and the replay after a miss (owner's play-test) | 🟢 Built |
| 2026-12-11 | A phrase that gets shorter after two misses shows it while the rival counts in: the lost wagons (with the child's cards) and the rival's lost cards puff away in sparkles, and a magic wand twinkles over the rival. The battle keeps the lost answer cards (`droppedAnswer`) until the shorter phrase is danced; the screens show them only before the rival's first danced count (owner's play-test) | 🟢 Built |
| 2026-12-11 | The how-to-play intro once per app launch, not only until the rival is beaten (owner's play-test: after the win it was gone for good). `QuestSession`, made once in the composition root and never saved, remembers the rivals whose intro ended or was skipped; `Battle(showsIntro:)` decides the opening apart from the guidance. Rejected: every battle (too much for a child who just saw it) and saving it in `quest.json` (it would be gone for good again) | 🟢 Built |
| 2026-12-11 | The battle's X rests while "Jetzt du!" shows (I-028): it skips the intro, then closes the battle, and a quick second tap did both. `BattleStore.isCloseEnabled` is false in `Battle.Phase.ready`, and the view dims and disables the X; from the phase, so no timer, and a tap as the intro ends is caught too. The cost: a battle that opens with "Jetzt du!" can't be closed for those 2 seconds. Rejected: ignoring taps for half a second after the skip (a second time source, and it misses the tap as the intro ends) | 🟢 Built |
| 2026-12-15 | Spin and jump are long cards (F20), and battles hold long cards. A long move's second count can have keyframes of its own (`MotionSet.secondCounts`; the robot and the dino keep them through `MotionSet.adding(_:)`): the spin turns once over two counts, a quarter turn per keyframe; the jump lands with a "ta-da" on its second count. A rival's phrase is written as cards and laid on the bar by `PhraseLayout` (pure), long cards on pairs; `RivalScriptError.longMove` became `.misaligned`, plus `.introNeedsShortMoves`; the tray offers long cards; a shorter phrase ends on a whole card. Rex's rounds 2 and 3 rewritten with fewer cards (owner's choice). Rejected: writing phrases count by count with a long card twice (unreadable data, and two jumps would look like one) | 🟢 Built |
| 2026-12-14 | Clothes get the dino's thin darker edge (I-034): the dress, the T-shirt and the sleeves of the cat, the dog, the boy and the girl, so the sleeves stand out from the clothes. The edge is a darker shade of the clothes (the owner's choice, like the dino's), `Skin.shade`: the shared second colour, kept when a skin swaps its second colour (the boy's shorts). `Sketch.edgeWidth` is now the one edge width, the dino's too; `Garment.drawDress`, `drawTShirt` and `sleeve(…edge:)` draw each piece wider in the edge colour first. Not the arms or paws (tried on the cat and the dog, the owner preferred the clothes alone), the boy's shorts or any head | 🟢 Built |
| 2026-12-11 | The dino's body and legs get the thin darker edge its arms and tail already had (I-029), in the skin's second colour (`DinoDrawing.edgeColor(of:)`, one for every part), so the body stands out from the legs and the legs from each other. Not the head or the feet (the owner's choice): the fins and bumps already frame the head, and the feet cover the legs' edges | 🟢 Built |
| 2026-12-14 | The CI job boots one simulator in a step of its own and runs the integration and the UI tests on it by its id, with no parallel clones. Before, the integration tests ran on a clone and the UI tests started the real device cold: 4 to 7 minutes from that step's start to its first test, and on 2026-12-10 twice longer than XCTest waits (an app launch timed out after 5 minutes; the test runner never connected within 10). A slow boot now fails as a boot, with its own limit (R10) | 🟢 Built (R10) |
| 2026-12-14 | Two-beat moves (F20, D15), the wave first: a long move is one card over a fixed pair of counts (1–2, 3–4, 5–6, 7–8). `MoveInfo.length` says which moves are long (the wave and the shake, and the robot dance as the shake is its fallback: a special move is as long as its fallback). `Routine` stores placements (move, first count, length), validated in one place, and derives the eight counts (`slots`) for `CopyCheck`, `AnswerTrain`, the cue and the TV. A drop snaps to the pair under the finger; from the tray it replaces the cards there, from the train it swaps them into the counts it left, and when they don't fit nothing moves (`RoutineError.doesNotFit`). `routine.json` stays v2: `placements` is an optional field (§9), and `slots` is still written, so an older build reads a long card on both counts and loses nothing; placements that are invalid or disagree with `slots` fall back to `slots`. `DanceBeat.countInMove` and `moveLength` keep a long move on one side for both its counts, its keyframes once per beat, and the next long move takes the other side (`moveNumber`), so waves in a row swap hands as before (owner's choice, 2026-12-14; built at first with every long wave on the authored hand). The train draws a long wagon over two grid columns (`TrainLayout`). Battles leave long moves out until a phrase can hold one. Rejected: the same card on two counts (a tap that adds two cards confuses children, and existing routines would change meaning), a whole-routine "slow" switch (slows every move and changes the music's bar), and a `routine.json` v3 (an optional field needs no new version) | 🟢 Built (F20) |
| 2026-12-16 | Worlds (D16): a third local package, **WorldKit**, beside AvatarKit and independent of it, owns how a world looks and sounds (world IDs, backdrops moved by a `SceneCue` from the same playhead, world sounds with `SoundSynth` moved in as the studio's); the rules (the worlds' order, stops, champions, progress) stay in BeatBauCore. A champion is locked until beaten, then joins the crew; worlds open in order; `quest.json` and `dancer.json` gain optional fields, no new version (`docs/worlds_plan.md`) | 🟡 Proposed |
| 2026-12-16 | After a win the victory panel shows the stars, the dance the win unlocks (shown, not a button) and one ✓ that finishes the battle (the won dancer becomes the child's); no rematch button there, and the child's dancer steps off so the rival dances alone (I-036, the owner's play-test). A rematch is a new battle from the rival's face on the stage | 🟢 Built |
| 2026-12-18 | The penguin (F15), the eighth avatar and Ice's champion (D16): Bau's round body as an egg on the shared skeleton, covering the tops of its legs like the dino's, flippers drawn as one tapering outline along both arm segments with a thin darker edge. It stays black and white; the chosen colours are a knitted bobble hat and a scarf (the owner's choice; rejected: the coat in the skin's colours like the dino, which reads as a chick in yellow). Its face is cut off at the head's edge like the robot's screen; the beak sticks out side on | 🟢 Built (F15); body, legs and flippers reshaped by I-038 |
| 2026-12-18 | The third special move (F15): the waddle, falling back to sway, one count and flowing like it. Seen from the front, not turned like the robot dance and the roar, so the lean, the shift and the lifted foot read (ROADMAP §3.3); stiff flippers, the body leaning 12° over the standing foot, the other foot half a stomp's height up, both feet down and upright on the off-beat | 🟢 Built (F15); livelier since I-039 |
| 2026-12-18 | The penguin is a starter (`OwnedAvatars.starters`) until F21 makes it Ice's champion, locked until beaten, as the dino was everyone's before F18 (the owner's call): every avatar stays a starter or some rival's reward | 🟢 Built (F15) |
| 2026-12-18 | The worlds' rules in BeatBauCore (F21): a world is data (`WorldScript`, its champion and its stops), the walk through the worlds is pure (`WorldPath`, from `QuestProgress`), and a battle knows what it is for (`BattleGoal`: a stop wakes one layer, the finale wins the champion and wakes everything). Stops are saved in `quest.json`'s optional `worlds` field, no new version. A world's map (`WorldMapStore`, `WorldMapView`) is opened from the champion's face on the stage, and opens each step's battle over itself. "Meet the champion" is the first stop's how-to-play intro, not a stop of its own (the owner's go-ahead, 2026-12-18) | 🟢 Built for the jungle and Ice |
| 2026-12-19 | Ice, the second world (F21): the penguin is its champion, locked until beaten, so the starters are six again and every avatar is a starter or a champion's reward. Its look and sound live in WorldKit like the jungle's; its script leans on long cards (Ice is slow, D16). The stage's face follows the child (the first world whose champion isn't beaten); each map leads on to the next world once its champion is beaten, and back; a locked dancer whose world is closed opens the world on the way. A world's place in the studio opens with the world (`PlaceAccess`, injected like `AvatarOwnership`). The penguin has no name of its own: VoiceOver calls it "the penguin" (the owner's call, 2026-12-19), with words per champion because German possessives differ (`ChampionLabels`) | 🟢 Built |
| 2026-12-19 | A stop's win is the world waking, not the champion joining (I-037, the owner's play-test of Ice): after a stop nothing counts in and the champion doesn't dance; the woken world plays one bar at once while the champion stands by as the host, and VoiceOver says the world wakes up (`ChampionLabels.woke`). Only the finale counts in to the champion's own dance. Rejected: the champion clapping along after a stop, which read as the champion won | 🟢 Built |
| 2026-12-19 | The penguin is reshaped so it reads as a penguin, not a person in a costume (I-038, the owner's look at F15): one bowling-pin body with no shoulders, as wide as the head under the scarf and widest low down, covering the hips and most of the legs; short orange legs drawn straight from inside the body to the ankle, with no knee; stiff flippers, one paddle each from the shoulder towards the hand, shorter than an arm and never bending at the elbow. Drawing only: the shared skeleton and every move, the waddle included, stay. Chosen from three drawn proposals (the owner's choice); rejected: a body down to the ground with no legs (a lifted foot floats free of the body), and the same with a rounder body and shorter flippers | 🟢 Built (I-038) |
| 2026-12-19 | The penguin's flippers lean on the upper arm, and its waddle flicks a flipper out (I-039, the owner's look at I-038). Pointing from the shoulder at the hand, a flipper flipped round in one frame whenever the hand passed the shoulder, which the clap does by design (I-018), so a sway into a clap looked chopped. Now it points along the upper arm turned towards the hand, the upper arm counting one and a half times as much: it can't flip, and from any keyframe into another it turns at most about 32° between two frames at 60 frames a second (it flipped 180°). Chosen from two drawn strengths; rejected: the upper arm counting twice (calmer but stiffer). The waddle, more of a penguin dance (the owner's choice of three drawn proposals): on each step the flipper on the lifted foot's side flicks out, short of level; rejected: a two-footed hop to the side (closest to the jump card) and patting the belly (hardest to read at a glance). The move's ID, card and fallback stay | 🟢 Built (I-039) |
| 2026-12-19 | The overworld (D17): the app opens on a map of islands, the studio (home), every world in order and one foggy island, instead of the studio. A new `OverworldStore` in BeatBauCore (the islands' states from the quest progress, the world the child is in; it reads `QuestBook` and knows no other store) and an overworld screen as the composition root's first screen; the studio and each world's map open from it, and the champion's face on the stage becomes a home button (`docs/worlds_plan.md` §11) | 🟢 Built (F23, 2026-12-20) |
| 2026-12-20 | The overworld built (F23) as the app's root: the splash fades into it, and the studio and each world's map open from it as full-screen covers. Rejected: the overworld as a cover over today's studio (less rewiring, but the splash lives in the studio's container, so the cover would hide the splash and slide up after it, flashing the studio first). The audio warm-up and the TV registration that tells `StudioStore` when a TV comes and goes moved from the studio to the overworld, which stays under every other screen; the studio stops when the child goes home. The stage's champion face became the home button; the champions' stars moved to the islands (and stay on the map's stones). The path grows to the next island once after a new champion's win: `OverworldStore` remembers the champions beaten when the overworld last showed, for one launch only, so nothing new is saved and a relaunch shows the islands as they are. A locked dancer in the picker still opens its world's map from the studio | 🟢 Built |
| 2026-12-20 | A world is whole from the start (D20, the owner, on seeing the jungle grey at its Copy stop and on its practice field): an open world plays its whole band and shows its whole backdrop at every stop, in its Show and in the finale; stops and the Show earn ticks and stars, and nothing wakes. It replaces F21's waking world (a world asleep, grey with only its kick drum, each stop waking a layer). The wake-up plumbing goes: `WorldStop.wakes`, `BattleGoal.stop`'s layer, `WorldBattle.layers`, `BattleStore`'s start and won layers; `WorldPath.layers(of:progress:)` stays only for how a world looks on the maps, whole once open and asleep (grey and still) before, its calm lock (D16). WorldKit keeps its layers, unchanged. A stop's win still plays one bar at once while the champion stands by (I-037); VoiceOver says "Geschafft!" instead of the world waking. Rejected: a living start with extras to win (colour, drums and bass from the start; the melody and sparkle still earned) | 🟢 Built (D20, on `feature/f24_show_level`) |
| 2026-12-20 | The Show built (F24) as a level of its own beside a world's path, not a battle round: a pure `WorldShow` in the world's script, its state and visit from `WorldPath`, and a `ShowStore` with its own train and `PerformancePlayer`. The child's own dancer dances it, a dancer still to be won staying locked; it is never judged (▶ from the first card), the first dance done records the stop `"show"`, and the finale doesn't wait for it (the owner: "a separate step, like a practice field"). The studio's train, tray, drag and TV strip work over a `TrainBoard` protocol that `StudioStore` and `ShowStore` both conform to, so the lit counts and drop targets live once in its extension. Rejected: a third `BattleRound` kind (most of the battle's state machine wouldn't apply, and `BattleStore` would grow past its size), the champion dancing the child's dance (the owner chose the child's dancer), and the dance-off waiting for the Show (the first plan) | 🟢 Built (F24, on `feature/f24_show_level`) |
| 2026-12-24 | The app icon and store graphics are drawn by a script (R5), `Tools/BrandKit`, from AvatarKit's dancers and the app's `Theme.swift`, not painted by hand: they stay true to the app and are redrawn with one command. A package of its own outside `Packages/`, because the app must not link it. Rejected: a script in another language (it would copy the dancers' drawings) and a hidden screen in the app (it would ship) | 🟢 Built (R5) |
| 2026-12-24 | The gingerbread man (F25, D21), the ninth avatar, to be Candy's champion: a biscuit drawn as one piece on the shared skeleton, brown in every colour, his bow tie and buttons in the chosen one. His Cookie Hop falls back to the jump, so it is a long card (a stand-in lasts as long, F20); its second count tips the other way, so `MotionSet.adding` takes second counts too. The legs turn with the lean in the pose rather than the rig learning to tilt a whole figure: one move needs it. Rejected: hopping from foot to foot with a lifted knee, as first planned (too close to the waddle and the stomp); one side for both counts, like the wave (tipping to and fro is the move) | 🟢 Built (F25, step 1) |
| 2026-12-24 | The gingerbread man looks baked and cut with a cutter (F25): toasted crust, golden middle, spice, piped icing, limbs that widen into round ends. The crust is flat rings drawn smaller and smaller, as every figure is flat colour; a blur would need an offscreen filter on every frame. Chosen by the owner from four drawn versions (2). Rejected: (1) the same colours on the first, slimmer shape; (3) an icing line all round, busy where an arm crosses the body; (4) a bite out of his head, which a small child may find sad | 🟢 Built (F25, step 1) |
| 2026-12-24 | Candy, the third world (F25, D21), by the recipe of Ice: a backdrop and a sound in WorldKit, a champion and two stops as data in BeatBauCore, words for VoiceOver; no new kind of stop (Fix-it stays a candidate). The gingerbread man is locked until beaten, so the starters are six again. Bubbly pops carry the tune, not a xylophone, which would sound like the marimba and the glockenspiel. A little harder than Ice: 6 of 8 beats pass Groove. The third world made the notes' pattern code worth sharing (`Pattern`); the jungle's and Ice's bars keep the same samples | 🟢 Built (F25) |
| 2026-12-24 | The dots of a map's path have a soft shadow (F25), so the white path shows on a pale ground too, like Candy's cream stripes, in every world. Rejected: darker stripes on Candy's hills, which would lose the look of candy and only help this one map | 🟢 Built (F25) |
| 2026-12-24 | The unicorn (F16, D23), the tenth avatar and Clouds' champion, and its Gallop, a long card that falls back to the jump, its second count the first one mirrored. The owner chose a rainbow mane that stays, a bigger horn and the prance. Rejected: a mane in the chosen colour (a pony, and Clouds is the rainbow's world); a long leap with the legs split (kept for a later dancer) | 🟢 Built (F16, step 1) |
| 2026-12-24 | A dancer's canvas reaches past its space, above and at both sides (`FigureLayout.bleed`, I-043), so nothing a dancer lifts is cut off, whatever its shape. Rejected: a smaller dancer, which would shrink everyone everywhere for the top of a jump; a lower jump | 🟢 Built (F16, step 1) |
| 2026-12-24 | Clouds, the fourth world (F16, D23), by the recipe of Candy, with no new kind of stop. Its phrases are the longest (6 and 8 counts), and each comes back to its first two moves. 5 of 8 beats pass Groove, not the 6 of the worlds plan: the drum doesn't get easier for a child who misses (I-030). Its harp is a voice of its own with few overtones, so a bar is still ready in a moment | 🟢 Built (F16, step 2) |
