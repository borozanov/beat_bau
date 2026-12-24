# BeatBau — Worlds: the Quest's map, its champions, backdrops and world sounds

> Plan, 2026-12-16. **2026-12-24 (D23): Clouds, the fourth world, is built (F16), also before the
> public TestFlight, with the unicorn.** **2026-12-24 (D21): Candy, the third world, is built (F25), before the public
> TestFlight: first the gingerbread man, then his world.** **2026-12-20 (D20): a world is whole from the start, and nothing wakes (§2).**
> **2026-12-19 (D17): an overworld of islands becomes the first screen, and every
> world ends in the dance-off and has a Show level; Gate B is dropped (D18): §11.** **Status: designed; the owner's decisions in §1 were taken on 2026-12-16
> (D16 in `docs/ROADMAP.md`). Phase 1 (F22) is built and merged (#54); phase 2 (F21) is built on `feature/f21_worlds`: the jungle as world 1 and Ice as world 2, their maps, their Copy and Groove stops and finales, the way from one world to the next; F15, the penguin, merged in #57. "Meet Rex" is part of the first stop's how-to-play intro, not a stop of its own, and Rex's face on the stage opens the map (the owner's go-ahead, 2026-12-18).** Both phases go ahead now, before Gate B, which
> moves later (the owner's call, 2026-12-16): first WorldKit and places (F22), then the worlds
> themselves (F21). The public TestFlight (R8) waits for them, so families play the worlds (Gate B,
> which was to be judged with them, is dropped: D18). The alpha holds the first two worlds, the jungle and Ice, so F21,
> F22 and F15 (the penguin, Ice's champion) are in it.
> It continues `docs/quest_plan.md`, whose Gate B (§3.9) names "five worlds, the map" as the
> next plan, and builds on the Quest slice (F18): Rex's battle becomes the first world's finale.
> Code paths refer to `main` as of `f07923b`.

## Summary

| What | IDs | Size | When |
|---|---|---|---|
| **Decisions:** the champion is locked, then joins the crew; worlds open in order; the robot postponed; worlds get a Swift package of their own | D16 | — | **done** 2026-12-16 |
| **Phase 1: WorldKit and places.** A new package next to AvatarKit for how a world looks and sounds; the studio can dance in a place (a backdrop and its world sound); the jungle is the first place | F22 | M (2–3 weeks) | **Now** |
| **Phase 2: worlds.** The map, worlds that open in order, stops that wake a world up, Rex's battle as the jungle's finale, progress kept in `quest.json`; then Ice, the second world, with the penguin built in parallel | F21, F15 | L (6–8 weeks, the penguin alongside) | After phase 1, **before Gate B**; the public TestFlight waits for it (§1) |
| **Phase 2b: the overworld and the Show level.** The app opens on a map of islands; every world gets a Show level (D17, §11) | F23, F24 | M each (2–3 weeks) | After phase 2, **before the public TestFlight** (R8 waits for both: F23 by D17, F24 by D19) |
| **Phase 3: more worlds and stops.** Candy (gingerbread man, F25: **built** 2026-12-24, moved into the alpha by D21), Clouds (unicorn, F16: **built** 2026-12-24, moved into the alpha by D23), one at a time; Fix-it stops | F25, F16, new IDs | about 2–3 weeks per world | After the alpha, but for Candy and Clouds |
| **Phase 4: the Big Stage,** and Space once the robot is decided | new IDs | M | Last |

Five worlds take about 4–5 months, as `docs/pivot_strategy.md` estimated for Quest v1.

---

## 1. Decisions (2026-12-16)

| # | Decision | Options | Decided |
|---|---|---|---|
| **Unlock** | How a world's character becomes the child's | **Locked until beaten**, then it joins the crew / a hybrid (starters free, no padlock anywhere, a parents' switch that opens every dancer) / every dancer free, worlds give move cards and places | **Locked until beaten in its world's finale; then it joins the dance team** (the crew): its dancer in the picker, its move card in the tray. As the dino works today (F18). The positioning research (2026-12-12) advised against locks for young children; this was weighed and decided against. The lock stays calm, as today: a greyscale silhouette with the champion's face, no padlock, no price, no nudge |
| **Boss** | Is the character the world's boss, or is there a separate boss? | The champion is the boss / a boss of its own per world | **The champion is the boss:** the world's best dancer, who hosts its stops and dances the finale. One new figure per world, and the battle is reused as built |
| **Order** | Which worlds a child can enter | All open / in order | **In order:** a world opens when the previous world's champion is beaten. The first world is always open |
| **Robot** | The robot as the space world's champion (and so locked), or still a starter | Locked in Space / starter, Space gets another champion | **Postponed.** The robot stays a starter; the space world waits until this is decided (§4) |
| **Timing** | Do the worlds wait for Gate B (`docs/quest_plan.md` §3.9)? | Wait / go ahead now | **Go ahead now; Gate B moves later.** The recommendation was to wait for phase 2, since worlds multiply battles that Gate B hasn't proven yet; the owner chose to build them first (risk in §9). **The public TestFlight (R8) waits for the worlds**, so Gate B is judged on a build with them; the recommendation was to ship R8 with Rex first and add the worlds later. **It holds the first two worlds, the jungle and Ice**, so a next world waits on the path after Rex |
| **Code** | Where worlds live | The app target and BeatBauCore / a package of their own | **A package of their own, WorldKit**, next to AvatarKit (§6). The owner's "kits" meant Swift packages |

Still open: §8.

---

## 2. What a world is

A world is one recipe, so each new one costs the same:

| Part | What it is | Where it lives |
|---|---|---|
| **Champion** | A dancer with one special move (AvatarKit, §4.7 of `docs/ARCHITECTURE.md`) and a battle script | AvatarKit (the figure and the move), BeatBauCore (the script) |
| **Backdrop** | The scenery behind the dancers, drawn in code like the dancers, with a few things that move on the beat | WorldKit |
| **World sound** | The world's beat: its own instruments and bass line, in layers | WorldKit |
| **Script** | The world's stops and its finale, as data | BeatBauCore |

**A world is whole from the start (D20, 2026-12-20).** An open world shows its whole backdrop and
plays its whole band at every stop, in its Show and in the finale. Progress is the path: each stop
passed gets a tick and its stars and opens the next, and the finale wins the champion. It is given
for taking part: every stop can be passed, with hints and a shorter phrase if needed (F18's
rules). Stars still count hints and retries, and **stars never open anything**: there is no "12
stars to continue". A world not open yet is grey and still on the maps, its calm lock (§1).

> *Replaced by D20:* "The world wakes up." A world started asleep, the backdrop grey and still and
> only the kick drum playing, and every stop passed brought back one layer of the music and the
> picture (the bass, the drums, the melody, the sparkle). Built in F21; the owner found the jungle
> empty at its Copy stop and on its practice field (F24), and decided on a whole world instead.

**The champion** is the world's best dancer and its boss. It is met at the first stop, where it
shows off its special move and what is wrong in its world. It hosts every stop and dances the
finale. Beaten, it joins the crew, as Rex does today.

---

## 3. A world, stop by stop

| Stop | What the child does | Built from | Brought back (until D20; since then nothing wakes) |
|---|---|---|---|
| **1. Meet** | The champion arrives, shows its move and what is wrong (pictures, and a spoken line once F19 brings sound) | The how-to-play intro (F18) | — |
| **2. Copy** | Rebuilds the champion's short phrase on the answer train | Copy round (built) | The bass |
| **3. Groove** | Taps the drum on the beat; every hit lights something in the backdrop | Groove round (built) | The drums |
| **4. Fix-it or Show** | Fix-it: the champion's dance "broke", find the wrong card. Show: build an 8-count with the world's moves, and the champion dances the child's dance; never judged | `CopyCheck` (a diff), the studio | The melody |
| **5. Finale** | The Dance-Off: one new phrase to copy, never one a stop had (I-045), with the full band; beaten, the champion joins the crew | The battle (built) | Everything: the world is awake |

- Phase 2 builds stops 1–3 and the finale; stop 4 comes in phase 3 (§7).
- **Since D17 (2026-12-19):** every world ends in the dance-off and has a Show level; its other
  levels are musical challenges that can differ by world (§11.3).
- F18's rules hold everywhere: never a failure screen, a timer, lives or a purchase prompt; two
  misses make the phrase two counts shorter; the how-to-play intro once per launch; the
  champion's own move is the prize, never a phrase to copy.
- A stop can be played again for more stars. A world whose champion is beaten stays open, and
  its finale is a rematch, as Rex's is today.
- **Later:** the crew dances behind the child in later finales (the beaten champions), and "Jetzt
  du!" as a stop that only invites the body and judges nothing.

---

## 4. The worlds

| # | World (de / en) | Champion → its move (fallback) | Figure | What is wrong | On the beat | World sound |
|---|---|---|---|---|---|---|
| 1 | 🌴 Dschungel / Jungle | Rex the dino → 🦖 Roar (stomp) | **built** (F14) | The jungle drums fell asleep | Leaves sway, the volcano puffs, fireflies | Log drums, toms, a shaker, a marimba bass |
| 2 | ❄️ Eiswelt / Ice | The penguin → 🐧 Waddle (sway) | **built** (F15; Ice in F21) | The northern lights went dark | The aurora pulses, snowflakes | Glockenspiel, crisp hi-hats, a soft kick |
| 3 | 🍭 Zuckerland / Candy | The gingerbread man → 🍪 Cookie Hop (jump): stiff as a biscuit, arms straight out, tipping over one straight leg, then the other, with a little hop (since 2026-12-24; hopping from foot to foot looked too much like the waddle and the stomp) | **built** (F25, D21) | The candy machine is stuck | Lollipops nod, gumdrops hop, sprinkles pop | Bubbly pops with the tune, a bouncy bass, the crunch of a biscuit, a fizz (no xylophone lead: too close to the marimba and the glockenspiel) |
| 4 | 🌈 Wolkenland / Clouds | The unicorn → 🦄 Gallop (jump): a pony prancing, a skip with one knee high and both front hooves hanging, then the other knee | **built** (F16, D23) | The rainbow lost its colours | One colour of the rainbow lights up on each beat, the sun turns, the raindrops glint, the clouds sink a little | Harp, falling bells, an airy pad, a soft swish of air |
| — | 🚀 Weltraum / Space | The robot → 🤖 Robot (shake)? | built (F12, F13), a starter today | The rocket needs dance power | Stars twinkle, the floor lights up each count | A square-wave bass, bleeps, laser zaps |
| ★ | 🎤 Große Bühne / Big Stage | No new champion: the whole crew dances behind the child | — | — | Everything | A mix of every world |

- **Space waits for the robot decision (§1).** A world added later goes at the end of the path,
  before the Big Stage, so no child finds a new locked world in the middle of a path they have
  already walked.
- **The Big Stage** is the last challenge: a mix of every world's phrases, with the crew behind
  the child. Its prize is open: perhaps Bau, the starter, learns a move of his own (§8).
- Every champion stands on the shared skeleton and dances every core move (AvatarKit §4.5), and
  its move passes F1's checks (`docs/ROADMAP.md` §3.3): it reads from the front, stays calm,
  looks unlike every other card, and doesn't take a core move's place.

**Difficulty is data only** (starting values, tuned after play-tests like `docs/quest_plan.md`
§3.4):

| World | Copy phrases | Groove passes with | Notes |
|---|---|---|---|
| 1 Jungle | 2–4 counts | 5 of 8 beats | The finale is one Copy round, as in every world (I-045) |
| 2 Ice | 4–6 counts | 5 of 8 | Long cards (F20) feature: the penguin's world is slow, good for little siblings |
| 3 Candy | 4–6 counts | 6 of 8 | No Fix-it (D21): it stays a candidate (§11.3) |
| 4 Clouds | 6–8 counts | 5 of 8 | 5, not the 6 first planned (D23): the longest phrases so far, and no help on the drum yet for a child who misses (I-030). Every phrase comes back to its first two moves |
| ★ Big Stage | 8 counts, mixed | 6 of 8 | |

---

## 5. Places: backdrops and world sounds in the studio

- **A place is a backdrop with its world sound,** chosen together: one choice ("where do we
  dance?"), not two. The default place, **Studio**, is today's stage and today's beat, so nothing
  changes until a child picks another.
- **A world's place is the child's once the world is open** (§1, in order), so the first world's
  place is everyone's from the start.
- **In the studio a place always plays its full band.** The studio is the toy, never a test; only
  inside a world does the band grow stop by stop.
- The chosen place is kept between launches (§6.5), shows on the TV (F9) and behind battles.
- Picked with a button on the stage (an icon, as everywhere; the place's name is a VoiceOver label,
  de + en), in a sheet like the dancer picker, with the same hop, pop and haptic.
- With Reduce Motion the backdrop stands still; its colours still show the place.

---

## 6. Architecture (D16)

The worlds change the module map: a third package. Everything else follows the rules in
`docs/ARCHITECTURE.md` (one clock, a pure core, one composition root).

### 6.1 Packages

```
App target ──► BeatBauCore ──┬──► AvatarKit   how a dancer looks and moves   (unchanged)
   │                         └──► WorldKit    how a world looks and sounds   (new)
   └──► AvatarKit, WorldKit   (views only: AvatarView, BackdropView)
```

**WorldKit** owns everything about how a world looks and sounds: the world vocabulary, the
backdrops (drawn in code, like the dancers) and the world sounds (synthesized, like today's beat).
The app talks to it through a cue and catalogs, the way it talks to AvatarKit: *the app speaks
music, the world speaks scenery.* It does **not** know AvatarKit, routines, stops, ownership,
progress or the clock. It builds and tests on the Mac with `swift test`, and like the other two
packages it must build for tvOS unchanged, for the Apple TV app (F17).

**The rules stay in BeatBauCore**, because they are rules, not looks: which world comes next,
its stops, its champion, the lock, the stars. A `WorldScript` joins a `WorldID` (WorldKit) with
the champion's `RivalScript` (AvatarKit's IDs). The two kits never know each other.

Why a package and not folders in the app and in BeatBauCore: the owner's decision (§1), and the
same reasons AvatarKit got one (`docs/ARCHITECTURE.md` §3.2, §12): a boundary the compiler
keeps, a recipe for new content that touches one place, and fast tests on the Mac.

### 6.2 WorldKit's contract (a sketch; final names when it is built)

```swift
// Vocabulary
public struct WorldID: RawRepresentable, Hashable, Codable, Sendable   // "studio", "jungle", "ice", …
                                                                        // a string struct: unknown IDs survive a load and a save
public struct WorldInfo: Identifiable { id, label: LocalizedStringResource, symbol, tint }
public enum WorldCatalog {
    static var all: [WorldInfo]                 // the studio first, then the worlds in path order
    static func info(for: WorldID) -> WorldInfo?
}
public struct WorldLayers: OptionSet, Sendable { bass, drums, melody, sparkle; static let all }

// What the app tells the backdrop, derived from the audio playhead (like StageCue)
public enum SceneCue: Equatable, Sendable {
    case still
    case beat(count: Int, isOffBeat: Bool, beatDuration: Duration)
}

// Rendering
public struct BackdropView: View { init(world: WorldID, layers: WorldLayers, cue: SceneCue) }
public struct PlaceBadge: View { init(world: WorldID) }      // for the place picker and the map

// Sound: pure, deterministic sample arrays, as SoundSynth makes today
public enum WorldSound {
    static func bar(world: WorldID, layers: WorldLayers, sampleRate: Double, framesPerBeat: Int, counts: Int) -> [Float]
    static func countIn(world: WorldID, sampleRate: Double, framesPerBeat: Int, beats: Int) -> [Float]
}
// An unknown world shows and sounds as the studio.
```

`"studio"` is today's stage gradient and today's beat (A minor, kick, clap, hi-hat, bass).

### 6.3 What changes in existing code

| Where | Change |
|---|---|
| `SoundSynth` (BeatBauCore `Audio/`) | Moves into WorldKit as the studio's sound; every world's sound sits beside it. A test proves the studio's samples are the same before and after the move |
| `Transport.start(clock:)` | Also takes the place's world and layers. `AudioTransport` keeps the rendered bar per tempo **and** world and layers (today per tempo only), rendered off the main thread like the warm-up |
| `Choreography` | Turns the playhead into a `SceneCue` as well as a `StageCue`: one playhead, one clock |
| `StudioStore`, `BattleStore` | Publish the `SceneCue` and the place they play in (the studio's chosen place; a battle's world) |
| `RivalScript.dino`, `OwnedAvatars.rivals` | Built from the worlds: each world's champion is its rival. Rex keeps `RivalID` `"dino"` (a saved ID, never renamed) |
| BeatBauCore `Quest/` | New, pure: `WorldScript` (the world, its stops, its champion), `StopID`, `WorldPath` (world *n* opens when world *n−1*'s champion is beaten; the first is always open), the layers a world has from its stops passed |
| New `WorldMapStore` | The map's store: which worlds are open, which stops are passed, the stars; opens a stop or a finale. It reads `QuestBook`; it knows no other store |
| `BattleStore` | Plays a stop or a finale (one round each since I-045); records a passed stop or a beaten champion through `QuestBook` |
| `DancerStore` (or a small store of its own) | The studio's place, saved with the dancer |
| `StageView` | Rex's round button becomes the map button; the studio, battle and TV stages draw a `BackdropView` behind the dancers |
| Xcode project, CI | A local package reference to `Packages/WorldKit`; a "Unit tests (WorldKit)" step in `.github/workflows/ci.yml` |

### 6.4 Timing: still one clock

- The backdrop moves only on `SceneCue` changes (a beat or an off-beat), with a SwiftUI animation
  as long as the beat, as AvatarKit's keyframes do. No `Timer`, no animation that decides when
  something happens.
- Something that lights up on a Groove hit is driven by the battle's state (the hit is judged on
  the audio clock, F18), as the drum's sparkle is today.
- A world's tempo keeps the whole-frames rule (iron rule 2). All worlds start at 90 BPM (D11); a
  tempo per world belongs to F3.

### 6.5 Saved formats (`docs/ARCHITECTURE.md` §9: new optional fields, no version bump)

| File | Today | With worlds |
|---|---|---|
| `quest.json` | v1: `{ "schemaVersion": 1, "beaten": { "dino": 3 } }` | v1 plus an optional `worlds` field: `{ "worlds": { "jungle": { "stops": { "copy": 3, "groove": 2 } } } }`, the stars of each stop passed. Stops are named, not numbered, so a later version can add or reorder them. Unknown worlds and stops are kept and written back, as unknown rivals are |
| `dancer.json` | v1: `{ "avatar", "skin" }` | v1 plus an optional `place` (a `WorldID`); missing or unknown means the studio, as an unknown avatar means Bau |

- **A child who already beat Rex** has the jungle counted as done: the finale counts, so the next
  world opens, and the stops can still be played for stars and layers.
- An older build reading a newer file keeps `beaten` and drops nothing it can't show; it ignores
  `worlds` and `place` (the accepted loss of §9: only when going back to an older build).

### 6.6 Dependency rules (new rows for `docs/ARCHITECTURE.md` §10)

| Module | May depend on | Must not depend on |
|---|---|---|
| WorldKit | SwiftUI, Foundation | anything else in the project, AvatarKit included |
| BeatBauCore | AvatarKit, **WorldKit**, Foundation, Observation, CoreGraphics, os | (unchanged) |
| … Quest | as today, plus WorldKit's IDs (`WorldID`, `WorldLayers`) | (unchanged) |
| App: Audio | as today, plus `WorldSound` | (unchanged) |
| App: Views | as today, plus WorldKit's public API (`BackdropView`, `PlaceBadge`) | (unchanged) |

### 6.7 Tests

| Suite | New tests |
|---|---|
| Unit: WorldKit | The catalog (unique IDs, the studio first, a label for every world in de and en); unknown worlds as the studio; each world sound deterministic, a bar exactly `framesPerBeat × counts` long, each layer adding sound, never louder than full scale; the studio's samples unchanged by the move; the backdrop's pure parts (what lights on which count) |
| Unit: BeatBauCore | `WorldPath` (the first world open, the next locked until the champion is beaten, a world added at the end); layers from stops passed; `quest.json` with and without `worlds`, unknown worlds and stops kept; `dancer.json` with and without `place`; `SceneCue` from the playhead; `WorldMapStore` and `BattleStore` for a stop and a finale, with the existing doubles |
| Integration | `quest.json` with worlds on the iOS file system and through the launch bootstrap |
| UI smoke | The studio → a place picked → relaunch keeps it; the map → the jungle open, the next world locked; with a quest seed, the next world open |
| Device | Does the backdrop's pulse look on the beat; frame rate with a backdrop, the dancer and the TV picture on the iPhone 12 Pro |

Drawings get no unit tests beyond their pure parts, as for AvatarKit; look at them in Xcode
previews and on the device.

---

## 7. Build order

Each phase is one branch per item (`CLAUDE.md` §4), test-first, one commit per step.

**Phase 1: WorldKit and places (F22),** branch `feature/f22_worldkit_places`.

| # | Step | Tests |
|---|---|---|
| 1 | The package, `Packages/WorldKit`, in the project and in CI; `SoundSynth` moves in as the studio's sound; `Transport.start` takes the world and layers. **Nothing a child hears changes** | The studio's samples equal before and after; every existing suite passes unchanged |
| 2 | `WorldID`, `WorldCatalog`, `WorldLayers`, `SceneCue`; `Choreography` gives a `SceneCue` | Catalog rules; the cue from the playhead |
| 3 | `BackdropView` with the studio's backdrop (today's gradient: no visible change), drawn on every stage, also on the TV and in battles | Previews; UI tests pass unchanged |
| 4 | The jungle: its backdrop and its sound in layers | Sound rules; what lights on which count |
| 5 | The place: `place` in `dancer.json`, the place picker, the jungle open to everyone | Codec; the store; a UI test |
| 6 | Device checks, docs (README, `docs/ARCHITECTURE.md` §3, §7–§12, `CLAUDE.md`'s "where code goes", `.claude/project.md`, the roadmap) | — |

**Phase 2: worlds (F21),** branch `feature/f21_worlds`: `WorldScript`, `StopID`, `WorldPath`;
`worlds` in `quest.json`; `WorldMapStore` and the map screen; the map button on the stage; stops
1–3 and the finale with layers; the jungle as world 1 with Rex's script as its finale; the locked
dino opens the jungle's map instead of its battle. Then **Ice, world 2, still in the alpha**: its
backdrop, world sound and script, and its place in the studio once it is open. Its champion, the
penguin (F15), is built in parallel on its own branch, `feature/f15_penguin` (AvatarKit only, as
the dino, F14, was built beside F18), and is merged first.

**Phase 3, after the alpha:** one world at a time, each a figure, a move, a backdrop, a sound and
a script: Candy (the gingerbread man, F25, built into the alpha after all: D21), Clouds (the unicorn, F16, too: D23).
Fix-it stops, with an ID of their own (the Show came with F24).

**Phase 4:** the Big Stage; Space once the robot is decided.

---

## 8. Open questions

| # | Question | Recommendation |
|---|---|---|
| 1 | The worlds after the alpha: the Big Stage, Space (Candy and Clouds are in it: D21, D23) | One at a time when the owner decides (Gate B, which was to come first, is dropped: D18), in the order families ask for (D12), Space when the robot is decided |
| 2 | The robot: Space's champion (locked) or a starter? | Decide before Space is next; until then it stays a starter |
| 3 | The package's name | WorldKit, beside AvatarKit (not "MusicKit" or "SoundKit", which sound like Apple's frameworks) |
| 4 | The Big Stage's prize | Bau learns a move of his own: the starter everyone has gets the last reward |
| 5 | Purchases (D5): a free first world and one unlock for the rest? | The owner's call (it waited for Gate B, dropped by D18). In-order opening leaves room for it: a world beyond the free one would show calmly, its purchase behind the parental gate (`docs/ARCHITECTURE.md` §5) |
| 6 | How children take a locked champion | Add the research's "padlock or invitation" comparison to the paper test (M4); watch for frustration in the owner's play-tests and families' feedback (Gate B's diaries are dropped, D18) |

---

## 9. Risks

| Risk | Limited by |
|---|---|
| Locked champions take the joy out of dancing for younger children (the 2026-12-12 research) | The lock stays calm (a silhouette, no padlock, no price); every stop can be passed; the owner's play-tests and families' feedback are watched for it (Gate B's diaries are dropped, D18) |
| Each world is a lot of content | One recipe per world; sound synthesized and backdrops drawn in code, so no artist, composer or licences are needed; one new figure per world |
| A backdrop, the dancers and the TV picture together are too slow on older iPhones | Simple shapes, redrawn only on a cue change; a device check on the iPhone 12 Pro |
| The backdrop looks off the beat | Driven by the same playhead as the dancer; a device check |
| Moving `SoundSynth` changes the studio's sound by accident | Step 1 proves the studio's samples are the same |
| A world added later breaks a path a child has walked | New worlds go at the end, before the Big Stage |
| The public TestFlight, and with it the first families' feedback, comes later: about 8–11 weeks for phases 1 and 2 with Ice (§1) | The paper test (M4) can still run now; the owner play-tests after each phase, as after F18 |
| The worlds are built without a family test showing that battles bring children back (Gate B, dropped by D18) | Phase 1 holds either way (places make the studio richer); in phase 2, the jungle comes first and the next worlds one at a time, so each can stop if families don't take to them; the fallback, ③ Dance Code, reuses the stops' Copy and Fix-it |

## 10. Kept documents this plan touches when built

`README.md` (how to use it, the map and places), `docs/ARCHITECTURE.md` (§3 the module map, §7
the scene cue, §8 the map's data flow, §9 the new fields, §10 the rules, §11 the tests, §12),
`CLAUDE.md` and `.claude/project.md` (a WorldKit row in "where code goes", the module map, the
`swift test` command), `docs/ROADMAP.md` (F21, F22 and the worlds' figures),
`docs/device-check.md` (the backdrop's beat and frame rate), `.github/workflows/ci.yml`.

---

## 11. The overworld: the first screen (D17, 2026-12-19)

> Decided by the owner on 2026-12-19, after a concept with three sketched first screens. F23
> builds the overworld and F24 the Show level, both before the public TestFlight (R8 waits for
> F23, and since D19 for F24 too, §11.7). Gate B is dropped (D18).
>
> **F23 built** on `feature/f23_overworld` (2026-12-20), as in §11.2 and §11.4, with these choices:
> the overworld is the app's root (the splash fades into it; a cover over the studio would have
> flashed the studio, because the splash lives in the studio's container); the audio warm-up and the
> TV registration that hears the TV come and go moved from the studio to the overworld; the
> champions' stars left the stage for the islands; a locked dancer in the picker still opens its
> world's map from the studio; and the path grows after a new win once, remembered per launch only
> (nothing new is saved). The pure rules are `Overworld` beside `WorldPath`; the TV picture is
> `TVOverworldView`. Device check 47.
>
> **F24 built** on `feature/f24_show_level` (2026-12-20), changed by the owner before it was built:
> the Show is **a practice field beside the path**, not a step on it, so the dance-off waits for
> Copy and Groove only; it is open from the start in an open world; **the child's own dancer**
> dances it (picked there; a dancer still to be won stays locked), not the champion; ▶ shows from the
> first card; the first dance danced to its end ticks its stone (the stop `"show"` in
> `quest.json`). And **D20**: a world is whole from the start, so the Show wakes nothing (it was
> to wake the melody). Its tray holds the world's cards: the jungle's stomp, clap, jump and spin,
> Ice's sway, clap, wave, shake and spin (never the champion's own move). The pure parts are
> `WorldShow` and `WorldPath.showState`; the screen is `ShowView` over a `ShowStore`, sharing the
> studio's train, tray and drag through `TrainBoard`; the TV picture is `TVShowView`. Device check 48.

### 11.1 Decisions

| # | Decision | Options | Decided |
|---|---|---|---|
| **First screen** | What the app opens on, now that there are worlds | An overworld of islands / one long path through every world / the studio first, with a bigger map button | **An overworld of islands.** A world's island opens its map (F21, as built). Rejected: one long path (the easiest to follow, but every world's map rebuilt as one scroll) and the studio first (the quest stays a side door) |
| **The studio** | Where the studio goes | (with the overworld) | **The home island,** first on the path: the free toy, where the crew and the won places are, never a test. Every world's map and the studio have a way home |
| **Levels** | What a world's path holds | The same levels in every world / levels of its own | **Every world ends in the dance-off and has a Show level; its other levels are musical challenges that can differ by world** (the owner). The jungle and Ice keep Copy and Groove (§11.3) |
| **Beyond the last world** | What shows past Ice | One foggy island / nothing | **One foggy island:** faint, no face, nothing to tap. A new world goes before it (§4) |
| **Timing** | Before the public TestFlight or after | Before / after | **Before:** families meet the app as it will stay, and the first screen doesn't change under them later |
| **Gate B** | The family test in `docs/quest_plan.md` §3.9 | Rewrite its signal / keep it | **Dropped** (D18): it can't be run, so the rollout goes ahead without it |

### 11.2 What a child sees

1. **At launch,** after the splash: the overworld, a sea with islands along a dotted path: the
   studio (home), the jungle, Ice, then one foggy island. The child's dancer stands on the island
   of the world they're in now, which breathes like the map's next stone.
2. **A tap on a world's island** opens that world's map (F21): its stones, the dance-off stone
   with the champion's face, the whole world (D20). The close button goes
   back to the overworld.
3. **The first time a world opens,** its champion arrives: the intro at the start of the first
   level (decided 2026-12-18), showing its move and what is wrong in its world.
4. **After the dance-off's win** and the ✓, back to the overworld, not the studio: the won dancer
   is the child's (as today), the beaten world's island shows its stars, and the dotted path grows to
   the next island, which wakes from grey and starts to breathe. With Reduce Motion it is simply
   there.
5. **A tap on the studio island** opens the studio as it is today, with the crew in the picker
   and the won places. A home button (an icon; VoiceOver "Karte" / "Map") goes back to the
   overworld. It takes the place of the champion's face on the stage.
6. **A world not open yet** is grey and still and can't be tapped; no padlock, no price (D16).
   The foggy island has no face.

As everywhere: no text (icons with VoiceOver labels, de + en), touch targets of at least 60 pt,
portrait and landscape on the smallest iPhone, Reduce Motion respected.

### 11.3 A world's levels

| Level | What the child does | In the jungle and Ice |
|---|---|---|
| **Arrival** | The champion arrives and shows its move and what is wrong: the intro at the start of the first level | Built (F18, F21) |
| **Musical challenges** | One to three per world, chosen to suit its music (since D20 they wake nothing: the world is whole from the start) | Copy and Groove, built |
| **Show** | A practice field beside the path (the owner, 2026-12-20): the child builds an 8-count with the world's cards, and their own dancer dances it. Never judged: danced to its end, its stone gets a tick. Nothing waits for it, and since D20 it wakes nothing | F24, built |
| **Dance-off** | The world's phrases mixed, with the full band; beaten, the champion joins the crew | Built |

Candidate musical challenges for later worlds. Ideas, not decided; each gets an ID when a world
takes it:

- **Echo:** the champion drums a short rhythm and the child taps it back (rhythm memory; judged
  like Groove, on the audio clock).
- **Missing instrument:** the world's band plays with one layer missing; the child taps the
  instrument that is gone (listening).
- **Fast or slow:** the music changes tempo and the child keeps the beat at the new speed (only
  tempos with a whole number of frames per beat: 90, 100, 105, 120; iron rule 2).
- **Fix-it:** the champion's dance "broke"; the child finds the wrong card (§3).

§3's table stays the jungle's and Ice's shape; Fix-it moves from a fixed fourth stop to one of
the candidates.

### 11.4 Architecture (a sketch; final names when built)

| Where | Change |
|---|---|
| BeatBauCore `Quest/` | New, pure: an island's state from the progress (open, beaten, not open yet; the fog never opens), beside `WorldPath` |
| BeatBauCore `Store/` | New `OverworldStore` (`@MainActor @Observable`): the islands in path order (the studio, every world on the path, the fog), the world the child is in (`WorldPath.currentWorld`), the stars per world, and the path to grow after a new win. Reads `QuestBook`; knows no other store |
| App `Views/World/` | New `OverworldView`: the sea, the islands, the path, the dancer. Opens `WorldMapView` and `StudioView` as full-screen covers |
| `WorldMapView` | Its close goes back to the overworld; after the dance-off's win it returns there too (today: to the studio) |
| `StageView` | The champion's face becomes the home button |
| Composition root | `SplashContainer` shows `OverworldView` instead of `StudioView`; `makeWorldMap` and `makeBattle` stay. One audio engine: the studio stops when the overworld shows |
| TV (F9) | The TV shows a still picture of the overworld while the phone shows it, beside `TVWorldMapView` |
| Saved formats | None for F23. F24 adds a `"show"` stop to `quest.json`'s `worlds` (stops are named, so no new version, §6.5) |

**Tests:** unit tests for the island states (first launch, inside the jungle, Rex beaten, every
champion beaten; the fog last and never open), the current world, and the path growing after a
new win, with the existing doubles. Most of the 20 UI smoke tests start in the studio: they tap
the studio island first (one shared helper), so they also test what a child does. A new UI test:
the overworld at launch, the jungle open and Ice not; with a quest seed, Ice open.

### 11.5 Build order

**F23,** branch `feature/f23_overworld`, test-first, one commit per step:

| # | Step | Tests |
|---|---|---|
| 1 | Island states and `OverworldStore` (`Overworld`, `OverworldStore`) | The island rules, the store with doubles |
| 2 | The overworld as the first screen, the studio island and the home button | UI tests through the studio island |
| 3 | The world islands: open, beaten, not open yet, the fog, the dancer on the current world | Island states in the store; previews |
| 4 | Back from a world's map, and the path growing after a dance-off | The store after a win; a UI test |
| 5 | The TV picture, device checks, docs | — |

**F24,** the Show level, on `feature/f24_show_level` after F23, one commit per step: 1. the Show in
the rules and its stone on the map; 2. `ShowStore`; 3. `TrainBoard`, the studio's train and tray
for any store; 4. `ShowView`, opened from the map, with UI tests; 5. D20, a world whole from the
start; 6. the TV picture, device check 48 and the docs.

### 11.6 Risks

| Risk | Limited by |
|---|---|
| The studio, the original toy, is a tap further away | The home island is first on the path and next to the dancer at first launch; the owner's play-tests watch whether children still go there |
| No family test decides before more worlds are built (D18) | The owner's play-test after each feature, as after F18 and F21; the public TestFlight families' feedback |
| An overworld with two worlds and fog looks thin | The fog promises more without naming it; new worlds go before it |
| The UI tests' start changes | One shared helper taps the studio island |

### 11.7 Open

| # | Question | Recommendation |
|---|---|---|
| 1 | Does the public TestFlight wait for F24 (Show) too? | **Decided (D19, 2026-12-20): yes.** The owner: children making their own dances is the core, so Show belongs in every world before families play. (The recommendation was: yes if ready in about two weeks after F23) |
| 2 | Which musical challenges the next worlds get | Decide per world when it is next |
