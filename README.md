# BeatBau (alpha)

[![CI](https://github.com/borozanov/beat_bau/actions/workflows/ci.yml/badge.svg)](https://github.com/borozanov/beat_bau/actions/workflows/ci.yml)

A kids' dance studio where the child is the choreographer. Put picture cards on an
8-count "beat train", watch the character dance them to music, then dance along in
"Jetzt du!" mode. Or travel the worlds, the jungle, Ice, Candy and Clouds: play their stops, make up
dances on their practice fields, and win each champion, Rex the dino, the penguin, the
gingerbread man or the unicorn, in a Dance-Off (F18, F21, F24, F25, F16). Goals and progress,
but never a failure screen: BeatBau judges memory and keeping the beat, never the child's body
or taste. German first, English second.
Everything runs on the device: no network, no accounts, no analytics, no third-party code.

**Roadmap:** [docs/ROADMAP.md](docs/ROADMAP.md) · **Architecture:** [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) · **Issues:** [issues/todo.md](issues/todo.md)

## Run it

Requirements: Xcode 27 (built and tested with 27.2 on CI and 27.3 on the Mac). Deployment target is iOS 17.

1. Open `BeatBau.xcodeproj`.
2. Pick the `BeatBau` scheme and an iPhone simulator or device, then Run.

From the command line:

```bash
xcodebuild build -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

**Unit tests** run on the Mac itself, with no simulator, in about a second. This is the fast loop:

```bash
cd Packages/BeatBauCore && swift test
```

```bash
cd Packages/AvatarKit && swift test
```

```bash
cd Packages/WorldKit && swift test
```

**The app icon and the store graphics** are drawn by a script from the app's own dancers and colours
(R5). It puts the icon into the app and everything else into `build/brand/`:

```bash
cd Tools/BrandKit && swift run brandkit
```

**Integration and iOS-only tests** run on the iPhone simulator (real iOS file system, audio
session notifications):

```bash
xcodebuild test -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:BeatBauTests
```

**UI smoke tests** drive the real app on the simulator. They start on the overworld and open the
studio from its island, as a child does: build a routine, play it, Jetzt du!,
relaunch and find the dancer restored and the train empty; keep the jungle as the place after a
relaunch (F22); open the jungle's map from its island with only its Copy stop open, pass it and find Groove open,
find the way to Ice closed until Rex is beaten and the jungle's steps open from Ice (F21); find
Candy open once the penguin is beaten, and the locked gingerbread man opening it (F25); the same
for Clouds, the gingerbread man and the unicorn (F16); open a world's Show beside its closed stones,
dance there to the end and find the tick on its stone, its dancer picker without places (F24);
double-tap the X during Rex's intro and stay in the battle; find the dino locked and the locked
dino or penguin opening the jungle's map, and keep a won dino after a relaunch (F18, F21); find
the jungle open and Ice closed on the overworld, Ice open once Rex is beaten, and go home from the
studio (F23). They take a few minutes and need the simulator's audio
output. Each test uses its own empty storage folder, so they never touch your own routine:

```bash
xcodebuild test -project BeatBau.xcodeproj -scheme BeatBau -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:BeatBauUITests
```

To see the English version on a German device (or the reverse), add the launch argument
`-AppleLanguages "(en)"` in the scheme, or change the simulator language.

### Continuous integration

Every pull request (and every push to `main`) runs `.github/workflows/ci.yml`. One Mac, GitHub's
`xcode-27` runner with Xcode 27.2, runs the stages one after the other:

1. **Unit:** the CI scripts and `swift test` for AvatarKit, BeatBauCore and WorldKit, with no simulator.
2. **Integration:** the app's tests on the iPhone 18 Pro (iOS 27.2) simulator. It starts only
   after all unit steps passed. The simulator is booted once before it, in a step of its own.
3. **UI smoke:** on the same simulator, still running, after integration, on every push to `main` and on demand
   (Actions → CI → Run workflow, on any branch), but not on pull requests: it keeps the Mac
   several more minutes. When a UI test fails, the job log shows its message and each step
   with its time.

A failed run keeps its `.xcresult` bundles as a downloadable artifact. The stages share one
Mac because GitHub's Xcode 27 machines are scarce: a job that gets none within 15 minutes is
cancelled ("not acquired"). A small Linux workflow, `retry-no-mac.yml`, then re-runs that job
once.

A pull request that changes only docs (Markdown files, `docs/`, `issues/`) skips the Mac: a
small Linux job checks the changed files first. Pushes to `main` always run
everything. A last Linux job, **CI passed**, is green when every job passed or was skipped on
purpose; it is required to merge into `main`. CI runs of pull requests from outside contributors
wait for the owner's approval.

A new push to a pull request cancels the run of the push before it. On `main` a run that has
started always finishes; merges that come meanwhile wait, and only the newest of them runs next,
so a burst of merges is tested at most twice and the last merge is always tested.

## How to use it

- **Start:** Bau hops above the app's name for about 3 seconds, then the overworld appears.
- **The overworld (F23):** a sea with islands along a dotted path: the studio (a little stage with
  a house on it), the jungle, Ice, Candy, Clouds, and one foggy island beyond. Each world's island is a round
  window onto the world, whole and in colour once it is open (D20), with its champion's face; a beaten world
  shows its stars. Your dancer stands on the world you're in now, which gently breathes (not
  with Reduce Motion). A world not open yet is grey and still and can't be tapped (no padlock); the
  fog has no face. A tap on the studio's island opens the studio; its map button (bottom left of
  the stage) goes back to the overworld and stops the music. A tap on a world's island opens its
  map; its X comes back here. After a champion's Dance-Off is won, the overworld shows again, the
  dotted path grows to the next island, which wakes from grey, and your dancer stands on it (with
  Reduce Motion it is simply there); a rematch doesn't grow it again.
- **The train and the shelf:** the eight counts are wagons on a track (an empty wagon has a
  dashed outline); the cards to choose from stand on the shelf below.
- **Build:** tap a card on the shelf: it flies to the next free count and the phone ticks.
  When all eight counts are taken, the train shakes and nothing changes. To put a card on a
  particular count, drag it there.
- **Rearrange:** drag a card from one count to another; two cards swap places.
- **Sides:** put the same card on two counts in a row and the dancer switches sides: a stomp
  with one foot, then the other; a sway left, then right. A stomp lifts a foot and
  stamps it down within its own count, so it looks finished next to any card.
- **Long cards:** the jump, the spin, the wave and the shake (two small wagons on their cards; the
  robot's dance too, as it stands in with the shake) last two counts: one wagon over counts 1–2,
  3–4, 5–6 or 7–8, lit for both beats. The jump goes up and lands with a "ta-da"; the spin turns
  once over both beats; the wave and the shake keep one side, and the next long card uses the
  other side. Battles hold long cards too: Rex's rows and the answer train show them wide. A tap puts
  it on the first free pair; dragged, it lands on the pair under your finger and swaps with the
  cards there.
- **Remove:** tap a filled count, or drag its card off the train.
- **The robot's own move:** with the robot as the dancer, the shelf has one more card, 🤖, the
  robot dance: it turns to the side and its stiff arms snap from pose to pose. Choose another dancer and the card stays
  on the train with a small robot face in its corner; the other dancer shakes instead.
- **The dino's own move:** with the dino as the dancer, the shelf has one more card, 🦖, the
  roar: the dino turns to the side, tucks up its little clawed hands and lifts a knee, then
  stamps a step forward and thrusts its claws out ("rawr!"), all within its count; the other
  foot on the next count.
  Choose another dancer and the card stays on the train with a small dino face; the other dancer
  stomps instead.
- **Clear all:** the bin next to play takes every card off the train. It then turns into an
  arrow that brings them all back, until you change the routine again.
- **Controls:** repeat (×1, ×2, ×4), play/stop and the bin. Every performance counts in (5-6-7-8).
- **Dancer:** the round face at the top left of the stage opens the dancer picker: choose Bau,
  the boy, the girl, the dog, the cat, the robot, the dino, the penguin, the gingerbread man or the unicorn, and yellow, pink, blue, green, purple or grey. Both rows
  scroll sideways. A picked dancer hops and a picked colour pops (not with Reduce Motion). The
  colour stays when you switch dancer. The dino has to be won: it is locked until the child beats
  Rex, the dino, in a Dance-Off battle (F18). In the picker it shows grey and faint, with Rex's
  face; a tap on it opens the jungle's map. The penguin (F15) is won the same way, from the penguin
  itself in Ice, the second world (F21); before Ice is open, a tap on it opens the jungle, the way
  there. The gingerbread man (F25) is won from himself in Candy, the third world, and the
  unicorn (F16) from itself in Clouds, the fourth.
- **Place (F22):** the dancer picker's third row is where the studio dances: the studio as it has
  always looked, the jungle, Ice once Rex is beaten (F21), Candy once the penguin is (F25), or Clouds once the
  gingerbread man is (F16), each a small picture of its backdrop. The jungle puts leaves, a
  volcano, flowers and fireflies behind the dancer, and its own beat (log drums, marimba, birds)
  plays instead of the studio's. On the beat the leaves sway, the volcano puffs, the flowers bob and
  the fireflies take turns (still with Reduce Motion). A new place while a routine plays starts it
  again from the top in the new place's music. The place is kept between launches, and the TV
  shows it too.
- **Rex's jungle (F21):** the jungle's island on the overworld (F23), or the locked dino in the
  dancer picker, opens the jungle's map. The jungle is whole from the start (D20): its leaves,
  volcano, flowers and fireflies, and its whole band, at every stone. A path of three stones: copy
  Rex's dance, drum with Rex, and the Dance-Off with Rex himself, one new dance to copy (I-045). Each
  stone is one round, saved the moment it is passed, so it is still there after the app is closed. The
  next stone gently pulses; later ones are faint until the one before is done. A stone passed
  plays one bar of the jungle at once, with no 5-6-7-8, while Rex just stands by: he isn't won
  until the Dance-Off (I-037). A ✓ goes back to the map, where the stone has a tick and its stars
  and the next stone opens. Every stone stays open after Rex is beaten, to play again for stars.
- **The penguin's Ice (F21):** once Rex is beaten, Ice's island opens, with the penguin's face in
  a berry hat and scarf, and opens Ice's map; on the jungle's map, Ice shows at the top right (faint until
  Rex is beaten), and Ice's map leads back to the jungle at the bottom left. Ice is whole from the
  start (D20): blue mountains, sea and icebergs, the northern lights flaring on the beat, twinkling
  stars and drifting snow, with a round bass, crisp hi-hats and a glockenspiel. Copy the penguin's
  dance (sway, clap and a long wave, shown twice), drum with the penguin, then beat the penguin in
  the Dance-Off, and the penguin and its 🐧 Waddle card are yours. Ice is slow, with long cards in
  every round.
- **The gingerbread man's Candy (F25):** once the penguin is beaten, Candy's island opens, with the
  gingerbread man in a blue bow tie, and opens Candy's map; Ice's map shows
  Candy at the top right, and Candy's leads back to Ice at the bottom left. Pink and mint candy
  hills under a mint sky, lollipops that nod on the beat, gumdrops that hop and sprinkles that pop,
  to bubbly pops, a bouncy bass and the crunch of a biscuit. Copy his dance (clap, stomp and a long
  jump, shown twice), drum with him (6 beats of 8 pass here, one more than before), then beat him in
  the Dance-Off, and he and his 🍪 Cookie Hop card are yours.
- **The unicorn's Clouds (F16):** once the gingerbread man is beaten, Clouds' island opens, with the
  unicorn in pink, and opens Clouds' map, the last world so far; Candy's map shows Clouds at the top
  right, and Clouds' leads back to Candy at the bottom left. A bright blue sky over soft clouds, with
  a rainbow that lights up one colour a beat, a sun that turns and raindrops that glint, to a harp,
  falling bells and an airy pad. Copy its dance (stomp, clap, a long spin, stomp, clap: six counts,
  longer than any before, but it comes back to the way it began), drum with it (5 beats of 8 pass),
  then beat it in the Dance-Off, and it and its 🦄 Gallop card are yours.
- **A world's Show, its practice field (F24):** on every world's map, a stone with a little stage
  sits at the bottom right, off the path, open from the start. It opens a practice field in the
  whole world: your own dancer on the stage (its face, top right, picks another dancer, without
  places; one still to be won stays locked), the train, and a shelf of the world's cards (the
  jungle's stomp, clap, jump and spin; Ice's sway, clap, wave, shake and spin; Candy's jump, clap,
  stomp, spin and shake; Clouds' stomp, clap, spin, sway and jump). Tap or drag cards
  onto the train as in the studio; ▶ shows with the first card and dances it once, after 5-6-7-8,
  to the world's band. Nothing is judged and nothing waits for it: the first dance done sparkles,
  and back on the map (the X) its stone has a tick. The dance isn't kept once you leave. The TV
  shows your dancer and the eight counts.
- **Battle Rex (Dance-Off, F18):** a stone on the jungle's map opens a battle. It takes place in
  Rex's jungle (F22): the whole jungle behind both dancers, and its whole band (D20). The first battle after the app starts shows a short intro of how it goes (it
  comes back at every launch, even after a win): Rex dances two moves, their
  cards go on the train, your dancer copies them, and both jump for joy (the X skips it, ? shows
  it again). Then "Jetzt du!" fills the stage, and Rex starts at once, with no 5-6-7-8. While
  "Jetzt du!" shows, the X is dimmed, so a quick second tap doesn't close the battle (I-028).
  The first stone and the Dance-Off are Copy: Rex dances a phrase, and in the first battle his cards stay
  in view on his own row. Put the cards on your train (tap a card, tap a wagon to take it off),
  then ▶ (it shows once every wagon has a card): your dancer dances it at once and each right
  card gets a ✓. Right, and Rex is amazed; not yet, and he wobbles, the first wrong card glows orange and
  Rex dances it again; after two misses he makes the phrase shorter: the last wagons and his last
  cards puff away in sparkles and a magic wand twinkles over him. 👁 shows Rex again at once,
  without the count-in, at any time. The second stone is Groove: Rex shows it with a finger tapping the drum on every beat; then press
  ▶, get ready with the 5-6-7-8, and tap the big drum on every beat while your dancer dances; a hit sparkles and fills a dot,
  5 beats of 8 pass. Win the Dance-Off, and your dancer steps off: Rex, the hero now, dances his Roar alone,
  1–3 stars show, the 🦖 Roar card pops in with an open padlock and sparkles (a new dance,
  unlocked; it is shown, not tapped), and a big green ✓ finishes the battle: the dino is now yours,
  the map closes onto the overworld, where the path grows to Ice and the dino stands on it, and in
  the studio it dances with its 🦖 card on the shelf (I-036, F23). The Dance-Off stone on the jungle's map opens a new battle for
  more stars, from memory ("Jetzt du!" opens it; the intro only in a launch's first battle). Never a
  "you lost", a timer or lives. Interrupted? ▶ shows Rex again.
- **Jetzt du!:** the orange button. It starts straight away with the same music and count-in.
- **On the TV (F9, iOS 27 and later):** a parent turns on Screen Mirroring: swipe down from the
  top-right corner to open Control Center, tap Screen Mirroring (two overlapping rectangles) and
  pick an Apple TV or an AirPlay TV. The AirPlay button on a music player only sends the sound, not
  the picture. The TV then shows BeatBau's own stage instead of a copy of the phone: the dancer,
  big, and the eight counts with the one being danced lit. In Jetzt du! it shows the dancer next
  to the big card, the counter and the next card. The phone keeps the studio, and the music plays
  on the TV. The TV button in the stage's bottom-right corner shows these steps in pictures, and
  is lit (yellow) while the TV shows BeatBau; with the TV on, its pictures show how to stop. While
  the phone shows the overworld, the TV shows it too, standing still (F23). On
  older iOS versions there is no TV button and the TV simply mirrors the phone.

## Architecture

The full, maintained description is [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Quick map:

```
Packages/
  AvatarKit/     the dancer: moves, rig, motion, skins, figures, AvatarView (Swift package)
  WorldKit/      how a world looks and sounds: world IDs and names, the world sounds, the backdrops (the studio, the jungle, Ice, Candy, Clouds), SceneCue (Swift package, F22, F21, F25, F16)
  BeatBauCore/   platform-neutral app logic, builds and tests on macOS    (Swift package)
    Models/        Routine, DancerSelection, Choreography (playhead → StageCue), QuestProgress
    Timing/        BeatClock, PlayheadPosition, PerformancePlayer, Transport + FrameTicker protocols
    Audio/         AudioSessionEvent + response rules, the audio warm-up
    Persistence/   file codecs, JSON repositories, StorageBootstrap (launch migration)
    Ownership/     QuestBook, AvatarOwnership, OwnedAvatars (which dancers the child owns, F18), OpenPlaces (the places open to the child, F21), QuestSession (the intro once per launch), QuestSeed (UI tests)
    Store/         StudioStore, DancerStore, SplashStore, BattleStore, WorldMapStore, OverworldStore, ShowStore (@Observable, all collaborators injected)
    Studio/        TrainBoard (the train and tray for the studio and a Show, F24), TrainLayout, TrayLayout, CardDragState
    Quest/         Battle, RivalScript, AnswerTrain, CopyCheck, GrooveJudge, Stars, BattleTray, PhraseLayout (the battle's pure rules, F18, F20);
                   WorldScript, WorldPath, StopID (the worlds' rules, F21), WorldShow (a world's Show, F24); Overworld (the islands, F23)
    Tests/Unit/    all unit tests (swift test, no simulator)
BeatBau/                                                                  (iOS app target)
  Audio/         AudioTransport (AVAudioEngine), DisplayLinkTicker, reading audio notifications
  Views/         StudioView, StageView, DancerPickerView, BeatTrainView, WagonSlot, MoveTrayView,
                 MoveCardView, ControlsBar, NowYouView, SplashView, ChampionLabels, CardDrag (gesture), Theme
    Battle/      BattleView, BattleStageView, AnswerTrainView, DrumPadView, VictoryPanel (F18)
    World/       OverworldView, the first screen (F23); WorldMapView, a world's map (F21); ShowView, its practice field (F24)
    TV/          TVStageView, TVNowYouView, TVBattleView, TVGuideView, TVWorldMapView, TVOverworldView, TVShowView (F9, F18, F21, F23, F24)
  BeatBauApp     composition root: the only place real audio/disk/display-link are created
BeatBauTests/                                                             (iPhone simulator)
  Integration/   JSON repositories and launch migration on the real iOS file system
  Platform/      reading AVAudioSession notifications (iOS-only types)
BeatBauUITests/  UI smoke tests (XCTest): build → play → Jetzt du! → relaunch (empty train, dancer kept); the place (F22); the maps and the battle (F18, F21); the overworld (F23); the Show (F24)
Tools/
  BrandKit/      draws the app icon and the store graphics (Swift package for the Mac, not part of the app, R5)
```

### How sound and picture stay together

- `WorldSound` (WorldKit) renders one 8-count bar of the place's music and one 4-beat
  count-in into sample arrays.
- `AudioTransport` queues them back to back on an `AVAudioPlayerNode` (count-in, then the
  bar once per repeat). Buffers follow each other on exact sample boundaries.
- At 90 BPM and 44.1 kHz one beat is exactly 29,400 frames, so there is no rounding.
- Every display frame, `DisplayLinkTicker` asks the store to `tick()`. The store reads the
  player node's sample position (advanced by the host time since the last render and
  moved back by the output latency) and hands it to `BeatClock`.
- `BeatClock` is pure math: frame in, musical position out (count-in or routine, count,
  repeat, on-beat or off-beat). The lit slot, the character pose and the Jetzt du! card
  are all derived from that one position. There is no `Timer` and no second clock, so
  nothing can drift.

### Character

The dancer lives in AvatarKit. The app only sends a `StageCue` (which move, which beat,
on- or off-beat); AvatarKit's `Performer` picks the pose and `AvatarView` draws
it. `Pose` holds joint angles for two arms and two legs (which can also swing forward, out of the
body's plane) plus tilt, sway, lift and spin. Each
move has two keyframes: the character hits the on-beat pose on the beat and relaxes to the
off-beat pose. The pose is the view's animatable data, so one SwiftUI spring per change
interpolates every joint. The lower foot is always placed on the ground, which makes
crouches, stomps and jumps look right without extra data.

There are ten dancers: Bau (the starter), a boy, a girl, a dog, a cat, a robot, a dino, a
penguin, a gingerbread man and a unicorn; all but the last four are everyone's. Each of those is won
in its world's Dance-Off: the dino in the jungle (F18), the penguin in Ice (F21), the gingerbread
man in Candy (F25), the unicorn in Clouds (F16). They share one
skeleton and one set of moves; each has its own figure (Bau's round body; the children's hair and
clothes; the dog and the cat, standing up to dance, with ears, muzzle and tail; the robot's metal head
with a screen face and an antenna; the dino's snout, fins, chubby body and long tail; the penguin's
bowling-pin body, stiff flippers, beak, short orange legs and feet, bobble hat and scarf; the
gingerbread man's biscuit and icing; the unicorn's horn, rainbow mane and tail), and the skin's
colours paint it. The children's skin and hair, the dog's and the cat's fur, the robot's metal, the
dino's belly and the penguin itself stay the same in every colour: the penguin's colours are its
hat and scarf, the gingerbread man's his bow tie and buttons, the unicorn's the star round its neck
and its hooves.

One-sided moves switch sides every count (F1): stomp, wave, sway, shake, step-touch, the robot
dance, the roar and the waddle are danced as made on counts 1, 3, 5, 7 and mirrored on 2, 4, 6, 8, so two stomps in a row
stamp one foot and then the other. A long card (wave, shake, robot dance) keeps one side for both its
counts, and the next one takes the other side. Clap, jump and spin look the same on both sides.

The robot also has a move of its own, the robot dance (F13), the first **special move**: it
belongs to one dancer, and every other dancer dances a core move instead (shake). A special
card in the train shows its owner's face while someone else dances. The dino's roar (F14) is the
second: every other dancer stomps instead. The penguin's waddle (F15) is the third: it rocks from
foot to foot, one foot each card, flicking out the flipper on the lifted foot's side as if balancing,
and every other dancer sways instead. The gingerbread man's Cookie Hop (F25) is the fourth, a long
card: stiff as a biscuit, arms straight out, he tips over one foot with a little hop, then over the
other, and every other dancer jumps instead. The unicorn's Gallop (F16) is the fifth, a long card
too: it prances like a pony, one knee high and both front hooves hanging, then the other knee, and
every other dancer jumps instead.

## Assumptions and decisions

- **Existing project reused.** The folder already held an Xcode template project, so the
  app is built inside it; XcodeGen was not needed. Bundle ID is left as it was
  (`com.getbetter.guide.BeatBau`).
- **Default actor isolation removed.** The template set `SWIFT_DEFAULT_ACTOR_ISOLATION =
  MainActor`. It was removed so the model and timing types stay plain, non-isolated Swift;
  UI and audio types are marked `@MainActor` explicitly.
- **No mirror switch, no left/right cards: sides switch by themselves.** A one-sided move
  changes sides every count (F1), so a row of the same card alternates. Inside AvatarKit a
  sided move is defined once and mirrored as a pose transform (limbs swap sides; tilt and sway
  change sign; the way the dancer faces stays), so there is no second set of poses to maintain. Left/right cards were
  left out: the tray has no room for about six more, and young children often don't know left
  from right yet.
- **Count-in** is always on in the studio: four clicks shown as 5-6-7-8, the character stands
  still during it. A battle leaves it out where nothing needs getting ready: after "Jetzt du!",
  for 👁, and for a Copy answer; the drum's turn keeps it.
- **Changes while playing.** Card and skin changes show immediately; a repeat change takes
  effect on the next play.
- **Moving a card onto an occupied count swaps** the two cards, so nothing is lost.
- **Audio session is `.playback`**, so music plays even with the silent switch on and
  pauses other audio.
- **Jetzt du! starts automatically** and offers a big play button when the routine ends.
- **Layout.** iPhone shows the train and tray as two rows of four so every target stays
  above 60 pt; wide screens (iPad) show one row of eight.
- **Text** is limited to the move labels, "Jetzt du!" and the app's name on the splash. Everything
  else is an icon with a localized VoiceOver label.
- **Tests use Swift Testing** (the UI tests XCTest), named `test_<method>_<condition>_<expected>`.

## Known limitations

- **Bluetooth latency.** The playhead is shifted by the latency iOS reports. Some
  Bluetooth headphones and speakers report it inaccurately, which would show as a
  constant offset (never as drift).
- **Hit timing.** The pose change starts on the beat and eases into the move over half a beat
  (`Performer` picks the curve and the duration, `AvatarView` animates it; AvatarKit), so the "hit"
  lands slightly after the click. A small visual lead could be added if it feels late on device
  (M1.3).
- **No endless loop.** The longest performance is count-in plus four repeats (about 22 s).
  "No drift over two minutes" is covered by a unit test that checks an hour of beats
  frame by frame, not by a two-minute listening test.
- **Audio interruptions** (a phone call, Siri, an alarm, unplugged headphones) stop playback;
  the child presses play again. Playback never resumes by itself, on purpose: music should not
  start by surprise after a call. If the system's audio services restart, the next play uses a
  fresh audio engine.
- **Spin** is a long card (F20): it turns one full circle over its two beats, a quarter turn at a
  time, always the same way.
- **Character art** is drawn from simple shapes (Bau, the boy, the girl, the dog, the cat, the robot, the dino, the penguin, the gingerbread man, the unicorn); card pictures are emoji.
- **One look per child.** The boy and the girl each have one skin tone and hair colour for now
  (decision D8 in the plan).
- **The TV (F9) only starts from Control Center.** Apps can't start Screen Mirroring (the iOS 27
  SDK has no way to), and an AirPlay button in the app would only move the sound, so BeatBau has
  none. Its TV button shows how, in pictures. iOS 27 and later.
- **The TV picture isn't corrected for its delay yet.** The TV shows the same beat as the phone,
  and AirPlay gets the picture to the TV a little later than the sound may arrive. How late is
  measured on real TVs first (device checks 24–28), then the TV picture draws that far ahead,
  from the same clock.
- **The drum (Groove, F18) isn't tuned on devices yet.** A tap counts within ±180 ms of the beat,
  judged on the audio clock with the output latency taken off. Whether that is fair with
  Bluetooth headphones and over AirPlay, where iOS may misreport the latency, is device checks
  32–33; the window and a touch delay are named constants to tune there.
- **Empty counts in a battle.** Phrases sit on the first counts of the 8-count bar. Rex shows the
  4-count phrase twice, so his bar is full, but the child's 4-count answer leaves 4 counts with
  nobody dancing (about 2.7 s), and so does a 6-count phrase. The phrase lengths are tuned after
  the paper test (M4).
- **The path grows once per launch (F23).** After a champion's win the overworld remembers, until
  the app closes, which champions it has already shown beaten; nothing new is saved. If the app is
  closed between the win and the overworld showing again, the next launch shows the next island
  open, without the path growing to it. The growing itself can't be reached by the UI tests (they
  can't win Groove): it is unit-tested in BeatBauCore and checked by eye in device check 47.
- **The Show's dance isn't kept (F24).** The practice field starts with an empty train each time
  it opens, like a battle's answer; only its tick is saved. The routine gallery (F4) is what will
  keep dances.
- **Hardly verified on physical devices.** So far only checks 12, 16 and 24 are done, each on one
  iPhone 17 Pro; the rest below still needs real devices.

## What to test on real devices (iPhone 12 Pro, 13, 17 Pro)

Record the results in [docs/device-check.md](docs/device-check.md), one column per device.

Audio-visual sync
1. Fill all eight counts, set x4, play through the built-in speaker. The lit slot and the
   character's hit should land with the kick drum on every count, first to last.
2. Press play five times in a row. The first count-in click and the "5" should appear
   together each time (checks start-up latency, especially the very first play after launch).
   With Xcode attached, the console should show neither AVAudioSession's main-thread warning
   nor "Audio wasn't ready" or "Audio is still warming up" (I-014, I-022).
3. Repeat step 1 with wired headphones, AirPods and a Bluetooth speaker. Note any constant
   offset per output.
4. Film the screen at 240 fps with the speaker audible and compare the frame where a slot
   lights with the kick. Do this on the iPhone 12 Pro (60 Hz) and the 17 Pro (120 Hz).
5. During playback: lock the phone, take a call, pull the headphones out, switch apps.
   Playback should stop cleanly and play should work again afterwards, without the
   main-thread warnings from step 2.
6. Flip the silent switch: music should still play.

Drag and drop feel
7. Drag from the tray to a count with a small, fast finger movement. The card should
   lift after a few points of movement without a long-press.
8. Drop between two counts and on the panel edge: nothing should happen for a tray card.
9. Drag a card between counts (swap) and off the train (remove).
10. Let a child try it: do they drag or tap? Are the 60 pt targets big enough on the
    iPhone 12 Pro/13 (narrower than the 17 Pro)?
11. Start a drag near the bottom edge (home indicator) and the screen edges to see whether
    system gestures steal it.

General
12. Rotate between portrait and landscape in the studio and in Jetzt du! mode, also while playing.
13. Kill the app and relaunch: the train is empty with repeat ×1 (F11); the dancer (avatar and
    colour) is restored.
14. Switch the device language between German and English.
15. Jetzt du! from across the room in landscape: are the card and the counter readable from 2 to 3 m?
16. Switch dancer and colour in the dancer picker while a routine plays: the stage changes
    straight away and the dance keeps time. Are the faces in the picker big enough to choose by?
    Do the hop, the pop and the haptic on a pick feel fun rather than slow?
17. Clear all, then tap the arrow: every card comes back. Does a child understand the bin and
    the arrow without help, and is the bin far enough from play not to be hit by mistake?
18. Tap cards to fill the train: does a child understand where each card goes without help? Is
    the shake of a full train clear?
19. Train and shelf: can a child tell the wagons (where cards go) from the shelf (cards to take)
    without help? Are the empty dashed wagons clear?

Audio warm-up (I-022)
20. Connect AirPods or a Bluetooth speaker, launch, open the studio from its island at once, and
    tap play as soon as the studio appears.
    The screen answers touches straight away, the play button turns to stop at once, and the
    count-in starts as soon as the audio is ready. No main-thread warning in the console.
21. End a call and tap play straight away; plug AirPods in while a routine plays, then tap play
    again. The music starts once the audio is ready, and never starts by itself after the call.

The robot (F12, F13)
22. The robot (F12): pick it in every colour and play a routine with a spin. Does it look right
    on the stage, in the picker and in the round face at the top left (antenna and side discs
    inside the circle)? Does its screen face slide round its head as it spins?
23. The robot dance (F13): with the robot, does the 🤖 card look and feel robotic (turned to the
    side, sharp steps that hold, on the beat, forearms swapping every count)? Does it turn back to
    the front the short way when the next card is another move? Is the shelf with its fifth column still easy to tap and drag from
    on the 12 Pro and 13? Switch to another dancer: is the robot face on the train card clear,
    and does the shake look right in its place?

The TV over AirPlay (F9; an iPhone on iOS 27, an Apple TV, and an AirPlay 2 TV if there is one)
24. Turn on Screen Mirroring in Control Center: does the TV show BeatBau's stage (the dancer and the
    eight counts), not a copy of the phone? Does it stay while the dancer picker is open, and
    change to the Jetzt du! picture and back? Note the TV model.
25. Play a routine: does the music come from the TV? Film the TV at 240 fps with the sound on and
    measure how far the lit count is from the kick, as in step 4. Do the same on the phone's own
    screen. With Xcode attached, note the audio route and `outputLatency` in the console.
26. Turn mirroring on while a routine plays, then off while one plays: on, how does the jump look;
    off, does the music stop cleanly, and does the next play use the phone's speaker?
27. Lock the phone and switch apps while on the TV: playback stops, the TV goes back to the
    system's picture, and it comes back when BeatBau is open again.
28. From the sofa, 2–3 m away: are the dancer, the cards and the counter big enough? Switch dancer
    and colour on the phone while on the TV: does the TV change at once?
29. The TV button (bottom-right on the stage): without a TV it's white and opens the three
    pictures (swipe down, Screen Mirroring, TV), lighting up one after another. Follow them: does
    the TV start, and does the button turn yellow? Open it again: does the last picture show how
    to stop? Stop mirroring: does the button turn white again? With Reduce Motion on, do the
    pictures stand still?

The dino (F14)
30. Pick the dino in every colour: does it look cute, not scary, on the stage, in the picker and in
    the round face at the top left (fins and bumps inside the circle)? Play a routine with a spin:
    do its snout and fins turn with its head, its legs stay thick, and its outlined tail show from
    behind? Do its arms, legs, body and tail have a thin darker edge, and its head and feet none
    (I-029)? Put 🦖 on two counts in a row: does it turn to the side, tuck up its clawed hands, then
    stamp forward with the other foot each count and thrust its claws out? Switch to another
    dancer: is the dino face on the train card clear, and does the stomp look right in its place?
    Put a stomp and 🦖 between a jump and a clap: does each lift a foot and stamp it down before
    the next card lights up (I-027)?
    Since F18 the dino is locked until Rex is beaten: win the battle first (step 34), or check a
    build from before F18.

The battle (F18)
31. Tap the jungle's island on the overworld, then the Copy stone on the jungle's map: does the intro make clear what to do (Rex dances two
    moves, the cards go on, your dancer copies, both happy)? Does the X skip it, and does a quick
    double tap on it keep you in the battle (the X dimmed while "Jetzt du!" shows, I-028)? Does
    "Jetzt du!" follow, and does Rex then start at once (no 5-6-7-8) and dance his phrase twice with his cards
    lit on his row? Put cards on: does ▶ appear only once every wagon has one, does your dancer
    start at once, and do right cards get a ✓ as they are danced? Play a wrong answer:
    does Rex wobble, the first wrong card glow orange, and Rex dance it again? Does 👁 start Rex at once, without the 5-6-7-8? Does ? work? Is there no sign over Rex on a
    wrong answer (nothing that looks like a button)?
    Miss twice: do the last wagons and Rex's last cards puff away and a wand twinkle over Rex
    while he counts in, so the shorter phrase is clearly on purpose? Fix it: is Rex amazed, and
    is the stone won by itself?
32. Groove with the speaker, wired headphones and AirPods: does the demo (a finger tapping, the
    dots filling) explain the drum? Tap the drum on every beat. Does each
    tap on the beat sparkle, and does a steady child pass (5 of 8)? Tap a little early and a
    little late: still a hit? Does it feel fair with Bluetooth? Note what to change in
    `GrooveJudge.window` and `GrooveJudge.tapLatency`.
33. Groove with the sound on a TV (Screen Mirroring on): is the drum still fair? Does the TV show
    Rex and your dancer big, the round dots, and the sparkle on each hit?
34. Win: is the Dance-Off one new dance to copy, never the two stones before it again (I-045)? Does your dancer step off and Rex dance his Roar alone in the middle, do the stars
    show, does the 🦖 card pop in with the open padlock as a dance unlocked (and does nobody expect
    a tap on it to do something), and does the green ✓ (the only button) bring the overworld back,
    with the dino standing on Ice, and in the studio is the dino the dancer with its 🦖 card on the shelf? Relaunch: is the dino still yours, and does the jungle's map show Rex's stars? Is a
    rematch from the Dance-Off stone from memory ("Jetzt du!", no intro, Rex's cards only after a miss)? Close the app and
    open it again: does the first battle show the intro again? Before winning, is the dino in
    the picker grey and faint with Rex's face, and does a tap on it open the jungle's map?
35. Interruptions and Reduce Motion: a call or Siri while Rex dances (▶ shows him again; nothing
    starts by itself), the phone locked while your dancer dances (back to your turn, cards kept).
    With Reduce Motion on: no wobble, hop or sparkle burst, but the star over Rex shows when he is
    amazed (a wrong answer shows the orange card, nothing over Rex).

Checks 36 to 42 (the long cards, F20, and the clothes' outlines, I-034) are only in
[docs/device-check.md](docs/device-check.md).

43. Places (F22): pick the jungle in the dancer picker. Does the jungle show behind the dancer,
    with the dancer standing on the grass, on every iPhone size and in landscape? Play: is it the
    jungle's beat (log drums, marimba, birds), and do the leaves, the volcano, the flowers and the
    fireflies move exactly on the beat, also on the TV? Pick the studio while it plays: does it
    start again in the studio's beat? Battle Rex: is it in the jungle, with the jungle's beat, and
    is the drum still fair to it? Does the frame rate stay smooth on the iPhone 12 Pro with the
    jungle, the dancer and the TV picture? Relaunch: is the jungle still the place?

The penguin (F15)
44. Pick the penguin in every colour: is it clearly a penguin, black and white, with its hat and
    scarf in the colour, on the stage, in the picker and in the round face at the top left (the
    bobble and the brim inside the circle)? Is it a penguin, not a person in a costume: no
    shoulders, short orange legs with no knee, flippers that never bend at an elbow (I-038)? Do the
    flippers look like flippers, with a thin dark edge against the body? Play a routine with a spin: does its face slide round its head and stop
    at the edge, the beak stick out side on, and from behind is it all coat, with the hat and the
    scarf's band? Put 🐧 on four counts in a row: does it lean over one foot with the other a little
    up and flick out the flipper on that side, then rock onto the other foot each count, calm enough
    to copy? Put a sway, then claps: do the flippers swing smoothly, never snapping round (I-039)? Does a child
    of 4–8 see a waddle and copy it? Switch to the robot (and the dino, once won): does the
    penguin's face show on the 🐧 cards in the train, and does it sway in their place?

The worlds (F21)
45. The jungle's map (F21): does the jungle's island (and the locked dino in the picker) open it,
    whole and in colour from the start (D20), with the Copy stone pulsing and the others faint? In
    the Copy stop, does the whole band play? Pass it: does one bar of the jungle play at once, with
    no 5-6-7-8 and Rex standing by (not dancing), does the ✓ go back to the map, and does the stone
    show a tick and stars while the Groove stone pulses? Win the Dance-Off: does the dino join? Is
    the map on the TV? With Reduce Motion, does nothing pulse?
46. Ice (F21): with Rex beaten, does Ice's island, with the penguin in berry, open Ice's
    map, whole from the start (D20): blue, the northern lights flaring on the beat, the stars and
    snow? On the jungle's map, is Ice at the top right, grey, faint and not tappable before Rex is
    beaten? In the Copy stop, do the bass, hi-hats and glockenspiel all play? Pass it: does one bar
    play at once, with no 5-6-7-8 and the penguin standing by? Win: does the penguin join? Is Ice
    in the picker's places once Rex is beaten, with the dancers clear against it? With Reduce
    Motion, does nothing move?

The overworld (F23)
47. Launch: after the splash, is the overworld there, in portrait and landscape on the smallest
    iPhone, with the studio, the jungle, Ice, Candy, Clouds and the fog along the dotted path, nothing
    cut off and every island easy to tap? Does your dancer stand on the jungle, which breathes, while Ice,
    Candy and Clouds are grey and still and the fog faint with no face, and does a tap on them do nothing? Does
    the studio's island open the studio, and its map button (bottom left of the stage) go home and
    stop the music? Does the jungle's island open its map, and its X come back? Win the Dance-Off
    against Rex: after the ✓, is the overworld back with Rex's stars on the jungle, does the path
    grow to Ice, which wakes from grey, and does the dino stand on Ice? Does it grow only once (not
    again after a rematch, nor after a relaunch)? Does the first battle still start on time after
    a launch (the audio warms up on the overworld)? Does the TV show the overworld while the phone
    does, and the studio once it opens? Does a locked dancer in the picker still open its map from
    the studio? With Reduce Motion, does nothing breathe and is the path simply there? VoiceOver:
    "Tanzstudio", "Rex' Dschungel, du bist hier", "Nebel", and "Karte" for the map button?

The Show (F24)
48. On the jungle's map, in portrait and landscape on the smallest iPhone: is the Show's stone (a
    little stage) at the bottom right, off the path, clear of the stones and the dance-off, and
    open from the start? Does it open the practice field with your own dancer in the whole jungle
    and the jungle's four cards (Ice's five in Ice)? Does ▶ show with the first card? Do tapping
    and dragging work as in the studio, long cards on a pair? Does ▶ dance it once after 5-6-7-8
    to the whole band, on the beat, the counts lighting in turn, and does ▶ stop it? Does the
    first dance done sparkle, and VoiceOver say "Geschafft!"? Back on the map, does the stone have
    a tick (no stars) while the Groove stone stays closed? Does the dancer's face pick another
    dancer, with no places and the dino locked until Rex is won? Does the TV show the dancer and
    the eight counts? VoiceOver: "Übungsplatz: dein eigener Tanz", "Deinen Tanz tanzen"? With
    Reduce Motion, do the sparkles only fade?
49. The gingerbread man (F25), after the penguin in the picker: does he read as a cookie on the stage and as
    the small face in the picker, his crust, specks and icing clear and his bow tie and buttons in
    the chosen colour? Does his Cookie Hop tip him over one foot on the first beat and the other on
    the second, stiff, landing on the beat, and does it run smoothly on the oldest iPhone and on a
    TV? Do the other dancers jump on that card? Are the highlights in his, the dino's and the
    penguin's eyes round (I-041)? Does VoiceOver say "Lebkuchenmann" and "Kekshopser"?

Candy, the third world (F25)
50. With the penguin beaten, does the path grow to Candy, and are all six islands easy to tap on
    the smallest iPhone, in portrait and landscape? Does Candy's island, with the gingerbread man
    in a blue bow tie, open Candy's map, whole and in colour? On Ice's map, is Candy at the top
    right, grey, faint and not tappable before the penguin is beaten, and is Ice at the bottom left
    of Candy's? Is the white path easy to see on every map, also where it crosses Candy's cream
    stripes? While the music plays, do the lollipops nod on the beat, the gumdrops hop and the
    sprinkles pop? From the phone's own speaker, do the pops, the bass and the crunch all come
    through, as loud as the jungle and Ice? Is the drum fair with 6 beats of 8? Win: does he dance
    his Cookie Hop alone and join, with the 🍪 card on the studio's shelf? Is Candy in the picker's
    places once the penguin is beaten, every dancer clear against it, and smooth on the oldest
    iPhone with the TV on? VoiceOver: "Zuckerland des Lebkuchenmanns", "Tanz des Lebkuchenmanns"?
    With Reduce Motion, does every world stand still while it plays (I-042)?
51. The unicorn (F16), last in the picker: is it clearly a unicorn in every colour, its horn whole in
    the small round face, the star and the hooves in the chosen colour? Does its Gallop skip with one
    knee high on the first beat and the other on the second, both front hooves hanging, and does it
    look unlike the stomp? Do the other dancers jump on that card? Is no dancer cut off in a jump or
    a sway, on the phone and on the TV: ears, antenna, bobble, horn, hands (I-043)? Does VoiceOver
    say "Einhorn" and "Galopp"?

Clouds, the fourth world (F16)
52. With the gingerbread man beaten, does the path grow to Clouds, and are all six islands easy to
    tap on the smallest iPhone, in portrait and landscape? Does Clouds' island, with the unicorn in
    pink, open Clouds' map, whole and in colour? On Candy's map, is Clouds at the top right, grey,
    faint and not tappable before the gingerbread man is beaten, and is Candy at the bottom left of
    Clouds'? While the music plays, does one colour of the rainbow light up on each beat, does the
    sun turn, and do the raindrops glint in turn? From the phone's own speaker, do the harp, the
    bells and the bass all come through, as loud as the other worlds, and is the beat easy to find?
    Can a child of 5 copy six and eight counts with the hints? Is the drum fair with 5 beats of 8,
    after Candy's 6? Win: does it dance its Gallop alone and join, with the 🦄 card on the studio's
    shelf? Is Clouds in the picker's places once the gingerbread man is beaten, every dancer clear
    against it, the white unicorn too, and smooth on the oldest iPhone with the TV on? VoiceOver:
    "Wolkenland des Einhorns", "Tanz des Einhorns"? With Reduce Motion, does it stand still?
