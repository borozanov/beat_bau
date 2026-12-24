# BeatBau — Roadmap

> **This document is kept up to date.** It is the single plan for every stage, from the proof of
> concept to the App Store, and the home of the tracked IDs (`F*` features, `M*` device work,
> `R*` release items, `D*` decisions). **IDs are permanent:** never reuse or renumber one, also
> across stages. When an item's status changes, update it here in the same pull request. Every
> decision in §6 is recorded with its date once made (and in `docs/ARCHITECTURE.md` §12 if it
> affects the architecture). Defects live in `issues/todo.md`, not here. Branch names come from
> these IDs (see `CLAUDE.md` §4).
>
> Last updated: 2026-12-24 (D23 and F16: the unicorn, its Gallop and its world, Clouds, built on
> `feature/f16_unicorn_clouds` and moved into the alpha before R8; the long leap kept for a later dancer:
> §2, §3, §3.3, §3.4, §5, §6, §7). Before that, the same day (F25, Candy, built on `feature/f25_candy_world`: the gingerbread man and
> his Cookie Hop, then his world, whose champion he is: §3, §3.4). Before that, the same day (D21: a
> third world, Candy, joins the alpha before R8, amending D19; F25 added: §2, §3, §5, §6, §7). Before that, 2026-12-20 (F24 built on `feature/f24_show_level`: the Show, a world's practice
> field beside its path, danced by the child's own dancer: §3). Before that, the same day (D20: a
> world is whole from the start, its whole band and backdrop at
> every stop, and nothing wakes: §3.4, §6). Before that, the same day (D19: the creative core first, so R8 waits for F24 the Show level and a
> first set of F19 sound effects, moved into the alpha, and for F9's keeping the phone awake; then
> the alpha's scope is frozen; the order of work to R8; M4 rescoped, F3 reframed; F23 merged in #65:
> §2, §3, §5, §6, §7). Before that, the same day (F23 built on `feature/f23_overworld`: the overworld is the app's first
> screen, the studio its home island, the stage's champion face a home button, the path growing to
> the next island after a dance-off's win; device check 47, §3). Before that, 2026-12-19 (D18: Gate
> B dropped everywhere it still gated something: the alpha's
> goal and exit criteria, F1's more cards, F3, purchases, §2, §3, §5, §6, §7). Before that, the same
> day (D17: an overworld of islands becomes the first screen, F23 and F24
> planned, R8 waits for F23; D18: Gate B dropped: §3, §6, §7). Before that, the same day (I-039:
> the waddle flicks a flipper out on every step, in F15's notes).
> Before that, the same day (I-038: the penguin reshaped so it no longer looks like a person in a
> costume, in F15's notes). Before that, the same day (F21 built: Ice as world 2, its look and sound, the penguin locked as
> its champion, the stage's face following the child, the maps leading on and back; F15 merged in
> #57, §3). Before that, 2026-12-18 (F21, in progress: the jungle as the first world, its map and stops;
> F22 merged in #54, §3). Before that, 2026-12-18 (F15: the penguin and its waddle built on `feature/f15_penguin`, a
> starter until F21 makes it Ice's champion; its hat and scarf take the chosen colours, waiting
> for device check 44, §3). Before that, 2026-12-16 (D16: worlds planned in `docs/worlds_plan.md`: a champion locked until
> beaten joins the crew, worlds open in order, the robot postponed, a new package WorldKit; F21
> worlds and F22 WorldKit and places added; the worlds go ahead now and Gate B moves later; R8 waits for the worlds, so
> F21 and F22 join the alpha, with the jungle and Ice, and so does F15, the penguin, Ice's
> champion, §2, §3, §5, §6, §7). Before that, 2026-12-15 (I-035: the merges of F1, F8–F14, R10–R12 and F20 (#46, #47, #49, #51)
> recorded in the status column, after a docs check). Before that, the same day (F20: spin and jump are long cards, and battles hold long cards: a rival's
> phrase is written as cards and laid on pairs; Rex's rounds 2 and 3 rewritten with fewer cards, on
> `feature/f20_long_spin_jump`, owner's call, §5. Before that, 2026-12-14 (F20: the shake is a long card too, and the robot dance with it, on
> `feature/f20_long_shake`, owner's call; spin and jump wait for long moves in battles, §5. Before
> that, the same day, F20: long waves in a row swap hands again, on
> `feature/f20_waves_alternate_hands`, §5. Before that, the same day, F20, wave first: the wave is a long card over a pair of counts, built on
> `feature/f20_two_beat_wave` before the move-hold test, on the owner's call; `routine.json` stays v2
> with an optional `placements` field, not v3, §5, §6. Before that, the same day, R10: one simulator
> for the integration and UI tests, booted once before them, on `chore/r10_warm_simulator`, §3.
> Before that, the same day, D15: F20's two-beat moves are a long card over two wagons, on fixed
> pairs of counts, stored as placements; three questions added to the move-hold test, §5, §6.
> Before that, 2026-12-13, R12: Gemini edits too, one agent per item, §3. Before that, the same
> day, R12: `GEMINI.md` also loads the rules in Antigravity CLI, `agy`, §3.
> Before that, the same day, R12: `GEMINI.md`, so Gemini works by the same rules as Claude, §3.
> Before that, 2026-12-12, F20, two-beat moves at 90 BPM, saved as an idea after the first test
> with 3-year-olds, §5. Before that, the same day, F1: the plan for more cards, §3.3: the moves
> weighed, six recommended, a scrolling tray; built after Gate B, §3. Before that, 2026-12-11, F18 merged in #34; device checks
> 31–35 left, §3, §7. Before that, the same day, F18: step 7's docs done and the slice's pull request opened; device checks 31–35 left,
> §3, §7. Before that, the same day, F18: changes after the owner's first play-test: the how-to-play intro, Rex's
> cards in view, a replay after a miss, the Roar as the prize, the locked dino greyscale, right cards
> ticked, the Groove demo; F19, sound effects, added, §3, §5.
> Before that, 2026-12-10, F18: step 6, UI tests for the battle and the locked dino, §3, §7.
> Before that, the same day, F18: step 5, the battle's screens: Rex on the stage, the battle, the drum,
> the victory, the locked dino in the picker, the battle on the TV; built before Gate A on the
> owner's go-ahead, §3, §7.
> Before that, the same day, F18: step 4, `BattleStore`, built before Gate A.
> Before that, the same day, F18: step 3, progress in `quest.json` and avatar ownership with the dino
> locked until Rex is beaten, built before Gate A on the owner's go-ahead.
> Before that, the same day, F18: steps 1–2, `PerformancePlayer` and the battle's pure rules, built
> on `feature/f18_quest_vertical_slice` before Gate A, because they hold up whatever it decides.
> Before that, the same day, R11: the Xcode project on Xcode 27.2's recommended settings, §3.
> Before that, the same day, F14, the dino and its roar, built on `feature/f14_dino`, §3.
> Before that, the same day, F9, the TV over AirPlay, built on `feature/f9_airplay_tv` and seen on
> an Apple TV, with a TV button that shows how to start it; the rest of the evaluation is open:
> §3, §3.2. Before that, the same day, D13 decided: BeatBau becomes **Dance-Off Quest**, rival
> battles that win their dancers and moves, with goals and progress but never a failure screen
> (`docs/pivot_strategy.md`, plan `docs/quest_plan.md`). New: M4, the paper test with families,
> and F18, the Quest vertical slice, both in the alpha; F14, the dino, moves into the alpha as the
> first rival (amends D12); F1's "more cards" and F3 wait for Gate B. And D14: F9 joins the
> alpha; the Apple TV app, F17, comes after the alpha if F9's evaluation goes well, plan in
> `docs/apple-tv.md`.
> Before that, 2026-12-09 (R10: one Mac per CI run, and a retry when GitHub finds no Mac.
> Before that, R10: a started run on `main` always finishes, and only the newest
> waiting merge runs next; "CI passed" is required on `main` for everyone but the owner, and
> outside contributors' CI runs wait for the owner's approval.
> Before that, F13: the robot dances turned to the side, its arms pointing ahead.
> Before that, F1, first half: one-sided moves switch sides every count, and the
> stomp lifts its foot higher; left/right cards are not planned for now.
> Before that, R10: docs-only pull requests skip the Mac stages; "CI passed" is the
> check to require on `main`. The robot and its dance renumbered F12 and F13, the dino, penguin and
> unicorn F14–F16, because F10 and F11 went to the splash screen and the empty train on `main`.
> D12 decided: F13 the robot dance stays in the alpha; F14–F16 a dino,
> a penguin and a unicorn, each with a move of its own, come after it, §5. F13 the robot dance,
> the first special move, built. F12 the robot, a sixth dancer, built; added to the alpha).
> Before that, 2026-12-08 (renamed from `MVP_PLAN.md`: the MVP is done, the alpha is next, D9;
> F8 tap-to-fill built; F9 TV over AirPlay added for after the alpha, D10; studio tempo 90 BPM, D11)

## 1. Stages

| Stage | Who gets it | Status |
|---|---|---|
| **MVP** | Our own devices | **Done** (2026-12-08, through #13). See §4 |
| **Alpha** | Anyone with a **public TestFlight link** (needs Beta App Review) | **Now.** See §2 and §3 |
| **App Store** | Everyone, Kids Category | Later. See §5 |

## 2. Alpha: goal, scope and exit criteria

**Goal.** A public TestFlight build that families can install, so we learn how children actually
use BeatBau (do they drag or tap, do they find the dancers, do they dance along) before the App
Store. Since D13 (2026-12-10) above all: **does a battle with a rival bring children back** when
the studio alone didn't. Gate B was to answer this (`docs/quest_plan.md` §3.9); D18 (2026-12-19)
dropped it, so the owner judges it.

**Scope (decision D9).** Features F8, F1, F2 and F3 (and F12, the robot, and F13, its robot dance, added on 2026-12-09; F9, the TV over AirPlay, added on 2026-12-10, D14); the device checks M1; and the release items a
public TestFlight build needs: R1, R3, R4, R5, R7, R8, R9 and R10. Everything else is later (§5).
**Changed by D13 (2026-12-10):** added M4 (the paper test), F18 (the Quest vertical slice) and
F14 (the dino, its rival); F1's "more cards" and F3 wait for Gate B; F2 stays (behaviours make the
dancer and the rival feel alive in a battle).
**Changed by D16 (2026-12-16):** added F22 (WorldKit and places), F21 (the worlds) and F15 (the
penguin, the second world's champion); they go ahead before Gate B, which moves later, and R8
waits for the first two worlds, the jungle and Ice, so Gate B is judged on a build with them
(`docs/worlds_plan.md`).
**Changed by D17 and D18 (2026-12-19):** added F23 (the overworld, the first screen), before R8;
Gate B is dropped, so F1's more cards and F3 are the owner's call (`docs/worlds_plan.md` §11).
**Changed by D19 (2026-12-20):** the creative core first: added F24 (the Show level) and a first set
of F19 (sound effects) before R8, with F9's step 4 (the phone stays awake while a TV shows BeatBau).
After them the alpha's scope is frozen: no new world, F1's more cards or F3 before R8.
**Changed by D21 (2026-12-24):** added F25, Candy, the third world, before R8; otherwise the freeze stands.
**Changed by D23 (2026-12-24):** F16, the unicorn with Clouds, the fourth world, moved into the alpha, before R8; otherwise the freeze stands.

**Exit criteria.** The alpha is done when:
1. The public TestFlight link is live (Beta App Review passed).
2. `docs/device-check.md` steps 1–6 have no ❌ on any of the three devices (M1.1).
3. No `medium` issue is open in `issues/todo.md`.
4. Feedback from at least five families is written down (where: decided with R8).
5. *(Dropped by D18, 2026-12-19: Gate B can't be run, so the alpha ends without it. Whether Quest
   continues after the alpha is the owner's call.)*

## 3. Alpha work

Sizes are relative: **S** small, **M** medium, **L** large.

### M1 — Prove it on real devices

| ID | Item | Who | Size | Status |
|---|---|---|---|---|
| M1.1 | Run `docs/device-check.md` on iPhone 12 Pro, 13 and 17 Pro | you | — | in progress: 17 Pro checks 12 and 16 done |
| M1.2 | Confirm I-014 and I-022 on the device: no main-thread warning at launch or after a call; a play that comes before the audio is ready waits for it (checks 2, 5, 20, 21) | me, with the phone unlocked | S | open |
| M1.3 | Visual lead for the beat "hit", if check step 4 shows it lands late | me | S | waits for M1.1 |
| M1.4 | Fix whatever M1.1 finds | me | ? | waits for M1.1 |

### M4 — Paper test with families (D13)

| ID | Item | Who | Size | Status |
|---|---|---|---|---|
| M4 | **Quest paper test:** 3–5 children aged 5–8, 20 minutes each; printed move cards, a parent plays the rival "Dino Rex", today's app plays the music. Do children understand Copy and Counter rounds, do they want a rematch, which phrase length fits which age? Ends in **Gate A**: go, adjust or stop. No code; notes only, no photos or videos of children. Materials, script, observation sheet and criteria: `docs/quest_plan.md` §2 | you, with families | S (1 week) | **rescoped by D19** (2026-12-20): building F18 and the worlds overtook the paper test and Gate A. Its open questions (is Copy understood without reading and after one demo, which phrase length fits which age, do the wobble and the hint feel fine) go on R8's observation sheet |

### Features

| ID | Item | Size | Status | Notes |
|---|---|---|---|---|
| F8 | **Tap a card to add it to the train**: one tap puts the card on the first empty count | M | **built** on `feature/f8_tap_to_fill`, merged in #14 (with I-015) | Replaces tap-tap (pick a card, then tap counts). The card flies to its count with a selection haptic; a full train shakes and nothing changes; tapping a filled count still removes it; drag and drop is unchanged (place anywhere, swap, drag off to remove). The picked-card mode and its purple frame go away. Plan: §3.1 |
| F1 | **Sided moves and more cards** (about 12–16) | M | sided moves **built** on `feature/f1_sided_moves`, merged in #25; more cards **planned** (§3.3, 2026-12-12); they waited for Gate B (D13: moves may become things a child wins), which was also to pick the moves; since D18 (Gate B dropped) the owner decides when, and which | **Sided moves (decided 2026-12-09):** no left/right cards. A one-sided move (stomp, wave, sway, shake, step-touch, the robot dance) switches sides every count: danced as made on counts 1, 3, 5, 7 and mirrored on 2, 4, 6, 8, so stomp-stomp stamps one foot, then the other. Clap, jump and spin look the same on both sides. The stomp lifts its foot all the way up now (about three times higher), for every dancer. Left/right cards were left out: about six more cards for a tray that has no room, and children of 6–8 often don't know left from right yet. **More cards** (new moves, not left/right copies): the tray scrolls sideways (decided 2026-12-12); six moves recommended, three the same on both sides and three that switch sides (§3.3). Since F13 a narrow tray already takes a fifth column for a dancer's own card (`TrayLayout`); a scrolling tray must not fight the card drag (device check 7) |
| F2 | **Dancer behaviours**: idle bounce, getting ready during the count-in, celebrating at the end | M | open | Adds `.finished` to `StageCue`. Stays in the alpha after D13: behaviours make the dancer and the rival feel alive in a battle. F18's own reactions (wobble, amazed, hop over) don't wait for it |
| F3 | **Music**: 2–3 tracks or tempos | M | **open**: waited for Gate B (D13); since D18 the owner's call; **reframed by D19** (2026-12-20): tempos per world, after R8 | Tempo rule: `44_100 × 60 / BPM` must be a whole number (90, 100, 105, 120, …). After D13 each Quest world gets its own track; the slice (F18) uses today's. The worlds brought their own music (F22, F21), so what is left is tempo: a world of its own pace, within the rule. Not the lever for the youngest: for them a move lasts longer (F20), the beat stays (the positioning research, 2026-12-12) |
| F10 | **Splash screen**: Bau hopping above the app's name for at least 3 s at launch | S | **built** on `feature/f10_splash_screen`, merged in #19 | A SwiftUI view over the studio, which gets ready underneath; still with Reduce Motion; once per launch. The system launch screen and the icon came with R5 |
| F11 | **Every launch starts with an empty train** | S | **built** on `feature/f11_empty_train_at_launch`, merged in #17 | The last session's routine is not restored (repeat back to ×1) and the first edit saves over it; the dancer and colour are still restored. Coming back from the background keeps the train. Keeping dances is F4 |
| F12 | **The robot**, a sixth dancer | S | **built**, merged in #22, waits for the Mac checks | Added 2026-12-09. On the shared skeleton, so it dances every move; silver metal and a screen face that stay; the chosen colour is its body, the heart on its chest and its antenna bulb. Built in a cloud session without Xcode: `swift test`, the simulator build and device check 22 are still to run. A stiff "robot dance" special move could follow (`docs/ARCHITECTURE.md` §4.7) |
| F13 | **The robot's dance**, the first special move, and the owner's badge | M | **built**, merged in #22 (the side view in #26), waits for the Mac checks | Card 🤖 "Roboter" / "Robot" (`robotDance`), **seen from the side** (2026-12-09, on `feature/f13_robot_side_view`, after F1): the robot turns 60° so its screen face stays in view; on the beat one forearm up and one down at right angles, with a lean; off the beat both arms straight out in front; the forearms swap every count (F1). The rig learned arms that reach forward, and turns take the short way. A new **mechanical** style: it snaps into each pose at an even speed in a quarter beat and holds. Every other dancer dances shake, its fallback. The **badge**: the owner's face in a small circle on the card in the train while another avatar dances, also read out by VoiceOver. The robot's **tray** gets a fifth column instead of a third row (`TrayLayout`), so every card stays 60 pt wide on a 375 pt iPhone; the bigger tray is still F1's. Built in a cloud session without Xcode: `swift test`, the simulator build and device check 23 are still to run |
| F9 | **The dancer on the TV, over AirPlay**: the TV shows a stage of its own, the phone keeps the studio | M | **built** on `feature/f9_airplay_tv`, merged in #30, seen on an Apple TV; the rest of the evaluation and the TV lead are open (§3.2); keeping the phone awake while a TV shows BeatBau (step 4, `docs/airplay-tv.md` §9) comes before R8 (D19) | Added 2026-12-10 (D14). A parent turns on Screen Mirroring in Control Center (apps can't start it, and the in-app AirPlay button would only move the sound); the TV button shows how, in pictures. BeatBau then puts its own stage on the TV through iOS 27's scene accessory (`sceneAccessory` with `ExternalNonInteractiveAccessory`): the dancer and the eight counts, and in "Jetzt du!" the card and the counter. The music plays on the TV. iOS 17–26 keep plain mirroring. The TV stage draws the same playhead a little ahead, for the TV picture's delay: one clock. Spike first, on a real Apple TV and an AirPlay TV. Research and design: `docs/airplay-tv.md` |
| F14 | **The dino**, with its own move: **the first rival** | M | **built** on `feature/f14_dino`, merged in #31, waits for device check 30 | In the alpha since 2026-12-10 (D13, amends D12). A cute baby dino on the shared skeleton: a round head with a wide snout, nostrils, big shiny eyes, rosy cheeks, a long grin with two little fangs; fins on the sides of its head and soft bumps on top; a big, chubby body that covers the tops of its legs, so they look short; little toes and clawed dino hands; a long tail along the floor with plates. The chosen colour is the dino itself, the second its fins, bumps, plates and the thin edge round its arms, legs, body and tail (I-029); the cream belly and pink cheeks stay. Its legs keep their width as it turns. Card 🦖 "Brüllen" / "Roar" (`roar`), seen from the side like the robot dance: T-rex arms tuck up and the back knee lifts, then it stamps a step forward and thrusts its claws out; the other foot on the next count. Fallback: stomp. Locked until beaten comes with F18. Found and fixed I-025 on the way (a leg swung forward lost its depth) |
| F15 | **The penguin**, with its own move: **Ice's champion** | M | **built**, merged in #57 (2026-12-18), waits for device check 44; a starter until F21 made it Ice's champion (the owner's call), locked since then | In the alpha since 2026-12-16 (D16). A bowling-pin body with short orange legs and stiff flippers (reshaped by I-038, 2026-12-19, so it no longer looks like a person in a costume), a heart-shaped white face, a beak and orange feet; it stays black and white, and the chosen colours are its knitted bobble hat and scarf (the owner's call, 2026-12-18: a penguin in yellow reads as a chick). Card 🐧 "Watscheln" / "Waddle" (`waddle`), seen from the front: leaning over one foot with the other a little up and the flipper on that side flicked out (livelier since I-039), rocking from foot to foot card after card. Fallback: sway (one count, like it). Since D16 the champion of the second world, Ice: locked until beaten, then it joins the crew. AvatarKit only (plus its starter line in `OwnedAvatars`), so it is built in parallel with F21, as F14 was with F18. It passes F1's checks for a move (§3.3; how: `docs/ARCHITECTURE.md` §4.7) |
| F18 | **Dance-Off Quest, vertical slice**: battle one rival (the dino, F14) in Copy and Groove rounds; win, and the dino and its Roar card are yours, kept between launches | L (4–5 weeks) | **built**, merged in #34 (2026-12-11): steps 1–7 built before Gate A (M4): a child can battle Rex and win the dino, with UI tests; reworked after the owner's first play-test on 2026-12-11 (`docs/quest_plan.md` §3.10); left: device checks 31–35; Gate A is still open, §7 | Added 2026-12-10 (D13). Plan: `docs/quest_plan.md` §3. A battle screen with its own store (`BattleStore`); playback shared with the studio through `PerformancePlayer`, extracted from `StudioStore` first; ownership (`docs/ARCHITECTURE.md` §5) built for its **earned** source, so the dino is locked until beaten; progress in a new file, `quest.json` (v1). Never a failure screen, a timer, lives or a purchase; Groove taps are judged on the audio clock. Not in it: the map, more rivals, Counter and Fix-it rounds, purchases and the parental gate, the victory video, new music |
| F22 | **WorldKit and places**: a new Swift package for how a world looks and sounds; the studio dances in a place (added 2026-12-16, D16) | M (2–3 weeks) | **built**, merged in #54 (2026-12-18) (steps 1–5: the package, `SoundSynth` moved in, `Transport.start` takes the world's music; the world catalog and `SceneCue`; `BackdropView` on every stage; the jungle's sound and backdrop; the place chosen in the dancer picker, saved in `dancer.json`, played and drawn in the studio, "Jetzt du!" and on the TV; after the owner's play-test, Rex battles in the jungle, its backdrop and its beat); waits for device check 43 (`docs/device-check.md`, README) | Phase 1. A third local package, `Packages/WorldKit`, beside AvatarKit and independent of it: world IDs, backdrops (`BackdropView`, moved by a `SceneCue` from the same playhead) and world sounds (`SoundSynth` moves in as the studio's sound). `Transport.start` learns the world and its layers. The studio picks a place (an optional `place` in `dancer.json`); the default is today's stage and beat. The jungle is the first place. Steps: `docs/worlds_plan.md` §7 |
| F21 | **Worlds**: the Quest's map, worlds that open in order, stops that wake a world up (since D20, 2026-12-20, a world is whole from the start and nothing wakes), a finale against its champion, who is locked until beaten and then joins the crew (added 2026-12-16, D16) | L (4–6 weeks) | **built** on `feature/f21_worlds` (2026-12-19): the jungle is world 1 (the map from Rex's face or the locked dino, the Copy stop waking the bass, the Groove stop the drums, the finale against Rex waking everything; stops saved in `quest.json`); Ice is world 2 (its backdrop and sound in WorldKit, the penguin locked as its champion, its Copy stop waking the ice and its Groove stop the northern lights, its place in the studio once Rex is beaten); the stage's face is the champion of the world the child is in, and each map leads on to the next world and back; waits for device checks 45 and 46 | Phase 2. `WorldScript`, `WorldPath` (in order), `WorldMapStore` and the map screen; the map button replaces Rex's on the stage; stops 1–3 and the finale with layers; the jungle with Rex's battle as its finale; an optional `worlds` field in `quest.json`. A child who beat Rex has the jungle done. **In the alpha: the jungle and Ice** (Ice's backdrop, world sound and script; its champion is F15). Waits for F22; went ahead before Gate B (D16), which D18 dropped. R8 waits for it |
| F23 | **The overworld**: the app opens on a map of islands: the studio (home), every world in order and one foggy island beyond; a world's island opens its map (added 2026-12-19, D17) | M (2–3 weeks) | **built**, merged in #65 (2026-12-20): the splash fades into the overworld (the studio, the jungle, Ice and the fog on a dotted path; each world a round window onto its backdrop with its champion's face and, once beaten, its stars; a closed world grey and still; the dancer on the current world, which breathes); the studio and each world's map open from it as covers; the stage's champion face is a home button; after a new champion's win the path grows to the next island once (remembered per launch, nothing saved); the audio warm-up and the TV's comings and goings moved to the overworld; the TV shows a still picture of it (`TVOverworldView`); a locked dancer still opens its map from the studio. Waits for device check 47 (`docs/device-check.md`, README) | Phase 2b. An `OverworldStore` in BeatBauCore and an overworld screen as the first screen; the studio becomes the home island, and the champion's face on the stage a home button; after a dance-off's win, back to the overworld, where the path grows to the next island. Steps: `docs/worlds_plan.md` §11.5. Before the public TestFlight: R8 waits for it |
| F24 | **The Show level**: in every world the child builds an 8-count with the world's moves and the champion dances it, never judged (added 2026-12-19, D17) | M | **built** on `feature/f24_show_level` (2026-12-20), as a practice field beside the path (the owner): a stone off the dotted path on every world's map, open from the start; the studio's train and a tray of the world's cards (the jungle's stomp, clap, jump, spin; Ice's sway, clap, wave, shake, spin); the child's own dancer dances it (picked there, without places; a dancer still to be won stays locked), never the champion; ▶ from the first card; the first dance done ticks the stone (the stop `"show"` in `quest.json`), and the dance-off doesn't wait for it; with D20 the world is whole from the start, so it wakes nothing; the TV shows it (`TVShowView`). Waits for device check 48 (`docs/device-check.md`, README) | After F23, on its own branch. Wakes a world's melody; a `"show"` stop in `quest.json`. **R8 waits for it** (D19, 2026-12-20: the child making dances is the core, and Show brings it into every world) |
| F25 | **Candy**, the third world: the gingerbread man, its champion, with a move of his own, and Candy's backdrop, sound and levels (added 2026-12-24, D21) | L | **built** on `feature/f25_candy_world` (2026-12-24): step 1, the gingerbread man and his Cookie Hop; step 2, his world: its backdrop and sound in WorldKit, he locked as its champion (in a blue bow tie), its Copy and Groove stops, its Show and its Dance-Off, its place in the studio once the penguin is beaten; waits for device checks 49 and 50 | The recipe of the jungle and Ice (`docs/worlds_plan.md` §2, §4). **The gingerbread man:** a baked biscuit cut with a cutter, with a toasted crust, spice and piped white icing, that stays (chosen by the owner from four drawn versions); the chosen colour is his bow tie and his buttons. **Cookie Hop** (🍪 "Kekshopser" / "Cookie Hop", `cookieHop`), a long card like the jump that stands in for it: stiff as a biscuit, arms straight out, legs straight and apart, the whole of him tips over one foot with a little hop, then over the other. Hopping from foot to foot with a lifted knee, as first planned, looked too much like the waddle and the stomp. His level arms are the shape §3.3 gave the Airplane, so that card needs a new shape or goes. **Candy (step 2):** Copy (4–6 counts), Groove (6 of 8 beats, so I-030's gentler drum matters more here), the Show and the dance-off; 90 BPM in G major pentatonic, a key of its own, bubbly pops carrying the tune over a bouncy bass and the crunch of a biscuit (a xylophone lead would sound too close to the jungle's marimba and Ice's glockenspiel); pink and mint candy hills under a mint sky, lollipops nodding on the beat, gumdrops hopping, sprinkles popping. Every round of his has a jump. No Fix-it: it needs new rules, so it stays a candidate with an ID of its own |
| F16 | **Clouds**, the fourth world: the unicorn, its champion, with a move of its own, and Clouds' backdrop, sound and levels (planned since D12; moved into the alpha 2026-12-24, D23) | L | **built** on `feature/f16_unicorn_clouds` (2026-12-24): step 1, the unicorn and its Gallop; step 2, its world: its backdrop and sound in WorldKit, it locked as its champion (in pink), its Copy and Groove stops, its Show and its Dance-Off, its place in the studio once the gingerbread man is beaten; waits for device checks 51 and 52 | The recipe of Candy (`docs/worlds_plan.md` §2, §4). **The unicorn:** white, with a big golden horn and a rainbow mane and tail that stay (the owner: a rainbow mane, a bigger horn); the chosen colour is the star round its neck and its hooves. **Gallop** (🦄 "Galopp" / "Gallop", `gallop`), a long card like the jump that stands in for it: a pony prancing, a skip with one knee high and both front hooves hanging from raised elbows, then the other knee (the owner's pick over a long leap, §3.3). **Clouds:** Copy (6 and 8 counts), Groove (**5 of 8 beats, not the 6 first planned**: the phrases are the longest so far, and the drum has no help yet for a child who misses, I-030), the Show and the dance-off; 90 BPM in F major pentatonic, a key of its own: a harp, falling bells and an airy pad; a strong blue sky, a rainbow that lights one colour a beat, a turning sun, glinting raindrops. Every phrase comes back to its first two moves, like a refrain, so there is less to remember than its length says |
| F19 | **Sound effects**: a pop when a card lands, a thump on each drum hit, Rex's roar, a boing on the wobble, a cheer on the win, a pick sound in the picker (added 2026-12-11, owner's OK) | S–M | **planned**; moved into the alpha by D19 (2026-12-20): R8 waits for a first set, the card's pop, the drum's thump, the wobble's boing and the win's cheer; the roar and the picker's sound may follow | Children who can't read yet need a sound after every action: it is half the feedback. A second `AVAudioPlayerNode` on the same engine behind an injected effect player; effects that land on a beat scheduled on the sample clock. The boing is playful, never an error sound: a wrong answer shows no sign (F18, I-028). Built before the device checks (M1), so they hear it |

#### 3.1 F8 plan: tap to fill

Branch `feature/f8_tap_to_fill`. Built test-first, in this order, one commit per step:

1. **Model (BeatBauCore, pure).** `Routine.firstEmptySlot` (the lowest empty count, or `nil` when
   full) and `Routine.add(_:)` (planned as `append`) that places a move there and throws `RoutineError.full` when
   there is no room. Unit tests: empty train → count 1; a gap in the middle → that gap; full
   train → throws and the routine is unchanged.
2. **Store (BeatBauCore).** `StudioStore.tapTrayCard(_:)` adds the card through `add` and
   autosaves; on a full train it changes nothing and reports it (a published "train is full"
   signal the view can animate). `selectedMove` and the stamping branch of `tapSlot` are
   removed; `tapSlot` only clears a filled count. Unit tests with the existing doubles: placed
   and saved, full train not saved, tapping a count clears it, clear-all undo still ends on
   the next edit.
3. **Views (app).** The tray card no longer shows a selection; a tapped card flies from the
   finger to its count (`CardDragState.startFlight`, an animation, not a timer; the slot holds
   its card back until it lands), with the selection haptic on the tap; a full train shakes with
   a soft haptic bump. Reduce Motion: no flight or shake, the card simply appears. VoiceOver:
   the tray card's hint says it goes on the next free count. *(Built without the card wiggle on
   a full train: the train's shake and the bump were enough.)*
4. **UI test.** `test_tapSlots_afterPickingTrayCard…` becomes "tapping tray cards fills the
   counts in order"; add "a full train keeps its cards".
5. **Docs.** README "How to use it", `docs/ARCHITECTURE.md` §8 (and §12: "tap fills, drag
   places"), this roadmap, device check (a new step: does a child understand tap-to-fill
   without help?).

Open question for the build: does the stage dancer show the new card's move once as it lands
(a small preview)? Proposed: no for now; F2 adds dancer behaviours.

#### 3.2 F9 plan: the dancer on the TV

**Built on `feature/f9_airplay_tv` (2026-12-10), merged in #30; waits for the evaluation on a real TV.** The
research, the design and the reasons are in `docs/airplay-tv.md`; this table tracks the steps. If
the evaluation goes well, the Apple TV app (F17) follows after the alpha (D14).

| Step | What | Size | Status |
|---|---|---|---|
| 1 | **TV pictures:** `TVStageView` (the dancer and the eight counts, the one being danced lit) for the studio and the dancer picker; `TVNowYouView` (the dancer, the big card, the counter, the next card) for "Jetzt du!"; each registered with `.tvStage`, iOS 27's scene accessory. What is danced now (`litCount`, `currentCard`, `upcomingCard`, `isOnLastBeat`, `isOnBeat`) moved from the views into the store, so the phone and the TV share it (15 unit tests) | M | **built**, and **seen on a TV** (2026-12-10): an Apple TV with an iPhone 17 Pro on iOS 27.2.1 showed all three pictures, studio → picker → "Jetzt du!" and back. The simulator can't stand in: Xcode 27's Device Hub has no external display, and `simctl` alone doesn't connect one |
| 2 | **Evaluation on a real TV** (was "the spike"): device checks 24–28. Does our own stage show over AirPlay; does it stay through the picker and "Jetzt du!"; the jump when mirroring starts mid-dance; how late the TV picture is (240 fps) | S | **started**: check 24 passes on the 17 Pro (the `TVStage` log confirms it). Checks 25–29 open. Needs you: an AirPlay TV if there is one, a second phone to film |
| 3 | **TV lead:** the TV picture draws the playhead moved ahead by the delay measured in 2 (a pure helper and the store's TV cue, unit-tested). Not built before there is a number: today the TV shows the same beat as the phone | S | waits for 2 |
| 4 | **Keep the phone awake while on TV**, so it doesn't lock between dances and drop the TV picture | S | open, waits for your answer |
| 5 | **Docs:** README (how to use it, limitations, checks 24–29), `docs/device-check.md`, `docs/ARCHITECTURE.md` (§3.1, §7, §11, §12), `docs/airplay-tv.md` | S | **done** |
| 6 | **TV button:** apps can't start Screen Mirroring (the first try used the AirPlay button, which moves only the sound), so a button in the stage's corner shows how in three pictures (swipe down from the top-right corner, Screen Mirroring, the TV) and is lit while the TV shows BeatBau; then its pictures show how to stop. `StudioStore.isTVConnected`, fed by the studio's own TV registration (5 unit tests). The TV registrations log to the console (category `TVStage`) | S | **built**. Device check 29 |

Taken as recommended while building (2026-12-10), easy to change: in the studio the TV shows the
dancer with the eight counts; iOS 27 and later only (the API is new in iOS 27; older iOS keeps
mirroring); the TV button in the stage's bottom-right corner, white or lit. **Decided by you
(2026-12-10): the TV button stays on the screen**, not in a parents' area: it links nowhere and
buys nothing, so the Kids Category asks for no parental gate; a child can't do harm with it; and
lit, it tells a parent at a glance that the TV is on. If the family round (R8) shows children
tapping it a lot, make it quieter rather than hide it. Still open: keeping the phone awake
(step 4) and which TVs to test with (step 2).

#### 3.3 F1 plan: more cards (planned 2026-12-12; waited for Gate B, now the owner's call: D18)

F1's second half takes the shelf from today's 8 core moves to about 14. It waited for Gate B, which
was to decide whether new moves sit on every shelf from the start or are won from rivals (D13);
since D18 the owner decides that, and when. The motion,
card and tray work below is the same either way; won moves would also need move ownership, an item
of its own. Decided now: a full tray **scrolls sideways**. Still to decide (by Gate B until D18 dropped it; now the owner): the final moves, their
pictures and labels.

**What a move must pass.** Most of it is set by the rig and the rules:
1. **It reads from the front.** A limb's forward swing is depth the viewer can't see, so a forward
   kick, a marching knee or a swimming stroke shows only as a shorter limb. The body leans sideways
   but doesn't bend forward. Hands are circles: no fingers. The arms can't reach the knees.
2. **It stays calm** (I-016): no joint swings more than 120° between the off-beat and the beat, nor
   into the next count, which `Performer` dances mirrored (F1).
3. **It looks unlike every other card on the beat**, so Copy rounds test memory, not guessing.
4. **Children of 4–8 know it**, and the German name is short.
5. **It works on every dancer.** The dino's body covers its upper legs; the girl and the cat
   wear dresses.
6. **It doesn't take a future rival's move** (the penguin's waddle, the gingerbread man's Cookie Hop, the unicorn's Gallop), **nor the
   leap**: one long bound with the legs split, front hooves forward, drawn for the unicorn and kept
   for a later dancer (the owner, 2026-12-24).
7. **It's safe at home:** no high kicks.

Today's 8 all stay at standing height, and none holds its arms out level. Those are the gaps. The
candidates were sketched with the rig's own maths (travel = the largest joint swing in a count,
limit 120°):

| Card | ID | Sides | Verdict | Why | Travel |
|---|---|---|---|---|---|
| ⭐ Hampelmann / Star jump | `starJump` | same | **Take** | An X: arms up and out, legs apart, a small hop; unlike jump's narrow "I" | 105° |
| 🐢 or 🦆 Ducken / Get small | `duck` | same | **Take** | The only low move: knees out, hip down, hands on the head | 90° |
| 💪 Muskeln / Strong | `strong` | same | **Take** | Upper arms level, forearms up: a shape no card has | 75° |
| ✈️ Flugzeug / Airplane | `airplane` | one | **Needs a new shape** (2026-12-24, was Take) | Arms straight and level, banking with a lean; sway's arms are up. The gingerbread man's Cookie Hop (F25) took that shape | 28° |
| 💃 Hüftschwung / Hip bump | `hipBump` | one | **Take** | Hands on the hips, hips out, upper body leaning the other way | 10° |
| 👉 Zeigen / Disco point | `point` | one | **Take** | A straight arm thrusts up and out, the other hand on the hip; wave's arm is bent | 115° |
| 🐦 or 🦋 Flattern / Flap | `flap` | same | Alternative | Arms out like wings, flapping; level arms like Flugzeug, so one of the two | 56° |
| 🦵 Kicken / Side kick | `kick` | one | Alternative | A straight leg out to the side, foot knee-high; close to stomp | 47° |
| 🦒 Riesenschritt / Side lunge | `lunge` | one | Alternative | A big step to the side, knee bent, both feet down; close to step-touch | 65° |

**Recommended: the six "Take" moves, 14 cards in all.** Three are the same on both sides, three
switch sides. They fill the gaps: low, wide, level arms, hands on hips, strength. Left out: the
march (from the front it reads as a weaker stomp), "hands up" (jump without the hop) and swimming
(its strokes go forward, which can't be seen).

**Checks for each dancer** (simulator frames, as for I-029):
- The dino in Ducken: its knees vanish under the belly, so it may look like sitting.
- The dresses in Hampelmann and Ducken.
- The robot: Muskeln must not look like its own robot dance.
- Every one-sided move must read as the same move when mirrored.

**Build order** (branch `feature/f1_more_cards`, test-first, one commit per step):
1. **Spike: drag in a scrolling tray.**
   - The card drag (`CardDrag.swift`, a `DragGesture` with an 8 pt minimum) would swallow every swipe
     that starts on a card.
   - A pure rule in `CardDragState` judges the first movement: mostly upward picks up the card (the
     train is always above the tray); mostly sideways scrolls. The view attaches the drag with
     `simultaneousGesture` and disables scrolling while a card is carried.
   - Prove it on a device (check 7). If it fights, a short press picks a card up from the tray;
     tap-to-fill stays the main way.
2. **AvatarKit.** Add the moves to `MoveID`, `MoveCatalog.standard`, the package's string catalog
   (de and en) and `StandardMotion`. Every dancer shares `MotionSet.standard`, so all ten dance them.
   - `StandardMotionTests.coreMoves` comes from the catalog, so the calm tests cover every new move.
   - Pose tests for each move, and for each one-sided move, that the next count goes the other way.
3. **BeatBauCore: `TrayLayout`.**
   - Always 2 rows. A wide board holds 16 cards.
   - A narrow board keeps today's rules up to 10 cards, then scrolls, showing 4 columns and a peek of
     the next.
   - Cards fill column by column, so today's 8 keep their places, then the dancer's own move, then
     the new ones.
   - Tests for 8–17 cards.
4. **App.** `MoveTrayView` scrolls like the dancer picker (`.viewAligned`, not lazy, so VoiceOver
   and the UI tests reach every card). The battle tray uses the same arrangement (a rematch offers
   every core move).
5. **UI tests:** swipe and tap a new card; drag one up from a scrolled tray.
6. **Docs:** ARCHITECTURE §4.7, §8, §11, §12; README; device checks for each new move on every
   dancer, and for scroll versus drag on the smallest iPhone.

Saved routines need no change: an older build shows a new move as a "?" card (I-001).

#### 3.4 F21–F22 plan: worlds (D16, 2026-12-16)

Planned on 2026-12-16; the plan, the architecture and the open questions are in
`docs/worlds_plan.md`. In short: each world is a champion (a dancer with one special move, and
the world's boss), a backdrop and a world sound. A world starts asleep; each stop the child passes
(meet the champion, Copy, Groove, later Fix-it or Show) brings back a layer of its music and
picture (**replaced by D20, 2026-12-20: a world is whole from the start, and nothing wakes**); the
finale is the Dance-Off with the champion, who is locked until beaten and then joins
the crew. Stars count hints and retries and never open anything. Worlds open in order: Jungle
(Rex, F14, built), Ice (the penguin, F15, built), Candy (the gingerbread man, F25, built),
Clouds (the unicorn, F16, built), then the Big Stage. Space waits for the robot decision, postponed
(the robot stays a starter).

In the alpha since 2026-12-16 (the owner's call): the public TestFlight (R8) waits for the first
two worlds, the jungle (Rex) and Ice (the penguin, F15), so families play a path with a next world
on it. (Gate B, moved later to be judged on that build, is dropped: D18.) Candy (F25)
joined the alpha on 2026-12-24 (D21), and Clouds (F16) the same day (D23); the Big Stage comes after it. Steps: `docs/worlds_plan.md` §7.

**Since D17 (2026-12-19):** the app opens on an overworld of islands, the studio (home), every
world in order and one foggy island beyond, and a world's island opens its map (F23). Every world
ends in the dance-off and has a Show level (F24); its other levels are musical challenges that
can differ by world. F23 comes before the public TestFlight, and since D19 (2026-12-20) F24 does
too: the child making dances is the core. Gate B is dropped (D18). Plan:
`docs/worlds_plan.md` §11.

### Release items the alpha needs

| ID | Item | Size | Status | Notes |
|---|---|---|---|---|
| R1 | Privacy manifest (`PrivacyInfo.xcprivacy`) and the "Data Not Collected" label | S | open | |
| R3 | Accessibility: VoiceOver walk-through, Reduce Motion (the full spin), contrast | M | open | The picker's hop and pop already respect Reduce Motion |
| R4 | Localization: German and English completeness check | S | open | |
| R5 | App icon and launch screen; since 2026-12-24 also the store and Facebook graphics | S | **built** on `chore/r5_app_icon`, waits for a look on a device | Bau between the dog and the cat in a wagon of the beat train (the owner's pick of six ideas), in light, dark and tinted. A script draws it from the app's own dancers and colours, `Tools/BrandKit` (`swift run brandkit`), with the App Store's header, search and universal pictures, Google Play's icon and feature graphic (for later: there is no Android app), Facebook's cover, profile picture and link preview, and the name in letters of its own (Apple's system font may not be used for artwork). No emoji and no champion in any of them. The launch screen is the splash's cream. Listing screenshots stay in R7, the tvOS icon in F17 |
| R7 | App Store Connect: the app record, name, age rating, export compliance (no encryption), TestFlight test information (beta description, feedback email, privacy policy) | S–M | open | Your accounts. Kids Category listing text and screenshots wait for the App Store stage |
| R8 | **Public TestFlight**: upload, Beta App Review, public link, a round with families (device check 10) | M | open | Waits for M1, F8, F1's sided moves, F2, F14, F18, R1, R5, R7, F22, F21 and F15 (D16: the jungle and Ice), F23 (D17: the overworld), F24, F19's first set and F9's step 4 (D19), F25 (D21: Candy) and F16 (D23: Clouds), with I-030 and I-032 (no `medium` issue open) (not F1's more cards or F3: D13, D19). The families keep a diary for 1–2 weeks, then a short call (`docs/quest_plan.md` §3.8). At least five families (D19: 5–10), mostly with children aged 5–8, some with a younger sibling. The observation sheet takes M4's open questions and asks who played, their ages, and whether a grown-up danced too (D19) |
| R9 | Repository visibility settled before more work goes public | decision | open | D6. The repository is public today |
| R10 | CI reliability: require the checks on `main`; self-hosted runner if queues keep blocking | S | in progress (merged so far: #23, #24, #27, #44): docs-only skip **built** on `chore/r10_skip_ci_for_docs`; queue on `main` **built** on `chore/r10_ci_queue_on_main`; required check **set** (2026-12-09); one Mac per run and the retry **built** on `chore/r10_one_mac_per_run`; one warm simulator **built** on `chore/r10_warm_simulator` | D7. A pull request that changes only docs (Markdown files, `docs/`, `issues/`) skips the Mac stages; pushes to `main` still run everything. On `main` a started run always finishes and only the newest waiting merge runs next (before, every merge cancelled the run before it, and on 2026-12-09 no run on `main` finished). One check, **CI passed**, sums up the stages: it is required on `main` for everyone but the owner, who can still merge without it to test locally (ruleset "main: CI passed": only GitHub Actions' check counts, branches need not be up to date, the repository admin role may always bypass). Workflow runs of pull requests from outside contributors wait for the owner's approval (fork setting "all external contributors"). GitHub's Xcode 27 pool often has no machine: a job that gets none in 15 minutes is cancelled ("not acquired"); 11 of 139 requests from 2026-12-07 to 12-09. So one Mac job runs every stage (one request per run instead of three or four), and `retry-no-mac.yml` re-runs a job that got no machine once. The integration and UI tests share one simulator, booted once before them, with no parallel clones: on a cold simulator the first UI test's app launch, or the test runner, timed out twice on 2026-12-10. A self-hosted runner only if queues keep blocking |
| R11 | Xcode project on Xcode 27.2's recommended settings | S | **built** on `chore/r11_xcode_recommended_settings`, merged in #32 | Accepted Xcode's "Update to recommended settings" so it stops proposing them and the project file no longer shows as changed in every checkout: `LastUpgradeCheck` 2720; `STRING_CATALOG_GENERATE_SYMBOLS` (Swift symbols for string catalog entries; nothing uses them yet, the generated file is empty) and `CLANG_ANALYZER_LOCALIZABILITY_NONLOCALIZED` (an analyzer check for Objective-C and C only, which BeatBau doesn't have), both project-wide in Debug and Release. No change in behaviour; the app builds for the simulator. When the local Xcode changes again, accept its recommended settings the same way |
| R12 | Agent context for Gemini: `GEMINI.md`, so Gemini CLI works by the same rules as Claude | S | **built** on `chore/r12_gemini_md`, merged in #40 (with #41 and #43) | Added 2026-12-13 on the owner's request, to bring in Gemini to evaluate and support the project. `GEMINI.md` imports `CLAUDE.md` and, through it, `.claude/project.md`, so the rules live in one place. It carries two include forms: Gemini CLI's `@file.md` and Antigravity CLI's (`agy`) `@[label](path)` (added the same day); each tool ignores the other's; `GEMINI.md` adds only how to work next to Claude: check open pull requests, branches and worktrees first, one agent per item, propose IDs, no commits without the owner, reviews change no files. Since the same day Gemini edits too, by the same workflow as Claude: its own branch per item, approval before code, tests and kept docs in the same commit, the local checks before the push. `CLAUDE.md` gained the same check for Claude |

## 4. MVP (done)

The MVP was a complete app on our own devices: a child builds an 8-count dance from picture
cards, watches their dancer perform it in sync with the music, and dances along in "Jetzt du!".
No accounts, no network, no tracking, no scores or failure; saved work is never lost.
(Since F11 every launch starts with an empty train; keeping dances is F4.)

| Item | Pull request |
|---|---|
| Proof of concept: studio, beat train, card tray, dancer, sample-accurate sync, Jetzt du! | `main` (initial) |
| Phase 0: project context, architecture doc, device-check sheet, bundle ID final | #1 |
| AV-1: AvatarKit package (dancer behind the `StageCue` contract); unknown moves no longer wipe a save | #1 |
| CI on GitHub Actions | #1 |
| AV-2 + A: app-wide dancer, versioned save files, launch-time migration, unreadable files kept | #2, #4 |
| Review findings I-001 to I-011 resolved; `issues/todo.md` tracker | #2, #4 |
| B: a cancelled drag no longer leaves the card floating (I-012) | #3 |
| C: calls, unplugged headphones and audio resets handled (I-013) | #5 |
| Simplified controls: Repeat + Play, count-in always on, routine format v2 | #6 |
| Audio session activated off the main thread (I-014, **device confirmation pending**: M1.2) | #7 |
| BeatBauCore package; unit tests on the Mac, simulator only for integration; two-stage CI | #8 |
| R6 UI smoke tests: build → play → Jetzt du! → relaunch restores; in CI on `main` and on demand | #11 |
| F6 avatars: a boy, a girl, a dog and a cat next to Bau, in a scrolling dancer picker; six shared colours; a hop, pop and haptic on pick, and on picking a move card | #12, #13 |
| F7 clear all, with an undo until the next change | #12 |
| `CLAUDE.md` with branch naming; the shared `BeatBau` scheme tracked | #13 |

## 5. Later (after the alpha)

| Item | Stage | Why later |
|---|---|---|
| F4 routine gallery: save and load dances locally on the phone (several saved routines) | App Store | New routine format (v3, a list); also the place to offer kept copies back. Asked for on 2026-12-09; matters more since F11, because every launch starts with an empty train |
| F5 art: character and card art, or polished shapes | App Store | Needs D4 |
| F20 **two-beat moves**: the music stays at 90 BPM, but certain moves last two beats, so a young child can follow (added 2026-12-12, owner's idea after the first test with 3-year-olds) | **Built and merged: the wave, the shake, the jump and the spin are long cards, and battles hold long cards** (#46, #47, #49, #51, 2026-12-14 and 15); step-touch waits for the move-hold test. **Wave first, built** on `feature/f20_two_beat_wave` (2026-12-14, merged in #46; the hands swap again in #47), before the move-hold test, on the owner's call: in their experience the wave is too short for children. **Shake long too** (2026-12-14, `feature/f20_long_shake`, merged in #49, owner's call after reviewing "all moves long"): a shake keeps going, and the robot dance, which stands in with it, is long with it. All moves long was rejected: the train would hold four moves, claps and stomps would leave the beat the Quest judges, and Rex's phrases use jump and spin. Spin and jump come next, once a battle phrase can hold a long move (spin also needs a one-turn-over-two-beats animation, jump a landing); clap, stomp and sway stay one beat; step-touch waits for the move-hold test. **Spin and jump long, battles with long cards** (2026-12-15, `feature/f20_long_spin_jump`, merged in #51, owner's call): the spin turns once over its two counts, a quarter turn per half-beat; the jump goes up on its first count and lands with a "ta-da" (knees bent, arms out wide) on its second. A rival's phrase is written as cards in order and laid on the bar with long cards on pairs (`PhraseLayout`); a long card that would start on count 2, 4, 6 or 8 is refused (`RivalScriptError.misaligned`), and round 1 must open with two one-count cards for the intro. The battle's tray offers long cards with their two-wagon mark; the answer train and Rex's row show a long card one wide wagon or card; a shorter phrase after two misses ends on a whole card. Rex's rounds, with fewer cards (owner's choice): 1 stomp clap stomp clap (twice), 2 (drum) stomp clap stomp clap · jump · spin, 3 jump · stomp clap · spin (four cards on six counts) | The positioning research (2026-12-12) found 90 BPM isn't too fast. It is slower than a 3-year-old's natural beat (about 120 BPM), and slowing down is what young children find hardest. What's too fast is a new whole-body move every 0.67 s. Candidates for two beats: the big moves that take time to do and land (spin, jump; later Hampelmann and Ducken from F1); small ones (clap, wave) stay one beat. **Approach decided (D15, 2026-12-14): a long card over two wagons.** A two-beat move is one card on a fixed pair of counts, 1–2, 3–4, 5–6 or 7–8, so it always starts on a strong beat and never wraps on the 4-column iPhone train. In the tray it carries a small two-wagon mark (no words). A tap fills the first free pair; with no free pair the train shakes, as when it is full. Tapping or dragging it removes or moves the whole card, so there is never half a move. A dragged long card snaps to the pair under the finger (over count 2, pair 1–2 lifts), so a drop always lands on a pair and is never refused. Dropped on a filled pair, the cards swap: the long card takes the pair, and the cards that were there go where the long card came from, so no card is lost (iron rule 5); when they don't fit there (a one-count card dropped on a long card whose other half has no room) nothing moves and the card goes back. From the tray it replaces the pair's cards, as a tray card dropped on a filled count replaces it today. The pair lights for both beats, with two dots on the card that fill one per beat (the move-hold test checks whether children notice them; if not, they go), and VoiceOver reads "Spin, counts 1 and 2". The routine stores placements (start, one or two counts, move) and derives the eight counts from them, so `CopyCheck`, `AnswerTrain` and the drum keep reading counts. `routine.json` stays v2: `placements` is an optional field and the counts are still written, so an older build shows the long card as two cards and loses nothing (§9 in `docs/ARCHITECTURE.md`). The cue tells the dancer which count of a long move it is on and how long the move is, so it keeps one side for both counts and switches sides once per move: a long wave waves one hand twice, and the next wave the other hand, as two one-count waves did (owner's choice, 2026-12-14, on `feature/f20_waves_alternate_hands`; first built with every long wave on the same hand). A spin turning once over two beats needs keyframes of its own, when spin becomes long. A battle's tray leaves the long cards (wave, shake) out, and a rival's phrase can't hold a long move yet: phrases are danced count by count. Research (2026-12-14) supports a wide card for a long move: music teachers draw a long note across two beat spaces, and 4–10-year-olds judge a longer shape as lasting longer. **The move-hold test adds three questions:** do children read the wide card as a longer move, do they try to put it on counts 2–3, and does a routine of mostly long cards fix "too fast" for 3-year-olds? For ages 2–4 the research favours half-time for the whole routine, so Rex's phrases for young children use long moves, and a "slow" switch for the whole routine stays open until the test |
| F17 **Apple TV app**: BeatBau on the Apple TV itself, played with the Siri Remote (tvOS 27: Apple TV 4K 2nd generation and later), from the same target and bundle ID | After the alpha, if F9's evaluation goes well | See below. D14: AirPlay (F9) first |
| F16 **avatars with special moves**: each with a move of its own (F14, the dino, moved into the alpha: D13; F15, the penguin: D16; F16, the unicorn: D23) | **All in the alpha now** | See below. D12: the order was to be taken from what families ask for; after D13 each is a rival to win; F16's row is in §3 |
| D8 skin tones and hair for the boy and the girl | App Store | Recommended before the App Store: children should find themselves |
| R2 Kids Category: age band; parental gate only with purchases or links out | App Store | D2, D5 |
| R7 (rest): Kids Category listing text and screenshots | App Store | D2 |
| D: endless loop (∞ repeat) | — | Skipped on 2026-12-07; the format already allows it (lenient repeat count) |
| "Super premium" purchase | The owner's call (it waited for Gate B, which D18 dropped) | Designed (`docs/ARCHITECTURE.md` §5); needs StoreKit and a parental gate. Earned unlocks come first, with F18 (D13). After D13 the proposed model is a free first world and one unlock for the rest (`docs/pivot_strategy.md` §6) |
| Sharing dances | After the App Store | Designed (`docs/ARCHITECTURE.md` §6) |
| Longer keyframe tracks, iCloud for earned progress | Polish | |

### F14–F16 — Avatars with special moves (after the alpha, D12)

**F14, the dino, moved into the alpha on 2026-12-10** as the first Quest rival (D13; its row is in
§3). **F15, the penguin, followed on 2026-12-16** as the champion of the second world, Ice (D16;
its row is in §3). **F16, the unicorn, followed on 2026-12-24** as the champion of Clouds, the
fourth world (D23; its row is in §3).

Every new avatar comes with a **special move** of its own; the robot's (F13) is the first, in the alpha.
How special moves work is already designed and in AvatarKit (`docs/ARCHITECTURE.md` §4.7): the
move belongs to one avatar and names a core **fallback**; the tray shows the current dancer's
special cards next to the core ones (already built); any other dancer dances the fallback. A
routine never changes when the child switches dancer.

| ID | Item | Size | Status | Notes |
|---|---|---|---|---|
| F16 | **The unicorn**, with its own move | M | **built**, with its world (§3, D23) | Standing up on the shared skeleton, with a horn, a mane and a tail. 🦄 "Galopp" / "Gallop": skipping hops with one knee high. Fallback: jump |

### F17 — BeatBau as an Apple TV app (after the alpha, D14)

Researched on 2026-12-10; the research, the plan and the open questions are in `docs/apple-tv.md`.
In short: Apple TV as a second destination of the existing app target, with the same bundle ID
(one purchase for both), and tvOS 27 at least (Apple TV 4K 2nd, 3rd and 4th generation).
AvatarKit and BeatBauCore already build for tvOS unchanged. The app needs TV screens driven by
focus and the Siri Remote ("tap fills", F8, becomes "click fills"), saving to `UserDefaults`
(tvOS keeps no files for good), a layered tvOS icon and Top Shelf image, and a sync check on a real
TV. Size M–L. Waits for the alpha and for F9's evaluation on real TVs (D14): it goes ahead only if that goes
well. It may share F9's TV pictures.

(F9, the TV over AirPlay, moved into the alpha on 2026-12-10, D14; its plan is
`docs/airplay-tv.md`.)

## 6. Decisions

| ID | Decision | Recommendation or outcome | Status | Blocks |
|---|---|---|---|---|
| D1 | Which of F1–F5 are in the MVP | Replaced by D9 for the alpha | **Closed** 2026-12-08 | — |
| D2 | Kids Category age band: 5 and under, 6–8, or 9–11 | 6–8: building an 8-count and dancing along fits that age; the icon-only UI also works for younger children | open | R2 |
| D3 | iPad: a designed layout, or "it works" | "It works" for the alpha (it already shows one row of eight) | open | — |
| D4 | Art: an artist, or polished shapes | Your call. **For R5 only (2026-12-24): polished shapes**, the app's own drawings; open for F5, the character and card art | open for F5 | F5 |
| D5 | Launch price | Free with the starter dancer, no purchases (no parental gate needed, less App Review risk). After D13: no purchases until Gate B; since D18 (Gate B dropped) when purchases come is the owner's call. The proposal stays a free first world and one unlock for the rest (`docs/pivot_strategy.md` §6) | open | R2 |
| D6 | Repository public or private | Private, before more work lands, and before the public TestFlight link | open | R9 |
| D7 | CI machines: GitHub-hosted only, or also a self-hosted Mac | GitHub-hosted for now; revisit if queues keep blocking merges | open | R10 |
| D8 | Skin tones and hair: the boy and the girl have one each for now. Offer a choice? | Yes, a skin-tone row in the dancer picker, before the App Store. A new optional field in `dancer.json` (no version bump, §9) | open | — |
| D9 | The MVP is done; the next stage is an **alpha on a public TestFlight link**, with F8, F1, F2, F3, M1 and the release items in §3 | Decided by you | **Decided** 2026-12-08 | §2 |
| D10 | TV casting: AirPlay only, or also Chromecast | **AirPlay only**: built into iOS, no third-party code (Chromecast needs Google's Cast SDK, which breaks the "no third-party code" rule). After the alpha; brought into the alpha by D14 | **Decided** 2026-12-08 | F9 |
| D11 | Studio tempo: 100 BPM felt rushed for children | **90 BPM** (29,400 frames per beat at 44.1 kHz, so the whole-frames rule holds), tried on the simulator against 84 and 100; together with calmer moves (I-016) | **Decided** 2026-12-08 | F3, I-016 |
| D12 | Avatars with special moves (F13–F16): in the alpha, or after it | F13 in the alpha (you asked for it now); F14–F16 **after the alpha**, one at a time, the order taken from what families ask for. **Amended by D13 (2026-12-10):** F14, the dino, is in the alpha as the first rival | **Decided** 2026-12-09 | F13–F16 |
| D13 | The direction after the MVP: children found the studio repetitive. Pivot, and to what? | **Dance-Off Quest** (`docs/pivot_strategy.md`, approach ①; plan `docs/quest_plan.md`): a child battles rivals in short call-and-response rounds and wins their dancers and moves; the studio stays as the place to use them. **The principle "no scores, no levels, no failure" is replaced by:** *goals and progress, never a failure screen; BeatBau judges memory and keeping the beat, never the child's body or taste.* With it, as recommended: the dino is the first rival (F14 into the alpha) and is locked until beaten; the slice (F18) ships in the public TestFlight; F1's more cards and F3 wait for Gate B; Groove uses one big drum pad; families report in a diary (nothing leaves the device) | **Decided** 2026-12-10 | M4, F18, F14 |
| D14 | The TV: the iPhone on the TV over AirPlay (F9), a native Apple TV app (F17), or the Apple TV app with the iPhone as its controller | **AirPlay first**, as F9 in the alpha; the Apple TV app after the alpha, if F9's evaluation on real TVs goes well (F17, `docs/apple-tv.md`); the iPhone as a controller is not planned (it needs the home network, iron rule 4) | **Decided** 2026-12-10 | F9, F17 |
| D15 | F20: how a move lasts two beats: a long card over two wagons, a "slow" switch for the whole routine, or the same card on two counts | **A long card over two wagons**, on fixed pairs of counts (1–2, 3–4, 5–6, 7–8), stored as placements in `routine.json` v2 (an optional field, so no new version), which still writes the eight counts for older builds. Built for the wave first (2026-12-14, #46), then the shake (#49), the jump and the spin (#51). Rejected: the same card on two counts (a tap that suddenly adds two cards would confuse children) and a slow switch for everything (it slows claps too and changes the music's bar). The switch stays open for 3-year-olds after the move-hold test | **Decided** 2026-12-14 | F20 |
| D16 | Worlds: how a world's character becomes the child's, in which order worlds open, the robot, and where worlds live in code | **The champion is locked until beaten in its world's finale, then joins the crew** (the owner's call; the positioning research's hybrid, with free starters and no lock for young children, was weighed and not taken). The champion is the world's boss. **Worlds open in order**, each when the previous champion is beaten. **The robot: postponed**; it stays a starter and the space world waits. **A package of its own, WorldKit**, next to AvatarKit, for how a world looks and sounds; the rules stay in BeatBauCore (`docs/worlds_plan.md`). **Timing: the worlds go ahead now, and Gate B moves later** (the owner's call; the recommendation was to wait for Gate B with F21). **The public TestFlight (R8) waits for the first two worlds, the jungle and Ice** (F15, the penguin, joins the alpha as Ice's champion), so Gate B is judged with them | **Decided** 2026-12-16 | F21, F22, R8 |
| D17 | Now that there are worlds: the first screen, a world's levels, what shows beyond the last world, and when | **An overworld of islands is the first screen:** the studio as the home island, every world in order, one foggy island beyond the last; a world's island opens its map (F21). **Every world ends in the dance-off and has a Show level** (F24); its other levels are musical challenges that can differ by world. Built before the public TestFlight. Rejected: one long path through every world (every map rebuilt as one scroll) and the studio first with a bigger map button (the quest stays a side door). Plan: `docs/worlds_plan.md` §11 | **Decided** 2026-12-19 | F23, F24, R8 |
| D18 | Gate B (`docs/quest_plan.md` §3.9): the family test that was to decide what comes after the Quest slice | **Dropped** (the owner): it can't be run, so the rollout goes ahead without it. What waited for it (F1's more cards, F3, the worlds after the alpha, purchases) is now the owner's call. The documents that waited for Gate B say so, on `docs/d18_no_gate_b` | **Decided** 2026-12-19 | F1, F3 |
| D19 | What the alpha holds before the public TestFlight, now that the worlds and the overworld are built, and in which order | **The creative core comes first** (the owner): children make their own dances, get creative, and dance along with their dancer or watch it dance; the worlds, the quest and the sounds serve that. So **R8 waits for F24** (the Show level: the child choreographs in every world), for **a first set of F19 sound effects**, moved into the alpha (the card's pop, the drum's thump, the wobble's boing, the win's cheer), and for **F9's step 4** (the phone stays awake while a TV shows BeatBau). Already in the alpha and unchanged: F2, I-030, I-032, M1, R1, R3, R4, R5, R7, R9. **Then the alpha's scope is frozen:** no new world, F1's more cards, F3 or purchases before R8. **Order:** the code, then the device checks, then the release items, then R8 with 5–10 families (§7). M4 is rescoped onto R8's observation sheet; F3 is reframed as tempos per world. Rejected: R8 with the overworld alone and the Show level after it (the owner: Show is needed for the core); a third world before R8. Still the owner's call: how long the code and the polish may take before R8, D4 for the alpha's icon (recommended: polished shapes, an artist decided after R8), who finds the families, and whether R8 tries a spoken prompt for the grown-ups (recommended: ask in the diary whether a grown-up danced, decide after R8) | **Decided** 2026-12-20 | F24, F19, F9, F2, F3, M1, M4, I-030, I-032, R5, R8 |
| D20 | How a world sounds and looks when a child enters it, now that it has a Show beside its path (F24) | **Whole from the start** (the owner, 2026-12-20, on seeing the jungle grey and quiet at its Copy stop and on its practice field): an open world shows its whole backdrop and plays its whole band at every stop, in its Show and in the finale. Nothing wakes any more: the stops earn ticks and stars, the Show a tick, the finale the champion. A world not open yet stays grey and still on the maps, its calm lock (D16). Replaces F21's waking world (asleep with only its kick drum, a layer per stop). Rejected: a living start with extras to win (colour, drums and bass from the start; the melody from the Show and the sparkle from the finale). Built on the F24 branch | **Decided** 2026-12-20 | F21, F24 |
| D21 | A third world before the public TestFlight, though D19 froze the alpha's scope | **Yes, Candy, now** (the owner, 2026-12-24): F25, the gingerbread man and his world. It amends D19's "no new world before R8" for this one world, so R8 waits for it too; the rest of the freeze stands (F1's more cards, F3, purchases). Candy keeps to Copy, Groove, the Show and the dance-off; Fix-it, which `docs/worlds_plan.md` had arrive here, stays a candidate for later. Clouds with the unicorn (F16) follows Candy; its gallop, one knee high, needs a look that isn't the stomp's. Weighed and not taken: the unicorn first | **Decided** 2026-12-24 | F25, F16, F1, R8 |
| D23 | A fourth world before the public TestFlight, after Candy (D21) | **Yes, Clouds, now** (the owner, 2026-12-24): F16, the unicorn and its world. It amends D19's "no new world before R8" once more, so R8 waits for it too; the rest of the freeze stands (F1's more cards, F3, purchases). The unicorn: a rainbow mane and a bigger horn (not a mane in the chosen colour), and it prances; the long leap, also drawn, is **kept for a later dancer**. Clouds keeps to Copy, Groove, the Show and the dance-off. Groove passes with 5 of 8 beats, not the 6 of the worlds plan, until the drum gets a gentler round (I-030). The unicorn and Clouds ship together: beating it there is how a child wins it. (D22 is the story's, planned with F26.) | **Decided** 2026-12-24 | F16, F1, I-030, R8 |

## 7. Order of work for the alpha

1. **Now, in parallel:** M4 the paper test (you, with families) · F14 the dino (me; AvatarKit
   only, so it doesn't wait for Gate A) · F9's evaluation on a real TV (you; built, §3.2, D14) ·
   M1.1 device checks on the 12 Pro and 13 (you) · D6 repository visibility (you) · R1, R4, R10
   (me; independent of features).
2. **After Gate A (M4):** F18 the Quest slice, then F2. One branch and pull request each. R5
   alongside (D4 decides the art). F1's more cards and F3 waited for Gate B (D13; since D18 the
   owner's call).
   **Changed 2026-12-10:** F18's first two steps were built before Gate A, on its branch:
   `PerformancePlayer`, the studio's playback taken out of `StudioStore` so the battle can share
   it, and the battle's rules as pure values in `BeatBauCore/Quest` (`Battle`, `RivalScript`,
   `AnswerTrain`, `CopyCheck`, `GrooveJudge`, `Stars`). They hold up whatever Gate A decides:
   ③ Dance Code, the fallback, reuses the answer train, the Copy check and the stars. Nothing a
   child sees changed. The same day, on the owner's go-ahead, step 3 followed, still before Gate
   A: progress in `quest.json` and avatar ownership, with the dino locked until Rex is beaten.
   That one only holds if Quest goes ahead; it stays on the branch, whose pull request waits for
   the whole slice (`docs/quest_plan.md` §3.3), so `main` keeps the dino open to every child
   until then. Step 4, the battle's store (`BattleStore`), and step 5, its screens and TV picture,
   followed the same way, then step 6, the UI tests. On 2026-12-11, after the owner's play-test,
   step 7's docs followed, and the owner merged the slice (#34), so `main` now locks the dino until
   a child beats Rex. Left: the device checks 31–35; Gate A (M4) is still open.
   **Changed 2026-12-16 (D16):** the worlds go ahead before Gate B, which moves later: F22
   (WorldKit and places), then F21 (the worlds), with F15 (the penguin) in parallel,
   `docs/worlds_plan.md` §7; R8 waits for the jungle and Ice, so families play the worlds and Gate
   B is judged on that build. F1's more cards and F3 still
   wait for Gate B.
   **Changed 2026-12-19 (D17, D18):** the overworld (F23) comes next, then the Show level (F24);
   R8 waits for F23, and whether it waits for F24 is open (`docs/worlds_plan.md` §11.7). Gate B
   is dropped: what waited for it is now the owner's call.
   **Changed 2026-12-20 (D19):** F23 is merged (#65). From here to R8, in this order: **the code**,
   F24 (the Show level), I-030's gentler drum, F2, F19's first set of sounds, F9's step 4 and I-032;
   **then the devices**, M1.1 to M1.4 on the three iPhones and a TV, which also tune I-030's touch
   delay (checks 32–33); **then the release items** (step 4 below), D6/R9 before the public link;
   **then R8** with 5–10 families. Nothing else joins the alpha before R8: no new world (Candy and
   Clouds come after it), no more cards (F1), no tempos (F3), no purchases (D5). What the families
   show decides those.
   **Changed 2026-12-24 (D21):** Candy (F25), the third world, is built first and joins the alpha;
   the rest of the order and of the freeze stands.
   **Changed 2026-12-24 (D23):** Clouds (F16), the fourth world, follows Candy, also before R8;
   nothing else changes.
3. **After M1.1:** M1.2, M1.3 and M1.4.
4. **Last:** R3 accessibility pass over the finished features, R7 in App Store Connect, then R8:
   upload, Beta App Review and the public link. That's the alpha.

## 8. How work is done

- Each item gets its own branch, named after its ID (`CLAUDE.md` §4), and a pull request into
  `main`; CI must pass (unit stage on the Mac, then the simulator stage).
- New code goes into `Packages/BeatBauCore` unless it needs iOS; the dancer stays in AvatarKit.
- Defects and review findings go into `issues/todo.md`; architecture changes into
  `docs/ARCHITECTURE.md`; this file tracks stages, scope, order and status.
