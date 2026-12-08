# BeatBau — MVP plan

> **This document is kept up to date.** It is the single plan from the proof of concept to the
> App Store. When an item's status changes, update it here in the same pull request. Every
> decision in §5 is recorded with its date once made (and in `docs/ARCHITECTURE.md` §12 if it
> affects the architecture). Defects live in `issues/todo.md`, not here.
>
> Last updated: 2026-12-08 (F6: the cat, six colours and a scrolling picker; before that F6 avatars and F7 clear all, #12; decision D8)

## 1. What the MVP is (proposed, confirmed by decisions D1–D6)

A **free** app for iPhone and iPad in the App Store **Kids Category**, in **German and English**,
where a child:

1. builds an 8-count dance from picture cards,
2. watches their dancer perform it in sync with the music,
3. dances along in "Jetzt du!".

No accounts, no network, no tracking, no scores or failure. Saved work is never lost.

## 2. Done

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
| Audio session activated off the main thread (I-014, **device confirmation pending**) | #7 |
| BeatBauCore package; unit tests on the Mac, simulator only for integration; two-stage CI | #8 |
| R6 UI smoke tests: build → play → Jetzt du! → relaunch restores; in CI on `main` and on demand | #11 |
| F6 avatars: a boy, a girl and a dog next to Bau, in a dancer picker; the same colours for every avatar | #12 |
| F7 clear all, with an undo until the next change | #12 |

## 3. Remaining work, in order

Sizes are relative: **S** small, **M** medium, **L** large.

### M1 — Prove it on real devices (blocks tuning, not other work)

| ID | Item | Who | Size | Status |
|---|---|---|---|---|
| M1.1 | Run `docs/device-check.md` on iPhone 12 Pro, 13 and 17 Pro | you | — | open |
| M1.2 | Confirm I-014 on the device: no main-thread warning at launch or after a call | me, with the phone unlocked | S | open |
| M1.3 | Visual lead for the beat "hit", if check step 4 shows it lands late | me | S | waits for M1.1 |
| M1.4 | Fix whatever M1.1 finds | me | ? | waits for M1.1 |

### M2 — Content and features (scope is decision D1)

Proposed lean set, in this order:

| ID | Item | Size | Notes |
|---|---|---|---|
| F1 | **Sided moves and more cards** (about 12–16): wave left / wave right, … | M | AvatarKit defines the right side as the left side mirrored; replaces the old mirror switch |
| F2 | **Dancer behaviours**: idle bounce, getting ready during the count-in, celebrating at the end | M | Adds `.finished` to `StageCue` |
| F3 | **Music**: 2–3 tracks or tempos | M | Tempo rule: `44_100 × 60 / BPM` must be a whole number (90, 100, 105, 120, …) |
| F4 | **Routine gallery**: several saved routines | M | New routine file format (v3, a list); also the place to offer kept copies back |
| F5 | **Art**: character and card art, or a polished version of the current shapes | L or M | Needs D4 |
| F6 | **Avatars**: a boy, a girl, a dog and a cat next to Bau, chosen in a dancer picker | M | Boy, girl, dog and picker **done** (#12). The cat (black and white, a dress and a bow), six shared colours (green, purple and grey added), a scrolling picker with bigger swatches and a hop, pop and haptic on pick **built** on `feature/f6_expand_avatars`. The dog stands up on the same skeleton (ears, muzzle, tail), so it dances every move; its colours are a T-shirt and a neckerchief. A tail-wag special move later. Skin tones: D8 |
| F7 | **Clear all**: one button takes every card off the train; it then turns into an undo that brings them back until the next change | S | **Done** (#12). Undo instead of a confirmation question; it is not saved, so a relaunch forgets it |

### M3 — Release readiness (needed whatever the scope)

| ID | Item | Size | Waits for |
|---|---|---|---|
| R1 | Privacy manifest (`PrivacyInfo.xcprivacy`) and the "Data Not Collected" label | S | — |
| R2 | Kids Category: age band; parental gate only if the MVP has purchases or links out | S–M | D2, D5 |
| R3 | Accessibility: VoiceOver walk-through, Reduce Motion (the full spin), contrast | M | — |
| R4 | Localization: German and English completeness check | S | — |
| R5 | App icon and launch screen | S | D4 (art) |
| R6 | UI smoke tests (XCUITest): build → play → Jetzt du! → relaunch restores. **Done** (#11); CI runs them after integration on `main` and on demand | M | — |
| R7 | App Store Connect: reserve the name, listing text, screenshots | S–M | D2, your accounts |
| R8 | TestFlight build and a round of testing with children (device check 10) | M | M1, M2 |
| R9 | Repository visibility settled before more work goes public | decision | D6 |
| R10 | CI reliability: require the checks on `main`; self-hosted runner if queues keep blocking | S | D7 |

## 4. Not in the MVP (proposed)

| Item | Why later |
|---|---|
| D: endless loop (∞ repeat) | Skipped on 2026-12-07; the format already allows it (lenient repeat count) |
| Earned unlocks, "super premium" purchase | Designed (`docs/ARCHITECTURE.md` §5); needs an ownership store, StoreKit and a parental gate. The boy and the girl (F6) are starter avatars, owned by everyone |
| Sharing dances | Designed (`docs/ARCHITECTURE.md` §6) |
| Longer keyframe tracks, iCloud for earned progress | Phase 2+ polish |

## 5. Open decisions

| ID | Decision | Recommendation | Blocks |
|---|---|---|---|
| D1 | Which of F1–F5 are in the MVP | F1–F4; F5 as polished shapes unless an artist is available | M2 |
| D2 | Kids Category age band: 5 and under, 6–8, or 9–11 | 6–8: building an 8-count and dancing along fits that age; the icon-only UI also works for younger children | R2, R7 |
| D3 | iPad: a designed layout, or "it works" | "It works" for the MVP (it already shows one row of eight) | — |
| D4 | Art: an artist, or polished shapes | Your call | F5, R5 |
| D5 | Launch price | Free with the starter dancer, no purchases (no parental gate needed, less App Review risk) | R2 |
| D6 | Repository public or private | Private, before more work lands | R9 |
| D7 | CI machines: GitHub-hosted only, or also a self-hosted Mac | GitHub-hosted for now; revisit if queues keep blocking merges | R10 |
| D8 | Skin tones and hair: the boy and the girl have one each for now (boy medium brown with black hair, girl light with auburn hair). Offer a choice? | Yes, a skin-tone row in the dancer picker, before the App Store: children should find themselves. It is a new optional field in `dancer.json` (no version bump, §9) | F6 |

## 6. Order of work

1. **Now, in parallel:** M1.1 device check (you) · decisions D1–D8 (you) · R1, R3, R4, R10 (me; independent of scope).
2. **After D1:** F1 → F2 → F3 → F4, one branch and pull request each. F5 runs alongside once D4 is settled.
3. **After M1:** M1.3 and M1.4.
4. **After M2 and the art:** R5, R2, R7, then R8 (TestFlight). That's the MVP.

## 7. How work is done

- Each item gets its own branch and pull request into `main`; CI must pass (unit stage on the Mac,
  then the simulator stage).
- New code goes into `Packages/BeatBauCore` unless it needs iOS; the dancer stays in AvatarKit.
- Defects and review findings go into `issues/todo.md`; architecture changes into
  `docs/ARCHITECTURE.md`; this file tracks scope, order and status.
