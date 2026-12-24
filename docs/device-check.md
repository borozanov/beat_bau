# Device check — M1 in docs/ROADMAP.md

The steps are the ones in README.md, under "What to test on real devices". Fill in one
column per device. Use ✅ (good), ⚠️ (works but needs tuning: add a note) or ❌ (broken).

**Pass rule:** M1.1 is done when steps 1–6 have no ❌ on any device. Any ⚠️ in steps 1–4
becomes a tuning task (M1.3 visual lead, M1.4 fixes), sized by the offset measured in step 4.
Steps 2 and 5 also confirm I-014 (M1.2): no main-thread audio warning in the Xcode console.
Steps 20 and 21 confirm I-022 (M1.2): the audio warms up off the main thread, and a play that
comes before it is ready waits for it. The simulator can't show either: its audio route is
instant, and it has no calls or Bluetooth. Not a check: if the audio server never answers,
AudioToolbox ends the app on purpose; no app code can prevent that, and it can't be set up on
purpose.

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
| 13 | Kill + relaunch: empty train, dancer kept (F11)    |        |    |        |       |
| 14 | German ↔ English                                   |        |    |        |       |
| 15 | Jetzt du! readable from 2–3 m in landscape         |        |    |        |       |
| 16 | Switch dancer + colour while playing; picker faces big enough; the hop, the pop and the haptic feel fun, not slow |  |  | ✅ | 17 Pro, 2026-12-08: the cat, the six colours and the scrolling picker work. Not yet noted: switching while a routine plays; the hop, pop and haptic (added after this check) |
| 17 | Clear all, then the arrow brings every card back; understood without help? |  |  |  |       |
| 18 | Tap cards to fill the train: understood without help? full-train shake clear? (F8) |  |  |  |       |
| 19 | Wagons vs shelf: where cards go and which to take, clear without help? (I-015) |  |  |  |       |
| 20 | AirPods or BT speaker on, launch, play at once: UI responsive, button turns to stop, count-in starts when audio is ready, no main-thread warning (I-022) |  |  |  |       |
| 21 | Play right after a call / after plugging AirPods in mid-routine: starts once audio is ready; never starts by itself after a call (I-022) |  |  |  |       |
| 22 | The robot in every colour: stage, picker, round face; screen slides round its head in a spin (F12) |  |  |  |       |
| 23 | Robot dance feels robotic; five-column shelf easy to tap and drag; robot face on the train card clear with another dancer (F13) |  |  |  |       |
| 24 | TV (F9): Screen Mirroring shows BeatBau's stage, not a copy; stays with the picker open; switches to the Jetzt du! picture and back (note the TV) |  |  | ✅ | 2026-12-10, iOS 27.2.1, an Apple TV (model not noted): all three pictures, confirmed by the `TVStage` log. The first try used the AirPlay button, which only moves the sound |
| 25 | TV: music from the TV; 240 fps offset of the lit count vs the kick, on the TV and on the phone (ms); route and `outputLatency` from the console |  |  |  |       |
| 26 | TV: mirroring on mid-routine (how does the jump look?) and off mid-routine (clean stop, next play on the phone's speaker) |  |  |  |       |
| 27 | TV: lock and app switch: clean stop; TV back to the system's picture, and BeatBau's again on return |  |  |  |       |
| 28 | TV: readable from 2–3 m; dancer and colour switched on the phone change on the TV at once |  |  |  |       |
| 29 | TV button: white without a TV, its three pictures light up in turn and lead to the TV; yellow once the TV shows BeatBau, last picture then shows how to stop; white again after; still with Reduce Motion |  |  |  |       |
| 30 | The dino in every colour: cute, not scary; stage, picker, round face (fins and bumps inside); snout and fins turn in a spin, legs stay thick, outlined tail from behind; a thin darker edge round the arms, legs, body and tail, none on the head or feet (I-029); the roar turns to the side, stamps forward with the other foot each count, claws out; dino face on the train card clear with another dancer, who stomps (F14); a stomp and 🦖 between a jump and a clap each stamp down before the next card (I-027). Since F18 the dino is locked until Rex is beaten: win the battle first, or check a build from before F18 |  |  |  |       |
| 31 | Battle (F18): opens from the jungle's island (F23) and the Copy stone on the jungle's map (F21); the intro is clear and the X skips it, a double tap on it doesn't close the battle (the X dimmed during "Jetzt du!", I-028); "Jetzt du!" follows and Rex starts at once; Rex's phrase twice with his cards lit; ▶ only with every wagon filled, the dancer starts at once; ✓ on right cards; wrong answer: wobble, first wrong card orange, Rex dances it again; after two misses the lost wagons and cards puff away and a wand twinkles over Rex; 👁 starts Rex at once (no count-in) and ? works; no sign over Rex on a wrong answer; right: amazed, next round by itself |  |  |  |       |
| 32 | Groove: the demo (finger, dots) explains the drum; ▶ counts in 5-6-7-8; speaker, wired, AirPods: a tap on the beat sparkles; a steady child passes (5 of 8); a little early or late still hits; fair with Bluetooth? Note `GrooveJudge.window` / `tapLatency` |  |  |  |       |
| 33 | Groove with the sound on a TV: still fair? The TV shows Rex and the dancer big, the round dots, the sparkle |  |  |  |       |
| 34 | Win: the child's dancer steps off, Rex dances the Roar alone in the middle, stars, the 🦖 card pops in with an open padlock (unlocked, not a button), the green ✓ (the only button, I-036) gives the overworld with the dino on Ice (F23), and the studio with the dino and 🦖; relaunch: still yours, Rex's stars on the jungle's map; rematch from the Dance-Off stone, from memory, "Jetzt du!" first; after a relaunch the first battle shows the intro again; before: the dino grey and faint, opens the jungle's map |  |  |  |       |
| 35 | Battle interruptions (call while Rex dances: ▶ shows him again; lock while the child dances: back to the turn, cards kept) and Reduce Motion (no wobble or hop; the star over Rex shows when he is amazed) |  |  |  |       |
| 36 | Long wave (F20): the tray's wave shows two small wagons; a tap flies it onto wagons 1–2 as one; a full pair-less train (cards on 1, 3, 5, 7) shakes; tapping either half takes it off |  |  |  |       |
| 37 | Long wave playing: the pair stays lit for both beats, its dots fill one per beat, the dancer waves the same hand twice, and a second wave right after it the other hand, for every dancer; Jetzt du! shows the card after the wave as next; the TV strip draws the wave over two counts |  |  |  |       |
| 38 | Long wave dragged: over either half the whole pair lifts; onto two cards they swap; a clap dropped on a wave whose other half has no room flies back; VoiceOver reads "Counts 1 and 2: Wave" (de: "Zählzeiten 1 und 2") |  |  |  |       |
| 39 | Long shake (F20): the tray's shake shows two small wagons and fills a pair like the wave; playing, the dancer shakes one way for both beats and a second shake right after it the other way; with the robot, its 🤖 card is long too and keeps the same forearms for both beats |  |  |  |       |
| 40 | Outlines (I-034): in every colour, the cat's dress and puffed sleeves, the dog's T-shirt and sleeves, and the boy's T-shirt and the girl's dress and sleeves have a thin edge in a darker shade of the clothes; the boy's T-shirt edge is a darker yellow (or pink, blue…), not denim; arms, paws and heads have no edge |  |  |  |       |
| 41 | Long spin and jump (F20): the tray's jump and spin show two small wagons and fill a pair; playing, the jump goes up on the first count and lands with a ta-da (knees bent, arms wide) on the second; the spin turns once, smoothly and always the same way, over its two counts; two spins in a row keep turning forward; the robot and the dino dance both |  |  |  |       |
| 42 | A battle with long cards (F20): the intro's joy is one long jump; round 2 the dancer jumps and spins long while you drum; round 3 Rex's row shows jump and spin twice as wide, lit for both counts; the tray's jump and spin go on a free pair of the answer train; a wrong card lights the whole wagon; after two misses the phrase gets shorter on a whole card (six counts to four) |  |  |  |       |
| 43 | Places (F22): the jungle picked in the dancer picker shows behind the dancer, who stands on the grass, on every iPhone size and in landscape; playing, the jungle's beat (log drums, marimba, birds) and the leaves, volcano, flowers and fireflies move on the beat, also on the TV; the studio picked while playing starts again in its beat; Battle Rex is in the jungle with its beat and the drum is still fair; smooth on the 12 Pro with the TV on; the jungle kept after a relaunch |  |  |  |       |
| 44 | The penguin (F15) in every colour: clearly a penguin, black and white, hat and scarf in the colour; stage, picker, round face (bobble and brim inside); a penguin, not a person in a costume: no shoulders, short orange legs with no knee, flippers that never bend at an elbow (I-038); flippers look like flippers with a thin dark edge; in a spin its face slides round its head and stops at the edge, the beak sticks out side on, from behind all coat with hat and scarf band; four 🐧 in a row: leans over one foot, the other a little up, the flipper on that side flicks out, rocks onto the other foot each count, calm enough for a child of 4–8 to copy; a sway, then claps: the flippers swing smoothly, never snapping round (I-039); the robot (and the dino, once won) sways in its place, the penguin face on the 🐧 cards |  |  |  |       |
| 45 | The jungle's map (F21): the jungle's island (F23; and the locked dino in the picker) opens it; the jungle whole and in colour from the start (D20), the Copy stone pulsing, the others faint; the Copy stop plays the whole band; passed: one bar of the jungle at once, no 5-6-7-8, Rex standing by (not dancing, so he doesn't look won, I-037), ✓ goes back to the map, the stone has a tick and stars, the Groove stone pulses; the finale won: the dino joins; the map on the TV; with Reduce Motion nothing pulses |  |  |  |       |
| 46 | Ice (F21): with Rex beaten, Ice's island, with the penguin in its berry hat and scarf, opens Ice's map, whole from the start (D20): blue, the northern lights flaring on the beat, the stars twinkling in turn and the snow drifting; the jungle's map shows Ice at the top right (grey and faint before Rex is beaten, can't be tapped) and Ice's shows the jungle at the bottom left; the Copy stop plays the bass, hi-hats, glockenspiel and chimes; passed: one bar at once, no 5-6-7-8, the penguin standing by, not dancing (I-037); the penguin won: the penguin joins; Ice in the picker's places once Rex is beaten, the dancers clear against it; VoiceOver says "Pinguin", "Tanz des Pinguins"; with Reduce Motion nothing moves |  |  |  |       |
| 47 | The overworld (F23): after the splash, portrait and landscape on the smallest iPhone: the studio, the jungle, Ice, Candy (F25) and the fog on the dotted path, nothing cut off, every island easy to tap; the dancer on the jungle, which breathes; Ice and Candy grey and still and the fog faint with no face, a tap on them does nothing; the studio's island opens the studio, its map button goes home and stops the music; the jungle's island opens its map and its X comes back; Rex won: back on the overworld with his stars, the path grows to Ice, which wakes, the dino stands on it; only once (not after a rematch or a relaunch); the first battle after a launch still starts on time; the TV shows the overworld, then the studio; a locked dancer in the picker still opens its map from the studio; with Reduce Motion nothing breathes; VoiceOver "Tanzstudio", "Rex' Dschungel, du bist hier", "Nebel", "Karte" |  |  |  |       |
| 48 | The Show (F24): on the jungle's map, portrait and landscape on the smallest iPhone, the Show's stone (a little stage) at the bottom right, off the path, clear of the stones and the dance-off, open from the start; it opens the practice field with your own dancer in the whole jungle and the jungle's four cards (Ice's five in Ice); ▶ shows with the first card; tap and drag the cards as in the studio, long cards on a pair; ▶ dances it once after 5-6-7-8 to the whole band, on the beat, the counts lighting in turn, and ▶ stops it; the first dance done sparkles, VoiceOver says "Geschafft!", and back on the map the stone has a tick (no stars) while the Groove stone stays closed; the dancer's face picks another dancer with no places, the dino locked until Rex is won; the TV shows the dancer and the eight counts; VoiceOver: "Übungsplatz: dein eigener Tanz", "Deinen Tanz tanzen"; with Reduce Motion the sparkles only fade |  |  |  |       |
| 49 | The gingerbread man (F25): a cookie on the stage and as the small face in the picker, crust, specks and icing clear, bow tie and buttons in the chosen colour; the Cookie Hop tips over one foot, then the other, stiff, on the beat, smooth on the oldest iPhone and on a TV; the other dancers jump on that card; the highlights in his, the dino's and the penguin's eyes are round (I-041); VoiceOver says "Lebkuchenmann", "Kekshopser" |  |  |  |       |
| 50 | Candy (F25): with the penguin beaten the path grows to Candy; five islands on the smallest iPhone, portrait and landscape, all easy to tap; Candy's island, with the gingerbread man in a blue bow tie, opens Candy's map, whole and in colour; Ice's map shows Candy at the top right (grey and faint before the penguin is beaten, can't be tapped) and Candy's shows Ice at the bottom left; the white path easy to see on every map, also on Candy's cream stripes; playing, the lollipops nod on the beat, the gumdrops hop and the sprinkles pop; from the phone's own speaker the pops, the bass and the crunch all come through, as loud as the jungle and Ice; the drum fair with 6 beats of 8; won: he dances his Cookie Hop alone and joins, the 🍪 card on the studio's shelf; Candy in the picker's places once the penguin is beaten, every dancer clear against it; smooth on the oldest iPhone with the TV on; VoiceOver says "Zuckerland des Lebkuchenmanns", "Tanz des Lebkuchenmanns"; with Reduce Motion every world stands still while it plays (I-042) |  |  |  |       |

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
