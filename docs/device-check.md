# Device check — M1 in docs/ROADMAP.md

The steps are the ones in README.md, under "What to test on real devices". Fill in one
column per device. Use ✅ (good), ⚠️ (works but needs tuning: add a note) or ❌ (broken).

**Pass rule:** M1.1 is done when steps 1–6 have no ❌ on any device. Any ⚠️ in steps 1–4
becomes a tuning task (M1.3 visual lead, M1.4 fixes), sized by the offset measured in step 4.
Steps 2 and 5 also confirm I-014 (M1.2): no main-thread audio warning in the Xcode console.

Build / commit tested: `__________`  Date: `__________`  Tester: `__________`

| #  | Check                                              | 12 Pro | 13 | 17 Pro | Notes |
|----|----------------------------------------------------|--------|----|--------|-------|
| 1  | Speaker, 8 cards, x4: hit lands on kick, every count |      |    |        |       |
| 2  | Play x5: first click and "5" together; no main-thread audio warning |  |  |  |       |
| 3a | Wired headphones: constant offset?                 |        |    |        |       |
| 3b | AirPods: constant offset?                          |        |    |        |       |
| 3c | Bluetooth speaker: constant offset?                |        |    |        |       |
| 4  | 240 fps video: slot-light vs kick offset (ms)      |        |    |        |       |
| 5  | Lock / call / unplug / app switch: clean stop, replay works, no warning |  |  |   |       |
| 6  | Silent switch on: music still plays                |        |    |        |       |
| 7  | Small fast drag from tray lifts card               |        |    |        |       |
| 8  | Drop between counts / on panel edge: no-op         |        |    |        |       |
| 9  | Swap between counts; drag off train removes        |        |    |        |       |
| 10 | Child test: drag or tap? targets big enough?       |        |    |        |       |
| 11 | Drag near home indicator / screen edges            |        |    |        |       |
| 12 | Rotation in studio + Jetzt du!, also while playing |        |    | ✅     | 17 Pro, 2026-12-08: portrait and landscape work. Not yet noted: rotating while playing and in Jetzt du! |
| 13 | Kill + relaunch restores everything (incl. dancer) |        |    |        |       |
| 14 | German ↔ English                                   |        |    |        |       |
| 15 | Jetzt du! readable from 2–3 m in landscape         |        |    |        |       |
| 16 | Switch dancer + colour while playing; picker faces big enough; the hop, the pop and the haptic feel fun, not slow |  |  | ✅ | 17 Pro, 2026-12-08: the cat, the six colours and the scrolling picker work. Not yet noted: switching while a routine plays; the hop, pop and haptic (added after this check) |
| 17 | Clear all, then the arrow brings every card back; understood without help? |  |  |  |       |
| 18 | Tap cards to fill the train: understood without help? full-train shake clear? (F8) |  |  |  |       |
| 19 | Wagons vs shelf: where cards go and which to take, clear without help? (I-015) |  |  |  |       |
| 20 | The robot in every colour: stage, picker, round face; screen slides round its head in a spin (F10) |  |  |  |       |
| 21 | Robot dance feels robotic; five-column shelf easy to tap and drag; robot face on the train card clear with another dancer (F11) |  |  |  |       |

## Offsets measured (step 4)

How to measure: at 240 fps, one video frame is about 4.2 ms. Find the frame where the
kick's waveform starts and the frame where the slot lights. Subtract, then multiply by 4.2 ms.
Positive means the picture is late.

| Output        | 12 Pro (60 Hz) | 13 (60 Hz) | 17 Pro (120 Hz) |
|---------------|----------------|------------|-----------------|
| Speaker       |                |            |                 |
| Wired         |                |            |                 |
| AirPods       |                |            |                 |
| BT speaker    |                |            |                 |

## Findings → Phase 1 tasks

-
