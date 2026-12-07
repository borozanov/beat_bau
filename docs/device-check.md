# Device check — Phase 0 gate

The steps are the ones in README.md, under "What to test on real devices". Fill in one
column per device. Use ✅ (good), ⚠️ (works but needs tuning: add a note) or ❌ (broken).

**Pass rule:** Phase 1 can start when steps 1–6 have no ❌ on any device. Any ⚠️ in steps
1–4 becomes a Phase 1 tuning task, sized by the offset measured in step 4.

Build / commit tested: `__________`  Date: `__________`  Tester: `__________`

| #  | Check                                              | 12 Pro | 13 | 17 Pro | Notes |
|----|----------------------------------------------------|--------|----|--------|-------|
| 1  | Speaker, 8 cards, x4: hit lands on kick, every count |      |    |        |       |
| 2  | Play x5: first click and "5" appear together       |        |    |        |       |
| 3a | Wired headphones: constant offset?                 |        |    |        |       |
| 3b | AirPods: constant offset?                          |        |    |        |       |
| 3c | Bluetooth speaker: constant offset?                |        |    |        |       |
| 4  | 240 fps video: slot-light vs kick offset (ms)      |        |    |        |       |
| 5  | Lock / call / unplug / app switch: clean stop, replay works |  |  |   |       |
| 6  | Silent switch on: music still plays                |        |    |        |       |
| 7  | Small fast drag from tray lifts card               |        |    |        |       |
| 8  | Drop between counts / on panel edge: no-op         |        |    |        |       |
| 9  | Swap between counts; drag off train removes        |        |    |        |       |
| 10 | Child test: drag or tap? targets big enough?       |        |    |        |       |
| 11 | Drag near home indicator / screen edges            |        |    |        |       |
| 12 | Rotation in studio + Jetzt du!, also while playing |        |    |        |       |
| 13 | Kill + relaunch restores everything                |        |    |        |       |
| 14 | German ↔ English                                   |        |    |        |       |
| 15 | Jetzt du! readable from 2–3 m in landscape         |        |    |        |       |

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
