# CLAUDE.md — BeatBau

Instructions for Claude working in this repository. They add to the global
`~/.claude/CLAUDE.md` (workflow, engineering standards, test rules); where they are more
specific, these win. Gemini works here too: `GEMINI.md` imports this file, so these rules bind
both agents (R12).

> **This file is a kept document, tracked in git.** When a rule here changes (workflow,
> branch naming, where code goes, which files to read), update this file in the same commit
> as the change, like `docs/ARCHITECTURE.md`. Keep it short: details belong in the documents
> it points to, not here.

## 1. The project in one paragraph

BeatBau is an iPhone (and iPad) app: a kids' dance studio where the child is the
choreographer. The child puts picture cards on an 8-count "beat train", a dancer (Bau, a boy,
a girl, a dog, a cat, a robot, a dino, a penguin, a gingerbread man or a unicorn) dances them to music, then "Jetzt du!" mode lets the child dance along.
No scores, no levels, no failure state today; since D13 (2026-12-10) it is becoming **Dance-Off
Quest**: the child battles rivals and wins their dancers and moves, with goals and progress but
never a failure screen, judging memory and the beat, never the child's body or taste
(`docs/quest_plan.md`). German first, English second. Everything runs on the
device: no network, no accounts, no analytics, no third-party code (Kids Category).
Stage: the MVP is done; building the alpha, a public TestFlight build (`docs/ROADMAP.md`).

## 2. Read before you start

Load these at the start of every session, in this order. They are **kept documents**: the code
must match them, and a change that makes one wrong updates it in the same commit.

| File | What it gives you | When |
|---|---|---|
| `.claude/project.md` | Stack, iron rules, commands, CI, roadmap summary | Always (imported below) |
| `docs/ARCHITECTURE.md` | Module map, AvatarKit contract, timing, persistence formats, dependency rules (§10), testing strategy (§11), decision log (§12) | Always before changing code. Read §10 before adding an `import` |
| `docs/ROADMAP.md` | Stages (MVP done, alpha now), feature IDs (F*), release items (R*), device work (M*), decisions (D*), and their status | Before starting or finishing a feature |
| `issues/todo.md` | Bug and review-finding IDs (`I-0xx`) and their status | Before starting or finishing a fix |
| `README.md` | How to run, how the app is used, known limitations | When touching behaviour a user sees |
| `docs/device-check.md` | The on-device test list | When the change affects sync, audio, drag or layout |

@.claude/project.md

## 3. Architecture to follow

The architecture is decided and documented; follow it, don't redesign it. If a task seems to
need a different structure, stop and propose it (global workflow: Analyze → Propose → Validate).

**Shape:** layered, unidirectional, one composition root.

```
View (SwiftUI, no logic) ──intent──► Store (@MainActor @Observable, one per screen)
                                        │ pure value-type mutation (Routine, DancerSelection)
                                        ├──► Repository protocol ──► JSON file (autosave)
                                        └──► @Observable state ──► View re-renders
Audio sample clock ─► Transport ─► BeatClock (pure) ─► PlayheadPosition ─► StageCue ─► AvatarKit
```

**Where code goes — decide this first for every new type:**

| It is… | It goes in | Tests go in |
|---|---|---|
| How a dancer looks or moves (moves, poses, figures, skins, drawing) | `Packages/AvatarKit` | `Packages/AvatarKit/Tests` |
| How a world looks or sounds (world IDs, backdrops, world sounds; D16) | `Packages/WorldKit` | `Packages/WorldKit/Tests` |
| Anything that doesn't need iOS: models, timing math, codecs, repositories, stores, rules | `Packages/BeatBauCore` | `Packages/BeatBauCore/Tests/Unit` |
| Needs iOS: AVAudioEngine/AVAudioSession, CADisplayLink, SwiftUI views, gestures | App target `BeatBau/` (`Audio/`, `Views/`) | `BeatBauTests/Platform` or `Integration` only if it truly needs the simulator |
| Creating a concrete I/O type (audio, disk, display link) | `BeatBauApp.swift` only — the composition root | — |

**Rules for clean, maintainable code here:**

- **Views are dumb.** They read store state and call store intents. No business rules, no
  persistence, no timing in a view. Layout constants are `private static let`.
- **Stores own state, not I/O.** Every collaborator arrives as a protocol through `init`
  (`Transport`, `FrameTicker`, `RoutineRepository`, `DancerRepository`). Stores never know each other.
- **Models are pure values** that validate their own changes and throw typed errors
  (`RoutineError`). No `@MainActor` on models or timing types.
- **One clock.** Anything that must line up with the music derives from `BeatClock`. No `Timer`,
  no `asyncAfter`, no animation-driven timing.
- **The app speaks music, AvatarKit speaks motion.** The app only sends a `StageCue`.
  Never make AvatarKit internals (`Pose`, `Performer`, skeletons) public to get something done.
- **Saved formats are a contract.** Follow `docs/ARCHITECTURE.md` §9 "Evolving a saved format".
  Persisted IDs (`MoveID`, `AvatarID`, `SkinID`) are never renamed.
- **Errors:** no force unwraps or `try!` outside tests; every error path logs through `os.Logger`
  and leaves state valid. No empty `catch`.
- **Size:** if a store grows past ~250 lines or picks up a second responsibility, propose
  extracting a focused collaborator (with tests) instead of growing it further.
- **iPhone first:** touch targets ≥ 60 pt, works in portrait and landscape on the smallest
  supported iPhone, visible text only for move labels, "Jetzt du!" and the app's name on the
  splash (everything else is an icon with a localized VoiceOver label in
  `Localizable.xcstrings`, de + en).
- **Every change ships with tests** (happy path, edge case, failure path), Swift Testing,
  `test_<method>_<condition>_<expectedOutcome>`. Prefer a pure unit test in a package over a
  simulator test.

## 4. Branches: every branch belongs to a tracked item

Pattern: `<type>/<id>_<short_description>`

- `<type>`, one of:

  | Type | For | ID comes from |
  |---|---|---|
  | `feature` | New behaviour or content | `docs/ROADMAP.md`: `F*` (or `R*` when it is a release item that adds behaviour) |
  | `bugfix` | A defect or review finding, fixed in normal flow | `issues/todo.md`: `I-0xx` |
  | `hotfix` | An urgent fix to a build that testers or users already have | `issues/todo.md`: `I-0xx` |
  | `chore` | CI, tooling, project settings, release work without new behaviour | `docs/ROADMAP.md`: `R*` or `M*` |
  | `docs` | Documentation only | The item it documents (`F*`, `R*`, `I-0xx`, `D*`) |
  | `refactor` | Structure change without behaviour change | The `I-0xx` entry that records why |

- `<id>`: the tracker ID, lowercase, without the dash: `f8`, `i015`, `r1`, `m1.2` → `m1_2`.
- `<short_description>`: lowercase `snake_case`, 2–5 words, what the branch does.

Examples:

```
feature/f1_sided_moves
feature/f6_add_donkey_avatar
bugfix/i015_wrong_text_title
hotfix/i016_crash_on_empty_routine
chore/r1_privacy_manifest
docs/d8_skin_tone_decision
```

**No ID, no branch.** If the work has no tracker entry yet, first add one (a new `I-0xx` in
`issues/todo.md` for a bug or finding, a new `F*`/`R*` row in `docs/ROADMAP.md` for a feature,
after the user agrees to it), then name the branch after it. Never invent an ID that isn't
written down, and never reuse or renumber one. Ask the user if it is unclear which item a
piece of work belongs to.

Branch from an up-to-date `main` unless the user says otherwise. One item per branch.
Commit messages reference the item (`Fixes I-015`, `F1: …`), as the trackers already expect.

**Another agent works here too (Gemini, `GEMINI.md`).** Before starting, check the open pull
requests, local branches and worktrees. Never edit files another open branch or worktree is
changing, and never touch a worktree you didn't create: it may hold uncommitted work.

## 5. Commits, pushing and CI

CI (`.github/workflows/ci.yml`) runs on every push to an open pull request and on `main`, on
one scarce `xcode-27` simulator machine per run. A new push to a pull request cancels its previous run; on
`main` a started run always finishes, and of the merges that come meanwhile only the newest runs
next. A pull request that changes only docs skips the Mac job. When GitHub finds no Mac for a
run, `retry-no-mac.yml` re-runs it once.

- **Push once, at the very end.** Work, commit and verify locally first; push only when the
  whole task is finished. Never push work in progress, between steps, or "to see what CI says".
- **Before that single push, all of this passes locally:**
  1. `cd Packages/AvatarKit && swift test`
  2. `cd Packages/BeatBauCore && swift test`
  3. `cd Packages/WorldKit && swift test`
  4. The app builds for the iPhone simulator (`xcodebuild build …`, see `.claude/project.md`).
  5. `BeatBauTests` on the simulator, if the change touched the app target, persistence or audio.
  6. Kept documents updated (`ARCHITECTURE.md`, `ROADMAP.md` status, `issues/todo.md`, README).
- **Ask first.** Commits and the push need the user's go-ahead (global rules). Never push to
  `main` directly, never force-push a shared branch, never merge a pull request yourself.
- **No AI credit in git (I-031).** Every commit is authored and committed by the owner's own git
  identity, never as "Claude" or another AI. If a session's git identity is an AI (cloud sessions
  start as Claude), stop and ask the owner which identity to use. Commit messages and pull request
  descriptions carry no AI credit: no `Co-Authored-By` trailer, no "Generated with …" line, no
  session link. `.claude/settings.json` turns Claude Code's attribution off. This binds every
  agent here, Gemini too.
- Open the pull request only after the final push, with the tracker ID in the title
  (`F1: Sided moves`, `I-015: Wrong text title`).
- If CI fails after the push, fix it locally, verify with the steps above, and push the fix
  as one more single push.
