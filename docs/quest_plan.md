# BeatBau — Dance-Off Quest: paper test and vertical slice

> Plan, 2026-12-10. **Status: decided; F18's steps 1–7 built before Gate A and merged (#34), the
> device checks 31–35 left; Gate B dropped by D18, 2026-12-19, §3.9** (§3.3, on `feature/f18_quest_vertical_slice`; `docs/ROADMAP.md` §7). It follows `docs/pivot_strategy.md`
> (approach ①). The decisions in §1 were accepted on 2026-12-10 as recommended, and the roadmap
> tracks them: **D13** (the direction and the new principle), **M4** (the paper test) and
> **F18** (the slice); F14, the dino, moves into the alpha (`docs/ROADMAP.md`).
> Code paths refer to `main` as of `fee3832`.

## Summary

| Step | What | Who | Time | Code |
|---|---|---|---|---|
| **0. Decide** | D13 and the six decisions in §1 | you | **done** 2026-12-10 | none |
| **1. Paper test (M4)** | 3–5 children, 20 minutes each, printed cards, a parent plays the rival, today's app plays the music | you, with families | 1 week | none |
| **Gate A** | Go / adjust / stop, from the paper test (§2.6) | you and me | — | — |
| **2. Vertical slice (F18)** | One rival (the dino), Copy + Groove rounds, win → the dino and its move are yours, progress saved | me | **4–5 weeks** (the dino in parallel) | yes |
| **Gate B** | Continue Quest / fall back to Dance Code / stop, from 1–2 weeks of families playing the slice (§3.9). **Dropped** (D18, 2026-12-19): it can't be run | you and me | — | — |

The slice estimate is up from the pivot doc's 3–4 weeks. Reading the code showed two pieces of
groundwork: a shared playback helper (§3.3, step 1) and the first earned avatar, which brings the
ownership model to life (§3.3, step 3).

---

## 1. Decisions before anything starts

All six were **accepted as recommended on 2026-12-10**; the last column is now the outcome.

| # | Decision | Options | Decided (2026-12-10) |
|---|---|---|---|
| **D13** | The direction, and what replaces "no scores, no levels, no failure" | Keep the rule / replace it | **Replace it:** *"Goals and progress, never a failure screen. BeatBau judges memory and keeping the beat, never the child's body or taste."* Touches the README, `CLAUDE.md` §1, `.claude/project.md`, `ARCHITECTURE.md` §1 and §5 ("earning never judges the dance") |
| Q1 | The slice's rival | **Dino** (F14, pulled forward: the roadmap's D12 had it after the alpha) / **robot** (exists, no new art) | **Dino.** The reward must be something new; the robot is already everyone's. F14 is AvatarKit-only, so it is built in parallel |
| Q2 | Is the dino locked for new players? | Locked until beaten / everyone has it | **Locked.** Otherwise there's no reward. This makes the dino the first *earned* avatar (`ARCHITECTURE.md` §5). The picker shows it calmly, as a silhouette with no nudge |
| Q3 | Does the slice ship in the public TestFlight alpha (R8)? | In the alpha / a later round | **In the alpha.** Families testing a studio we already know doesn't hold them teaches little. Pause F1's "more cards" and F3's extra tracks until Gate B (since D18, dropped: the owner's call); keep F2 (the rival needs reactions) |
| Q4 | What the child taps in Groove | One big drum pad / the lit card | **The drum pad** (≥ 120 pt): aiming at a moving card is hard at 5. The paper test checks this |
| Q5 | How we measure, given nothing leaves the device | A parent diary and a call / a local stats screen in TestFlight builds | **The diary first.** Add a local stats screen (shown to the parent, shared only by the parent) if the diaries are too thin |

---

## 2. Paper test (M4)

> **Rescoped by D19 (2026-12-20).** Building F18 and the worlds overtook the paper test and Gate A.
> The questions below that are still open (1, 4 and 5: Copy without reading, phrase length by age,
> how the wobble and the hint feel) go on the observation sheet of the public TestFlight's family
> round (R8), with who played, their ages and whether a grown-up danced too.

### 2.1 What it must answer

1. Do 5–8 year-olds understand **Copy** (rebuild the rival's dance) without reading and after a single demo?
2. Do they understand **Counter** (answer each move with its opposite)? If not, Counter leaves the design.
3. **Is it fun?** Do they ask for a rematch, for "one more", for the next rival?
4. **Difficulty:** which phrase length works at which age: 4, 6 or 8 counts?
5. **No failure screen:** do the wobble, the hint and the retry feel fine, or frustrating?
6. **Reward:** do they care about winning the dino and its move?
7. **Parents:** would they pay for more rivals, how much, and what worries them?

### 2.2 People

- **3–5 children aged 5–8**, ideally one each of 5, 6, 7 and 8, plus one sibling pair (to see
  whether siblings battle each other on their own).
- One parent per child, who has seen the script for 10 minutes beforehand and plays the rival.
- **Privacy:** written notes only, no photos or videos of children; ask the parents' consent
  for the notes; first names or initials only.

### 2.3 Materials (about €10 and an hour to make)

| Item | Detail |
|---|---|
| Move cards, 3 sets (rival, child, spare) | The 8 core moves as the app shows them: emoji + German label, A6, printed on card. 👏 Klatschen, 🦘 Springen, 🌀 Drehen, 🦶 Stampfen, 👋 Winken, 🌊 Wiegen, 👣 Schritt-Tipp, 🫨 Schütteln *(copy the exact emoji and labels from the app's tray when printing)* |
| The prize card | 🦖 "Brüllen" / "Roar" (F14's proposed card), in a gold frame |
| Two beat trains | A strip of 8 numbered boxes per player, A3, or tape on the floor |
| Counter chart | The four opposite pairs, as pictures: **jump ↔ stomp** (up/down), **shake ↔ sway** (fast/slow), **wave ↔ clap** (open/together), **spin ↔ step-touch** (turn/step). *These pairs are a guess; the test is what finds out* |
| The rival | A dino hand puppet, hat or mask for the parent. Playing a character matters more than the prop |
| Music and a dancer | **Today's app** on a phone: the parent builds the rival's phrase on the beat train and plays it, so the count-in, the beat and a dancer performing it are all real |
| Stickers | One "Rex joined your crew" sticker per child |
| Observation sheet | §2.5, one per child |

### 2.4 Script (20 minutes)

1. **Meet Rex (2 min).** "This is Dino Rex. Rex says nobody can dance like him. Shall we show him?"
   Show the gold Roar card: "If you win, Rex joins your crew and teaches you his roar."
2. **Copy (6 min).** Rex lays 4 cards on his train, the parent enters them in the app and plays
   them; the phone's dancer performs them, and Rex dances along. Rex's cards are turned face
   down. The child rebuilds the dance on their own train from their card pile. To check, the
   parent enters the child's answer and plays it. Right: Rex wobbles, amazed ("Wow!"). Wrong: Rex
   does a funny wobble, turns his first card face up as a hint, and they go again.
   Then 6 counts, then 8, as long as it stays fun. Note the longest phrase rebuilt without a hint.
3. **Counter (5 min).** Show the opposites chart once and do one example together. Rex plays one
   card at a time; the child answers with its opposite. Each right answer knocks Rex over (the
   parent hams it up). Six moves, then hide the chart for the last two.
4. **Groove (3 min).** The phone plays an 8-count; the child claps or taps the table on every
   beat while the dancer dances. Rex is "the judge" and cheers generously. *Paper can't test
   touch timing; this only shows whether keeping the beat is fun and doable.*
5. **Victory (2 min).** Rex joins the crew: the child gets the Roar card and the sticker. Ask the
   child to build a dance **with the new card** in the app (the "show-off").
6. **Three questions (2 min).** "Which part was best?" · "What should Rex do next time?" · "Who
   should be the next rival?"

**Over the next three days** the parent notes every time the child asks to play Rex again
without being prompted.

### 2.5 Observation sheet (one per child)

| Observation | Note |
|---|---|
| Age; has played the app before? | |
| Copy: understood after one demo? (yes / after a second demo / no) | |
| Copy: longest phrase without a hint (4 / 6 / 8) | |
| Counter: right answers of 6 with the chart; of 2 without it | |
| Groove: kept the beat for most of the 8 counts? (yes / partly / no) | |
| Laughed / leaned in / looked away / said "again!" (tally marks) | |
| A wobble and hint: annoyed? (each time: yes / no) | |
| Wanted the Roar card? Used it in the show-off? | |
| Asked about the next rival? Named one? | |
| Unprompted asks over the next 3 days (parent) | |
| Parent: would you pay for more rivals? How much? Worries? | |

### 2.6 Gate A: what the results decide

| Result | Then |
|---|---|
| At least 3 of 5 children understand Copy after one demo, **and** at least 3 ask for a rematch or the next rival, **and** no child gives up in frustration in two or more rounds | **Go:** build the slice as planned |
| Counter is understood by fewer than 3 of 5 | **Adjust:** Counter stays out of the slice (it isn't in it anyway) and gets redesigned, or dropped |
| 4 counts are already too hard for the 5-year-olds | **Adjust:** the slice starts at 2–3 counts and grows |
| Most children would rather build freely than battle | **Stop Quest:** revisit ③ Dance Code (puzzles instead of a rival) or another approach in the pivot doc |

---

## 3. Vertical slice (F18)

> **Since F21 and I-045 (2026-12-24)** the three rounds below are the three stones on the jungle's
> map, one round each: Copy, Groove, then the Dance-Off, which is round 3 alone and wins Rex.

### 3.1 What a child sees

1. A new round button with Rex's face (and a trophy) appears on the studio stage, bottom left
   (icon only, as everywhere; VoiceOver: "Battle Rex"). *(Since F21, 2026-12-18, it opens the
   jungle's map, whose stones open the battles: `docs/worlds_plan.md`.)*
2. **The battle stage:** Rex on the left, the child's dancer on the right, the beat train below.
   The first battle after the app starts, **how to play** comes first (once per launch, never
   saved, so it comes back after a win too), in one bar on the music:
   Rex dances two moves, their cards go on the train (a finger taps them), the child's dancer
   copies them, and both jump for joy. The X skips it; a ? shows it again. Then **"Jetzt du!"**
   fills the stage for a moment, instead of a 5-6-7-8: the battle begins.
3. **Round 1, Copy (4 counts):** Rex dances a phrase at once, twice. In the first
   battle his cards stay in view on a row of his own, the one he dances lit. The child taps
   cards onto an answer train (tap to fill, tap to remove, as in the studio; the tray holds only
   the moves in play and one more) and presses ▶: their dancer performs it at once (nothing to
   get ready for, so no count-in), each right card gets a ✓. Right: Rex is amazed. Wrong: a funny wobble, the first wrong card lights up orange,
   and Rex dances the phrase again; try again. 👁 shows Rex again at any time, at once (no count-in).
4. **Round 2, Groove (8 counts: stomp clap stomp clap · jump · spin, the jump and the spin long
   cards over two counts each, F20):** Rex dances the phrase while a finger taps the drum on every
   beat and eight dots fill: that is the idea. Then ▶, the 5-6-7-8 to get ready, and the child's
   dancer performs it while the child taps the big drum on every beat. A sparkle and a filled dot on every hit; nothing on a miss.
   Enough hits pass.
5. **Round 3, Copy (6 counts):** the final: clap stomp · jump · spin, four cards on six counts
   (the jump and the spin are long, F20; fewer cards to remember, owner's choice 2026-12-15).
6. **Victory:** the child's dancer steps off and Rex, the hero now, dances his Roar alone: he
   joins the crew, the dino is in the dancer picker and the Roar card in the tray when the child
   dances as the dino. 1–3 stars by hints and retries; the Roar card pops in with an open padlock
   and sparkles, a dance unlocked (shown, not a button); and one big green ✓ to finish: back to the
   studio with the dino as the dancer (I-036, after the owner's play-test on 2026-12-16; before, a
   Roar card that looked like a button and did nothing, "Dance with Rex" and a rematch arrow).
7. **Later visits:** the button shows Rex's stars; a rematch can earn more stars, from memory:
   the intro only in the launch's first battle ("Jetzt du!" opens the others), Rex's cards hidden
   until a miss, every core card on the tray.
   **Rex never asks for a move the child has no card for:** his Roar is the prize, not a phrase.

**Never:** a "you lost" screen, a timer, a red ✗, lives, or any purchase prompt.
**Adaptive:** after two misses in a Copy round, the phrase gets two counts shorter (at least 2).
It shows, so it never looks like a glitch: while Rex counts in to the shorter phrase, the lost
wagons (with the child's cards on them) and Rex's lost cards puff away in sparkles, and a magic
wand twinkles over Rex.

**Out of the slice:** the world map, more rivals, Counter and Fix-it rounds, purchases and the
parental gate, the victory video, new music (the dino track waits for F3), drag and drop on the
answer train.

### 3.2 How it fits the architecture

The slice adds a screen; it changes no rule in `ARCHITECTURE.md` and needs no new dependency.

```
BattleView (SwiftUI, no logic) ──intent──► BattleStore (@MainActor @Observable)
                                              │ pure: Battle (state machine), CopyCheck, GrooveJudge, Stars
                                              ├──► PerformancePlayer ──► Transport ──► BeatClock   (shared with StudioStore)
                                              └──► QuestProgress (injected) ──► QuestProgressRepository ──► quest.json
DancerStore ──reads──► AvatarOwnership (QuestProgress is the "earned" source)
```

- **One clock stays the only clock.** Every phrase is an ordinary performance: count-in (left
  out where nothing needs getting ready), then the bar, through the existing `Transport` and `BeatClock`. A Groove tap is judged by reading
  `Transport.currentFrame` when the tap arrives, so it is measured on the same clock the child
  hears, with the output latency already taken off. No `Timer`, no second clock.
- **Rival reactions** (wobble, amazed; after the win the child's dancer steps off) happen between
  phrases, while no music plays.
  They are SwiftUI keyframe animations on the view around `AvatarView`, triggered by state,
  like the dancer picker's hop. So the one-clock rule (which covers what must line up with
  music) is untouched, and AvatarKit doesn't change for them.
- **Stores don't know each other.** The battle writes a win into `QuestProgress`, an injected
  `@Observable` model behind a protocol; `DancerStore` reads ownership through the
  `AvatarOwnership` protocol already designed in §5. Neither store sees the other.
- **Routine stays the vocabulary.** A rival's phrase and the child's answer are both `Routine`
  values, so the deterministic `Performer`, `StageCue` and the card visuals all work unchanged.

### 3.3 Build order (one branch, one commit per step, test-first)

Branch: `feature/f18_quest_vertical_slice` from `main`. F14 is its own branch in parallel
(`feature/f14_dino`, AvatarKit only) and is merged first.

| # | Step | Where | Tests | Days |
|---|---|---|---|---|
| 1 | **Extract `PerformancePlayer`** from `StudioStore`: play / stop / tick → playhead, with the transport, the ticker and the clock. `StudioStore` keeps its behaviour and its public API. *The battle is the second user of this code, so it earns the extraction now (global rule: two concrete uses)*. **Built** before Gate A: `play(repeats:onEnd:)` says whether a performance finished or was interrupted (a stop isn't an end), and `heardBeatFrame()` gives Groove the frame heard now | BeatBauCore `Timing/` | `PerformancePlayerTests` for the player; every `StudioStore` suite passes unchanged through it | 1–2 |
| 2 | **Battle rules, pure:** `RivalScript` (the dino's rounds as data), `CopyCheck` (answer vs. phrase → match, or the first wrong count for the hint), `GrooveJudge` (tap frames + `BeatClock` → hits per beat, with a window constant), `Battle` (the state machine: intro → demo → answer → result/retry → … → victory), `Stars` (from hints and retries), the adaptive shortening. **Built** before Gate A, with `RivalID` and `AnswerTrain` (the answer, capped at the phrase's length); the phases are `intro → rivalDemo → childTurn → childPlays → reaction(amazed \| wobble) → … → victory(stars)`, and the script keeps what the rival shows apart from what the child answers | BeatBauCore `Quest/` | Happy path, edge and failure per type: a right answer, a wrong card, an empty answer; a tap just inside or outside the window, a double tap, no taps; every state transition; stars at 0, 1 and 3 hints; shortening stops at 2 counts | 3–4 |
| 3 | **Progress and ownership:** `QuestProgress` (beaten rivals and best stars), `quest.json` v1 `{ "schemaVersion": 1, "beaten": { "dino": 3 } }` with a codec and a JSON repository (unknown rival IDs kept; an unreadable file set aside, as for the other files), `AvatarOwnership` with two sources, starters and earned. `DancerStore` gets ownership injected: the picker lists the dino as locked, and `setAvatar` refuses a locked avatar. **Built** before Gate A: `QuestBook`, one shared `@Observable` instance, records a win and saves it at once; `OwnedAvatars` is the six starters plus each rival's reward once beaten; `quest.json` joins the launch bootstrap like `dancer.json`; `AvatarOwnership` has only `owns(avatar)`. The picker's silhouette comes with step 5; until then a tap on the locked dino does nothing. Simulator tests for the quest file on the real file system (the repository, the bootstrap) came with it | BeatBauCore `Models/`, `Persistence/`, `Ownership/`, `Store/` | Codec round trip, newer and invalid versions, an unknown rival kept; ownership with and without a win; `DancerStore` refuses a locked avatar and accepts it after a win; a saved selection of a no-longer-owned avatar falls back to the starter (§5) | 3 |
| 4 | **`BattleStore`:** drives `Battle` with `PerformancePlayer`, keeps the answer `Routine` (tap to fill, tap to remove), takes Groove taps, records the win in `QuestProgress` and autosaves. **Built** before Gate A: the win is saved through `QuestBook` the moment the last round is passed (`Battle.earnedStars`), once per battle; reactions wait `reactionDuration` on an injected `Clock`, run by the view; ▶ also shows the rival again after an interruption; the cues live in `BattleStore+NowDancing` | BeatBauCore `Store/` | With the existing doubles (`Support/`): a full win, a retry with a hint, a Groove pass and fail, the progress saved once on victory, an interruption stops the round without losing progress | 2–3 |
| 5 | **Views:** the round Rex button on the stage, `BattleView` (two dancers, the answer train built from `MoveCardView`, the Groove drum pad, the victory), reactions, VoiceOver labels in `Localizable.xcstrings` (de + en), Reduce Motion (no wobble or hop; the state still shows), the locked dino in the picker. Composition root: create the progress repository and ownership and inject them. **Built** before Gate A: the round Rex button sits bottom left (the TV button took bottom right); the drum fires on touch-down; a star over Rex keeps his amazement visible with Reduce Motion (the wobble's sign was removed after the play-test, §3.10); the battle has its own TV picture (`TVBattleView`); one shared `AudioTransport`; `-questSeed` for the UI tests | App `Views/`, `BeatBauApp` | Covered by step 7 | 5–7 |
| 6 | **The dino (F14)**, in parallel on its own branch: the figure on the shared skeleton, the 🦖 Roar special move (fallback: stomp), in `AvatarCatalog` | AvatarKit | The existing catalog and motion-set tests; a figure-layout test | 5–8, parallel |
| 7 | **UI smoke test** (the studio → battle Rex → win both Copy rounds → the dino in the picker → relaunch: the dino is still yours), **device check** steps (is the Groove window fair on the iPhone 12 Pro, 13 and 17 Pro, and with Bluetooth headphones?), **docs** (README, `ARCHITECTURE.md` §5, §8, §9, the roadmap) | `BeatBauUITests`, `docs/` | The UI test plays Copy only and checks that Groove appears: tap timing in a UI test would be flaky, so `GrooveJudge` is covered by unit tests. **UI tests built** before Gate A: round 1 copied up to the drum; the dino locked without a win and its battle opened from the picker; with `-questSeed dino` the dino picked and kept after a relaunch without the seed; after the play-test, a double tap on the X during the intro stays in the battle (I-028). **Docs** done 2026-12-11 (§3.6). The device checks are README steps 31–35, left for the owner | 2–3 |

**Total:** about **18–24 working days** for steps 1–5 and 7, i.e. 4–5 weeks, with the dino
alongside. Building the dino first and the rest after it would take 5–6 weeks.

### 3.4 The dino's battle script (data, tuned after the paper test)

| Round | Type | Phrase (starting length) | Pass |
|---|---|---|---|
| Intro | — | The first two moves of round 1, copied, then a jump for joy (first battle only) | — |
| 1 | Copy | 4 counts, e.g. stomp · clap · stomp · clap, shown twice | The answer equals the phrase |
| 2 | Groove | 8 counts of Rex's moves, e.g. stomp · clap · stomp · clap · jump · spin (jump and spin long, F20); the child's dancer performs them | Taps on at least 5 of 8 beats |
| 3 | Copy | 6 counts, e.g. clap · stomp · jump · spin (four cards, jump and spin long, F20) | The answer equals the phrase |

The Groove window starts at **±180 ms** (at 90 BPM one beat is about 667 ms) and is a named
constant, tuned on the devices. Rex's Roar is his **victory dance**, 8 counts, never a phrase.

### 3.10 After the first play-test (2026-12-11)

The owner played the slice and found four problems; all four are fixed on the branch:

| Found | Fix |
|---|---|
| Unclear what Rex wants | The how-to-play intro (§3.1, 2): Rex dances, the cards go on, the dancer copies, both are happy. Skippable with the X, again with ? |
| Rex's locked dino looked pickable | Greyscale and faint in the picker, with Rex's face; a trophy on Rex's stage face |
| Rex danced his Roar first, a move the child can't copy | The Roar is the prize at the victory, never a phrase; the opening is the intro |
| Rex's phrase gone after a mistake | Rex's cards stay in view in the first battle; after any miss he dances it again; 👁 at any time; in rematches the cards come back after a miss |
| (second look) The count-in before 👁's replay felt slow | 👁 starts Rex at once; the replay after a miss keeps the count-in |
| (third look) The start of the battle after the tutorial was unclear | "Jetzt du!" fills the stage after the tutorial (and opens a rematch), then Rex starts at once, without a 5-6-7-8 |
| (third look) ▶ waited for a 5-6-7-8 with nothing to get ready for | ▶ in a Copy round starts the child's dancer at once; the drum keeps its count-in |
| (third look) After the win the tutorial was gone for good | Once per app launch instead: the launch's first battle shows it, the next ones in that launch open with "Jetzt du!" (`QuestSession`, never saved) |
| (third look) The shorter phrase after two misses looked like a glitch | While Rex counts in, the lost wagons and his lost cards puff away in sparkles and a magic wand twinkles over him (no circle, not a button) |
| (simulator run) A quick double tap on the X skipped the tutorial and closed the battle | The X rests, dimmed, while "Jetzt du!" shows (I-028) |
| (second look) A "try again" sign over Rex looked like a button that did nothing | Removed: the orange hint and Rex dancing again say it; the amazed star has no circle round it |
| (2026-12-16) After the win: a Roar card that did nothing when tapped, a rematch nobody wanted, two dancers sharing the moment (I-036) | One green ✓ finishes the battle; the Roar card shows as a dance unlocked (an open padlock, sparkles; not a button); no rematch in the panel; the child's dancer steps off and Rex dances alone. The battle is in Rex's jungle now (F22) |

From research (prompt fading, pictures and sound after every action, small choices for 4–6
year-olds): a ✓ on each right card, the Groove demo with beat dots, a small first tray, and the
4-count phrase shown twice so nobody stands still. Sound effects are next, as F19.

### 3.5 Risks and what limits them

| Risk | Limited by |
|---|---|
| Groove feels unfair: touch latency, Bluetooth latency that iOS under-reports | A wide window, a lenient pass (5 of 8), device checks with Bluetooth headphones; if it's still unfair, Groove leaves the slice and Copy carries it |
| Copy is too hard or too easy for one age | The adaptive shortening; the phrase lengths come from the paper test |
| Locking the dino feels mean to children who saw it in the picker | It is shown calmly as a silhouette, and tapping it offers the battle, never a purchase |
| `StudioStore` regressions from the extraction | Step 1 changes no behaviour, and every existing store test must pass unchanged before step 2 starts |
| A child loses a win | The win is saved atomically the moment it happens; an unreadable file is set aside, never overwritten. A reinstall still loses it (accepted for now; iCloud is the open question in §5) |
| Beta App Review of the new flow | No purchases, no links, nothing leaves the device: the same review profile as today |

### 3.6 What changes in the kept documents (in the slice's pull request)

- `README.md`: "How to use it" gains the battle; the "no scores, no levels" line follows D13.
- `ARCHITECTURE.md`: §1 and §2 (the principle), §3 module map (`Quest/`, `PerformancePlayer`),
  §5 ownership goes from 🟡 to 🟢 for the earned source, §8 the battle's data flow, §9 the
  `quest.json` format, §10 the new rows, §12 the decision.
- `ROADMAP.md`: F18's status (D13, M4, F18, F14 in the alpha and the pauses were recorded on
  2026-12-10, on `docs/d13_quest_direction`).
- `docs/device-check.md`: the Groove steps.

### 3.7 Not in this plan, on purpose

The map, rivals two and three (penguin, unicorn), Counter and Fix-it rounds, purchases and the
parental gate (D5 stays "free, no purchases" until Gate B), the victory video, the dino's own
music, drag and drop in the battle. Each waits for Gate B. *(Changed 2026-12-16, D16: the map and
the next rivals go ahead as worlds before Gate B, which moves later: `docs/worlds_plan.md`.
Changed 2026-12-19, D18: Gate B is dropped, so each of these is the owner's call.)*

### 3.8 What families get and what we ask them

In the public TestFlight build: the studio as today, plus the battle with Rex (since D16,
2026-12-16: plus the first two worlds, the jungle and Ice, `docs/worlds_plan.md`; the build waits
for them). Each family gets
a one-page diary for 1–2 weeks: *when did your child play, did they ask for it, battle or
studio, what did they say about Rex, any tears or frustration?* A 15-minute call at the end:
the paper test's questions 3, 6 and 7 again, now with a real app.

### 3.9 Gate B: what the slice must show

> **Dropped (D18, 2026-12-19):** the owner can't run this test, so the rollout goes ahead without
> it. The targets below are kept as a record; they no longer decide anything.

These are our own targets, not industry benchmarks:

| Signal | Target | If it misses |
|---|---|---|
| Children who come back to the battle on a later day without being asked | At least 3 of 5 | The meta loop doesn't hold: more rivals won't fix it |
| Rematches for more stars | At least half of the children who won | Stars don't motivate: try another reward |
| Battle or studio, when the child chooses | The battle at least as often | The pivot doesn't beat today's app |
| Frustration (diary) | No child stops playing because of it | Tune difficulty before anything else |
| Parents willing to pay for more rivals | At least 3 of 5, at about €5.99 | Rethink monetization before building worlds |

**All met:** plan v1 (five worlds, the map, Counter and Fix-it, the purchase behind the parental
gate); the worlds are planned in `docs/worlds_plan.md` (D16, 2026-12-16) and go ahead before
Gate B, which moves later. **Mixed:** fix the weakest signal with one more iteration. **Mostly missed:** fall back to
③ Dance Code, which reuses the same engine (the train, `CopyCheck`, the stars).
