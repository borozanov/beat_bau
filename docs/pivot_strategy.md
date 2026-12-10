# BeatBau — Pivot Strategy

> Research document, 2026-12-09. **Status: decided 2026-12-10 (D13 in `docs/ROADMAP.md`):
> approach ① Dance-Off Quest.** The plan that follows from it is `docs/quest_plan.md`.
> Market figures come from the public sources linked inline. Most are company claims or store
> listings, not audited numbers. Effort estimates are rough, assume today's setup (one
> developer working with an AI pair, art per D4) and exist to compare options, not to plan them.

## TL;DR

- **Diagnosis.** BeatBau gives children *autonomy* (they choreograph) and little else that brings
  a child back: nothing to get better at, nobody to dance for or against, nothing new over time,
  nothing kept between sessions. More dancers or songs add a day of novelty, not a reason to return.
- **The niche.** Dance *games* for 4–8 year-olds are under-served. Just Dance dropped its Kids
  Mode and moved to camera scoring. The big rhythm hits are free-to-play and rated 10+. Creation
  toys like Toca Dance have no goals. Nobody we found owns **"the dance battle game where the moves
  you collect and choreograph are your power", German-first, offline, no ads.**
- **Five approaches:** ① Dance-Off Quest (levels, rivals, win their moves) · ② Move-Powered
  Adventures (camera + story, "active screen time") · ③ Dance Code (choreography as coding
  puzzles) · ④ Family Dance Exchange (record and share) · ⑤ Collectible Dance Cards (physical
  cards that unlock moves, Tonies-style).
- **Recommendation: ① Dance-Off Quest as the core.** Borrow a puzzle round from ③ and a
  share-sheet "victory video" from ④. ① reuses most of today's code (AvatarKit's special moves
  and the designed ownership model fit it almost exactly), stays offline and Kids-Category-safe,
  and monetizes simply. Keep ② as a later camera spike and ⑤ as a licensing play once the
  characters have fans.
- **Monetization.** Free first world, then a one-time "all worlds" unlock behind the parental
  gate (about €5.99), later fixed-content world packs. No ads, no random rewards, and no
  subscription until there is a content cadence to justify one. At indie scale this earns low
  five figures a year unless featuring or a partner brings reach, so **distribution is the problem
  to solve next**, not features.

---

## 1. Why the MVP doesn't hold children

One useful lens: players come back to games that feed **autonomy, competence and relatedness**
(self-determination theory), inside a short *core loop* (one round) and a longer *meta loop* (why
come back tomorrow).

| Need | BeatBau today | Gap |
|---|---|---|
| **Autonomy** | Strong: the child is the choreographer | — |
| **Competence** | No goals and no feedback. No failure, but also no success | **The biggest gap.** After 2–3 routines, 8 moves × 8 counts feels used up |
| **Relatedness** | Solo; dancers have looks but no personality; no audience | Nobody to dance *for* or *against* |
| **Novelty** | One synth track at 90 BPM, 8 moves, one stage | New dancers help for one session |
| **Meta loop** | None: every launch starts with an empty train (F11); nothing is earned or kept | No reason to come back tomorrow |
| **Body** | "Jetzt du!" asks the child to dance, but the app can't respond | Effort goes unseen |

The root is a founding principle: **"no scores, no levels, no failure"** removed frustration and
goals together. Any pivot has to replace it on purpose, for example with: *goals and progress,
but never a failure screen, and never judging the child's body or taste.*

**Assets worth keeping whatever happens:**
- **The sample-accurate clock** (`BeatClock` on the audio sample position). A rhythm game lives or
  dies on timing judgement, and most indie rhythm games get this wrong.
- **AvatarKit:** six avatars on one skeleton, *special moves* with core fallbacks, and an ownership
  model (starter / earned / purchased) already designed in `ARCHITECTURE.md` §5.
- **The beat train:** a tangible sequencing interaction that 5-year-olds already understand.
- **The icon-only UI:** no reading needed, so it works for pre-readers and in any language.
- **The privacy stance:** offline, no accounts, no analytics. That's a selling point to parents
  and a moat against ad-funded competitors.

## 2. Market landscape

| Product | What it is | Age | Model | What it tells us |
|---|---|---|---|---|
| **Just Dance 2026** ([Xbox News](https://news.xbox.com/en-us/2025/10/14/just-dance-2026-camera-controller/), [TechRadar](https://www.techradar.com/gaming/just-dance-2026-edition-review), [Vodafone](https://www.vodafone.co.uk/newscentre/smart-living/digital-parenting/digital-parenting-pro/just-dance/)) | Copy the on-screen dancer; the phone camera now tracks the body | Family, teens | Paid game plus a song subscription | The leader moved to camera scoring, whose accuracy reviewers questioned. Recent editions **dropped the dedicated Kids Mode** |
| **Magic Tiles 3** ([Google Play](https://play.google.com/store/apps/eventdetails/4828305994808023193)) | Tap-to-the-beat on licensed pop songs | Rated 10+, played by younger kids | Free-to-play | Rhythm tapping has mass appeal (500M+ downloads), but the model doesn't fit the Kids Category |
| **Rhythm Heaven Groove** ([VGChartz](https://www.vgchartz.com/article/469125/japan-weekly-week-37-2026/), [Gematsu](https://www.gematsu.com/2026/07/famitsu-sales-6-29-26-7-5-26)) | Short, funny, character-driven rhythm mini-games | All ages | Premium (Switch) | July 2026 launch; over 1M physical copies in Japan alone by week 37. Appetite for **characterful rhythm challenges** is high right now |
| **Ring Fit Adventure** ([Nintendo Life](https://www.nintendolife.com/news/2022/05/ring-fit-adventure-switch-sales-have-now-surpassed-14-million)) | An RPG where exercise moves defeat enemies | Family | Premium + hardware | 14M+ copies: **movement as a weapon against a rival** is a proven loop |
| **Toca Dance** ([App Store](https://apps.apple.com/am/app/id1069803052?l=en-gb)) / **Toca Boca World** ([App Store](https://apps.apple.com/app/toca-life-world-build-a-story/id1208138685)) | Toca Dance: make a routine and put on a show (closest prior art). Toca Boca World: open-ended play world | 4–9 | Toca Dance paid; World free with $0.99–4.99 packs, 60M+ players (company claim) | Toca's attention moved to one free world with packs. Pure creation without goals is not where Toca invests |
| **GoNoodle** ([partnerships](https://partnerships.gonoodle.com/faqs/), [Dealroom](https://app.dealroom.co/companies/gonoodle)) | Free movement and dance videos for classrooms and homes | 5–10 | Free; sponsorships (hospitals, health plans, brands); the paid tier was retired | Claims 83–88% of US public elementary schools. **Movement for kids sells to institutions and sponsors**, mostly not to parents. US/English only |
| **Cosmic Kids** ([App Store](https://apps.apple.com/us/app/id1401503306), [site](https://cosmickids.com/the-cosmic-kids-app/)) | Story-led yoga "adventures" (video) | 3–9 | Subscription: $9.99/month or $64.99/year, 14-day trial | **Story + movement** supports a subscription, but needs a steady flow of new episodes |
| **Code.org Dance Party** ([Code.org 2019](https://codeorg.medium.com/from-csforgood-to-ai-for-oceans-hour-of-code-2019-showed-how-cs-can-create-a-better-world-c18c88862db), [2023](https://codeorg.medium.com/celebrate-csedweek-with-hour-of-code-creativity-with-ai-abfa5844f4a8)) | Code a dancer's routine with blocks | 8–14 | Free, browser, nonprofit | Code.org calls it its most popular Hour of Code activity (3.4M plays in one week in 2019). **Choreography = sequencing** clicks with children and teachers |
| **Dance Party Coding for kids** ([App Store](https://apps.apple.com/app/id6451130424)) | Dance + coding, 192 story levels, recording to share | 5–10 | App | A small direct competitor for approach ③ |
| **Incredibox** ([press](https://www.incredibox.com/info/press)) | Drag-and-drop music creation with characters | 6+ | Paid, $4.99 | 2M+ paid sales by January 2023: a **premium creative toy can sell** when its output delights |
| **Zigazoo** ([App Store](https://apps.apple.com/app/zigazoo/id1506092240), [Fortune](https://fortune.com/2022/06/28/web3-nft-company-zigazoo-raises-17-million-series-a-funding)) | Kids' video challenges, human-moderated | 4–12 | VC-funded ($17M Series A, 2022) | **Kids' video sharing needs moderation at scale and capital** |
| **Kids' dance-lesson apps** (HiDance, Dance School, CLI Studios, STEEZY: [App Store search](https://apps.apple.com/app/id6745404519)) | Video dance tutorials | Mostly 8+ or adults | Subscriptions, about $70–200/year | Tutorials serve older kids and dance-school families, not 4–8 |
| **Tonies** ([FY 2025 results](https://www.mynewsdesk.com/uk/tonies/pressreleases/tonies-reaches-upper-end-of-fy-2025-guidance-portfolio-expansion-and-internationalization-drive-profitable-growth-with-record-adjusted-ebitda-margin-3430791)) | Physical figurines unlock audio content | 3–8 | Hardware + collectibles | €630M revenue in 2025, €447M of it figurines. Home market DACH: **German parents pay for collectible tokens that unlock content** |
| **Osmo** ([Wikipedia](https://en.wikipedia.org/wiki/Osmo_(game_system))) | iPad + physical pieces ("phygital") | 3–12 | Hardware kits | Bought out of bankruptcy in Dec 2025: **phygital is capital-heavy and risky** |
| **Roblox dance/emote games** ([guide](https://parental-control.flashget.com/how-to-dance-in-roblox-with-parental-control-tips)) | Emotes (Floss, Robot …) as collectible items | 7–13 | Virtual currency | Kids already treat **dance moves as collectibles worth earning** |

### Where the white space is

1. **Dance *games* for 4–8.** Just Dance has moved away from young kids; rhythm hits are 10+ and
   free-to-play; tutorial apps start at 8. Below 8, there are creation toys (no goals) and videos
   (no interaction), but no game where you win something with dance.
2. **Create *and* challenge.** Creation apps (Toca Dance, Incredibox) have no goals; dance games
   (Just Dance) have no creation. BeatBau's beat train sits exactly between them.
3. **German-first.** Almost every competitor above is US/English-first. The German App Store
   charts for kids' dance games are thin, and German parents value privacy and offline play.
4. **Privacy as a feature.** Offline, no ads, no accounts, no camera upload. Most competitors
   can't claim this, and the regulation below keeps raising its value.

## 3. Constraints every option must respect

- **Apple Kids Category:** no third-party advertising or analytics; purchases and links out
  behind a parental gate. This already matches iron rule 4 ("nothing leaves the device").
- **COPPA (US), amended rule:** in effect since 2025-06-23, compliance required since 2026-04-22.
  *Biometric identifiers* now count as personal information
  ([Federal Register](https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule)).
  Any camera or pose feature must process on the device and keep nothing.
- **EU KIDS Act (proposed 2026-09-17):** would bar under-13s from social media and allow
  child-friendly video sharing only through parent-managed accounts. Its scope includes online
  video games, and app stores would need age assurance
  ([European Commission](https://commission.europa.eu/news-and-media/news/eu-kids-act-helping-children-navigate-safer-online-world-2026-09-17_es),
  [Euronews](https://www.euronews.com/2026/09/22/eu-kids-act-the-eus-plan-to-make-the-internet-safer-for-kids)).
  The European Parliament had pushed for a minimum age of 16
  ([EP](https://www.europarl.europa.eu/news/en/press-room/20251120IPR31496/)).
  **An in-app social network for children in our home market is heading into a regulatory wall.**
- **Loot boxes:** PEGI is moving paid random rewards to 16+, the EU Commission issued a
  recommendation against them in July 2025, and German states have proposed bans
  ([Osborne Clarke](https://www.osborneclarke.com/insights/games-loot-boxes-get-16-plus-age-rating-europe-under-pegi-overhaul),
  [Gamepressure](https://gamepressure.com/newsroom/lootboxes-only-for-adults-new-german-law-one-step-away/zb2eac)).
  **Every unlock must be deterministic:** earned through play or bought outright, never random.
- **Team and code:** one developer with an AI pair; an architecture that is strong on timing,
  avatars and persistence; no backend. Options that need a server, moderation or hardware are a
  different company, not a pivot.

---

## 4. The five approaches

Effort scale: **S** under 1 month · **M** 1–3 months · **L** 3–6 months · **XL** over 6 months
or needs capital/partners beyond software. Effort is app code; art and music are called out separately.

### ① Dance-Off Quest — levels, rivals, and the moves you win

**Concept.** A map of stages (Park, Beach, Space, Dino Valley …). Each stage has a **rival
dancer** with a signature special move. A battle is three short call-and-response rounds: the
rival dances, the child answers. Beat the rival and it **joins your crew**: you get its avatar
and its special move card, which you can use in the next battle and in the free studio.

```
Map → meet the rival (it shows off its special move)
    → 3 rounds, mixed: Copy · Counter · Groove · Fix-it
    → win: the rival joins your crew (avatar + special move card), 1–3 stars
    → use the new move in the next battle or in the studio
    → the next stage opens
```

| Round | What the child does | Skill | Built from |
|---|---|---|---|
| **Copy** | The rival dances 4–8 counts; rebuild it on the beat train | Memory, sequencing | `Routine` + an equality check |
| **Counter** | Each rival move has an answer (stomp → jump, spin → clap); answer card by card | Pattern logic | A pure counter table |
| **Groove** | Your dancer performs; tap the lit card on the beat | Timing | `BeatClock`, with wide windows for small hands |
| **Fix-it** | The rival's dance "is broken"; find the wrong card (from ③) | Debugging | A routine diff |
| **Show-off** (final) | Build your own 8-count with the new move; the crowd cheers for *using* it, never for "quality" | Creativity | Today's studio |

**No failure screen.** A missed round makes the rival do a funny wobble, offer a hint (the first
card lights up) and go again. Stars count tries and hints, so there's a reason to replay. After
two misses the phrase gets shorter (simple adaptive difficulty).

**Builds on what exists:** special moves with fallbacks (`ARCHITECTURE.md` §4.7) are exactly
"win the rival's move"; the designed **earned** ownership source (§5) is "beaten rivals"; the
planned dino, penguin and unicorn (F14–F16) become the first three rivals; F2 (dancer behaviours)
gives rivals personality; F3 (music) gives each world its track; F9 (AirPlay) makes a TV battle
later. The deterministic `Performer` and pure `Routine` make every round's check unit-testable.

| | |
|---|---|
| **Pros** | Fixes competence and the meta loop directly · A clear content recipe (one world = one rival + one move + one track + one backdrop) · Highest code reuse of all five · Fully offline, no regulatory exposure · Collecting moves is something kids already value (emotes) · Easy to show in screenshots and explain to parents · No direct competitor for ages 5–8 |
| **Cons** | Breaks the "no scores, no levels" principle (needs an explicit decision) · Content-hungry: every world needs a new figure, a move, music and a backdrop (F5/D4 art becomes urgent) · Difficulty tuning for 5–8 year-olds is real game-design work · Touch-based: the child mostly sits (Jetzt du! stays an optional bonus) · Competes for attention with big-studio games, so it must be charming, not just correct |
| **Effort** | **M–L.** Vertical slice (one world, one rival, Copy + Groove): 3–4 weeks. v1 (5 worlds, 4 round types, map, saved progress as a new file format, parental gate + one purchase): about 4–5 months. Per world: one AvatarKit figure (sized **M** each in the roadmap), one move, one track |
| **Audience** | **Ages 5–9** (sweet spot 6–8, matching D2's recommendation). Plays: the child, solo, 10–15-minute sessions. Pays: parents. DACH first, then English |
| **Monetization** | Free first world → one-time "all worlds" unlock (€4.99–7.99) → fixed-content world packs later. Premium-friendly, no subscription needed |
| **Test first** | A **paper test** with 3–5 alpha families (printed cards, a parent plays the rival), then the vertical slice on TestFlight. Watch: does the child ask to play again the next day? |

### ② Move-Powered Adventures — camera, story and "active screen time"

**Concept.** Short story episodes (5–10 minutes) in which a guide character needs the child's
help: *"The ice bridge only holds if we stomp to the beat!"* The child dances in front of the
phone, iPad or TV (F9), and on-device body-pose detection (Apple's Vision framework) checks big,
simple poses: arms up, jump, spin, freeze. The story moves on. "Jetzt du!" finally sees the child.

| | |
|---|---|
| **Pros** | Answers parents' biggest worry (sedentary screen time), which justifies a subscription · Interactive, where Cosmic Kids and GoNoodle are only video · Kids actually move: more fun, more memorable · Family co-play (siblings, parents) · A second channel: Kitas and primary schools (movement breaks) · Possibly health insurers' prevention budgets (the GoNoodle sponsorship model; *a hypothesis to check for Germany*) |
| **Cons** | Pose detection on small children, in living-room light, from a phone on the floor is unreliable. Even Just Dance's camera scoring drew accuracy complaints in reviews, and a forgiving detector feels like "it doesn't see me" · Camera + children = biometric data under COPPA: everything must stay on the device and Apple's review will look closely · Setup friction (prop the phone up, step back) · The most expensive content: scripts, German + English voice acting, animation for every episode, so a subscription treadmill · Performance on older iPhones · Least reuse of today's code |
| **Effort** | **L–XL.** A detection spike first: 2–3 weeks. v1 with 8–10 episodes: 6+ months, plus story and voice production |
| **Audience** | **Ages 3–7**, younger than ①, often with a parent playing too. Pays: health-minded parents; later Kitas and schools |
| **Monetization** | Subscription (€4.99–7.99/month or €39–59/year; Cosmic Kids charges $9.99 and $64.99) with free starter episodes; institutional licences; sponsorship |
| **Test first** | A 2-week Vision spike: can we tell *jump / arms up / spin / freeze* for 4–7 year-olds at 2–3 m with at least 90% accuracy on an iPhone 12? If not, the concept falls back to a parent tapping "done", which is much weaker |

### ③ Dance Code — choreography as coding puzzles

**Concept.** The beat train already *is* a program: instructions run in order on a clock. Turn
it into a puzzle game. Levels ask: *match the shadow dancer*, *end facing the audience*, *collect
the stars on the stage grid in 8 counts*. Concepts arrive one at a time: sequence → repeat (the
×2/×4 control exists) → functions (save a 4-count as your own "super move" card) → events ("when
the music drops, jump") → debugging (find the wrong card). The free studio stays as the sandbox.

| | |
|---|---|
| **Pros** | Proven appeal: Dance Party is Code.org's most popular Hour of Code activity · Parents and teachers pay for learning more readily than for fun · Puzzles are finite, gradable levels: no camera, no live operations, and levels are cheap data · Very high code reuse (deterministic `Performer`, `Routine`, repeat) · The icon-only UI is a real asset: coding for **pre-readers** is rare, and German-first rarer still |
| **Cons** | An "educational" label can cut children's own pull ("chocolate-covered broccoli") · Strong free alternatives (Code.org, ScratchJr) and an existing app (Dance Party Coding, 192 levels) · Schools buy slowly and often use Chromebooks or Android, so iOS-only limits that channel · Less dance and less body than the other options · Puzzle design is a craft of its own |
| **Effort** | **M.** Prototype (20 levels, sequence + repeat): about 3 weeks. v1 (60–80 levels, four concepts, a simple teacher view): about 3 months. Little new art |
| **Audience** | **Ages 5–9.** Plays: the child, at home or in class. Pays: parents (premium) and primary schools (volume purchase through Apple School Manager) |
| **Monetization** | Premium one-time (€4.99–9.99, the Incredibox model) or a free first chapter + unlock; school volume licences |
| **Test first** | Ten puzzle levels in the TestFlight build next to the studio. Do children pick the puzzles on their own, or only the free studio? |

### ④ Family Dance Exchange — create, record, share

**Concept.** Make BeatBau about the audience. The child records a **dance postcard**: their
avatar performs their routine, optionally with the child dancing alongside (Jetzt du! recorded
on the device), and sends it to family through the system share sheet, either as a video or as
the `.beatbau` routine file already designed in `ARCHITECTURE.md` §6. Grandma opens it and
answers with a remix: a **dance chain**. Monthly challenge ideas ship in app updates ("a dance
with three jumps for the dino"), so no server is needed.

| | |
|---|---|
| **Pros** | Feeds relatedness: children dance *for* someone, and showing off is a huge motivator at this age · Organic growth: every shared video carries "made with BeatBau" · Users make the content, so content costs are low · The sharing format is already designed · Speaks to the dance-trend culture children see, in a safe frame |
| **Cons** | **Regulation:** the proposed EU KIDS Act, COPPA and video of children make any in-app feed, contacts or public sharing a minefield. That needs accounts, a backend and human moderation (Zigazoo-scale funding) and breaks "nothing leaves the device" · The share-sheet-only version is safe but has no in-app network: you can't see who replied, so retention gains are weak · Depends on family members replying · Little to sell on its own |
| **Effort** | Share-sheet version: **S–M** (video export with AVFoundation + routine import: 4–6 weeks). A real social platform: **XL, don't** |
| **Audience** | **Ages 6–11** (older children care more about an audience), plus parents and grandparents as viewers |
| **Monetization** | Weak alone: a growth engine, not a revenue model. Perhaps a premium studio pack (backgrounds, effects, tracks) |
| **Verdict** | **Not a standalone pivot.** Add it as a layer to ① or ③: "send your victory dance to Grandma" |

### ⑤ Collectible Dance Cards — physical cards that unlock moves

**Concept.** Printed move cards (later figurines) that children collect and swap. Each card
unlocks a move or a dancer when the phone's camera scans its printed code (Vision barcode
detection, no extra hardware). Lay cards on the table in a row, scan the row, and the avatar
dances it: tangible choreography without an Osmo-style accessory. Sold as fixed starter sets
and themed packs.

| | |
|---|---|
| **Pros** | Strong in our home market: Tonies made €630M in 2025, €447M of it from figurines that unlock content · Collecting and swapping is a social loop that happens **offline** (relatedness without online risk) · A toy-shop shelf and the gift market (birthdays, Christmas) are distribution outside the crowded App Store · High value per family · The app stays offline and private |
| **Cons** | A different business: design, printing, inventory, retail margins, capital · Phygital is risky (Osmo went bankrupt) · Long lead times (toy fairs, retail buying cycles) · Needs strong characters and art first (D4 becomes critical) · Printed codes can be photocopied, so unlocks are not secure · Random booster packs would draw loot-box scrutiny, so fixed sets only |
| **Effort** | App side **M** (scan + unlock: 4–6 weeks). Business side **XL** |
| **Audience** | **Ages 4–8.** Pays: parents and grandparents (gifts). DACH |
| **Monetization** | Physical sales (for example a €19.99–29.99 starter set and €4.99–9.99 packs) with a free app, or licensing the characters to a toy company |
| **Test first** | A free printable PDF card set and a scan feature in the app. Do children ask for more cards? Then a small crowdfunding run before any retail talk |

---

## 5. Side by side

Scores 1–5, higher is better (for effort and risk, 5 = least effort or least risk). These are
judgements from the research above, not measurements.

| Criterion | ① Quest | ② Move Adventures | ③ Dance Code | ④ Exchange | ⑤ Cards |
|---|:-:|:-:|:-:|:-:|:-:|
| Fixes the engagement problem | **5** | 4 | 3 | 3 | 4 |
| Reuses today's code | **5** | 2 | **5** | 4 | 3 |
| Effort (5 = least) | 3 | 1 | 4 | 4 | 1 |
| Regulatory and privacy safety | **5** | 3 | **5** | 2 | 4 |
| Monetization potential | 4 | 4 | 3 | 1 | 4 |
| Defensible niche | 4 | 3 | 3 | 2 | 4 |
| **Total (of 30)** | **26** | 17 | 23 | 16 | 20 |
| Main age band | 5–9 | 3–7 | 5–9 | 6–11 | 4–8 |
| Who pays | Parents | Parents, Kitas, sponsors | Parents, schools | — | Parents, gift-givers |

### Also considered, and why not on the list

- **Rhythm mini-game party** (Rhythm Heaven-style). Strong appeal right now, but content-heavy
  and close to a Nintendo-owned genre feel. Folded into ① as the Groove round.
- **Dance pet** (raise a creature and teach it moves). A good daily-return loop, but these rely on
  streaks and guilt, which are dark patterns for children.
- **TV party mode** (F9, sibling vs. sibling). A mode, not a pivot; a natural later step for ①.
- **Licensed character** (a known kids' TV brand). Would solve discovery and open doors such as
  Apple Arcade, which reportedly favours big family IP
  ([Cult of Mac](https://www.cultofmac.com/news/apple-arcade-future-kids-games-smell-of-death)),
  but needs a licence deal. Worth revisiting after traction.
- **Beat-making** (Incredibox-style). Crowded and moves away from dance.

---

## 6. Monetization

| Model | Benchmark | Fits | Verdict |
|---|---|---|---|
| **Paid upfront** | Incredibox: $4.99, 2M+ sales | ①, ③ | Simple, no in-app gate. But an unknown paid app converts poorly in store search |
| **Free + one-time unlock** | Toca Boca World: free with $0.99–4.99 packs | ①, ③ | **Recommended.** The first world is free; one parental-gated purchase unlocks the rest; fixed-content packs later |
| **Subscription** | Cosmic Kids $9.99/month · $64.99/year; Lingokids Plus $14.99/month ([help](https://help.lingokids.com/hc/en-us/articles/9522217000209-How-much-does-Plus-subscription-cost)) | ② | Only with a steady stream of new content. RevenueCat reports nearly 30% of annual subscriptions cancelled in the first month ([2025](https://revenuecat.com/blog/company/the-state-of-subscription-apps-2025-launch)); parents must keep seeing value ([kids apps](https://revenuecat.com/blog/growth/whats-the-best-way-to-monetize-kids-apps/)) |
| **Schools and Kitas** | GoNoodle's school reach; Apple School Manager volume purchase | ③, ② | Slow sales cycles, iOS-only limits reach. A second channel, not the first |
| **Sponsors / health insurers** | GoNoodle: hospitals, health plans, brands | ② | Plausible for "active play" in Germany; needs a partner conversation to verify |
| **Apple Arcade** | No ads or purchases; strong family push in 2026 ([Apple](https://www.apple.com/newsroom/2026/04/apple-arcade-brings-endless-family-fun-with-nick-jr-replay-on-may-7/)) | ①, ③ | A long shot without known IP; pitch after traction ([Apple Arcade](https://developer.apple.com/apple-arcade)) |
| **Physical products** | Tonies: €630M in 2025 | ⑤ | High upside, high capital and risk |

**Avoid entirely:** ads (Kids Category and iron rule 4) · random or paid loot boxes · energy
timers and streak pressure · any purchase prompt in the child's flow (a locked world is shown
calmly; purchase only behind the parental gate, as `ARCHITECTURE.md` §5 already says).

### What the recommended model could earn (illustration, not a forecast)

Assumptions: €5.99 unlock; in Germany that leaves about **€4.28 per sale** after 19% VAT and
Apple's 15% Small Business Program commission; **3% of downloads buy** (our assumption, not a
benchmark).

| Downloads per year | Buyers | Proceeds per year |
|---|---|---|
| 20,000 | 600 | ~€2,600 |
| 100,000 | 3,000 | ~€12,800 |
| 500,000 | 15,000 | ~€64,000 |

World packs raise revenue per buyer, but the lesson holds: **reach decides the outcome.** Levers:
App Store featuring (privacy-first kids' apps are an editorial theme; App Store Connect accepts
featuring nominations), German-first positioning in thinner charts, word of mouth among Kita and
school parents, and later a partner (a German kids' publisher or broadcaster, a toy brand, a
health insurer).

---

## 7. Recommendation and next steps

**Pivot to ① Dance-Off Quest**, designed from the start to absorb the best of the others:

- **③ inside ①:** the Fix-it round brings a learning angle that reassures parents without turning
  BeatBau into an edu app.
- **④ inside ①:** after a win, export a short "victory dance" video through the share sheet
  (behind the parental gate). No backend, nothing of ours leaves the device.
- **② later:** a camera spike for an optional "Jetzt du!" bonus once ① works; never the foundation.
- **⑤ parked:** revisit as licensing or crowdfunding once the rivals have fans.

**Proposed steps (nothing starts without your go-ahead):**

1. **Decide D13: the direction**, and replace the "no scores, no levels, no failure" principle with
   *"goals and progress, never a failure screen, never judging the child's body or taste"*. This
   touches the README, `.claude/project.md`, `ARCHITECTURE.md` §1 and §5 ("earning never judges
   the dance") and D5 (launch price).
2. **Re-scope the alpha:** keep F2 (rivals need personality) and F3 (each world needs a track);
   pause F1 (more cards), since moves become things you win; F14–F16 (dino, penguin, unicorn)
   become the first three rivals.
3. **Paper test (1 week, no code):** printed cards, a parent plays the rival, 3–5 families.
   Do children understand Copy and Counter rounds? Do they want "one more"?
4. **Vertical slice (3–4 weeks):** one world, one rival (the dino), Copy + Groove rounds, win →
   unlock, in the public TestFlight build.
5. **Measure:** unprompted return the next day; rounds per session; replays for stars; what
   children say about the rival; would parents pay €5.99 for more worlds?
6. **Decision gate after the slice:** continue ①, fall back to ③ (cheaper, still reuses
   everything), or stop.

---

## Sources

Market and competitors
- Just Dance 2026 camera mode: [Xbox News](https://news.xbox.com/en-us/2025/10/14/just-dance-2026-camera-controller/) · [TechRadar review](https://www.techradar.com/gaming/just-dance-2026-edition-review) · [Ubisoft](https://www.ubisoft.com/en-gb/game/just-dance/2026/news-updates/2UBGhF4xWMLAVVFMmTCWwn/revolutionising-motion-gaming-the-camera-controller-feature) · Kids Mode dropped: [Vodafone digital parenting](https://www.vodafone.co.uk/newscentre/smart-living/digital-parenting/digital-parenting-pro/just-dance/)
- Magic Tiles 3: [Google Play](https://play.google.com/store/apps/eventdetails/4828305994808023193)
- Rhythm Heaven Groove: [Gematsu](https://www.gematsu.com/2026/07/famitsu-sales-6-29-26-7-5-26) · [VGChartz](https://www.vgchartz.com/article/469125/japan-weekly-week-37-2026/)
- Ring Fit Adventure: [Nintendo Life](https://www.nintendolife.com/news/2022/05/ring-fit-adventure-switch-sales-have-now-surpassed-14-million)
- Toca Dance: [App Store](https://apps.apple.com/am/app/id1069803052?l=en-gb) · Toca Boca World: [App Store](https://apps.apple.com/app/toca-life-world-build-a-story/id1208138685) · [Axios](https://www.axios.com/2018/11/21/toca-boca-in-app-purchases-toca-life-world)
- GoNoodle: [Partnerships FAQ](https://partnerships.gonoodle.com/faqs/) · [Partnerships](https://partnerships.gonoodle.com/) · [Dealroom](https://app.dealroom.co/companies/gonoodle)
- Cosmic Kids: [App Store](https://apps.apple.com/us/app/id1401503306) · [Cosmic Kids app](https://cosmickids.com/the-cosmic-kids-app/)
- Lingokids: [Help center](https://help.lingokids.com/hc/en-us/articles/9522217000209-How-much-does-Plus-subscription-cost)
- Code.org Dance Party: [Hour of Code 2019](https://codeorg.medium.com/from-csforgood-to-ai-for-oceans-hour-of-code-2019-showed-how-cs-can-create-a-better-world-c18c88862db) · [2023](https://codeorg.medium.com/celebrate-csedweek-with-hour-of-code-creativity-with-ai-abfa5844f4a8)
- Dance Party Coding for kids: [App Store](https://apps.apple.com/app/id6451130424) · Groovetime: [App Store](https://apps.apple.com/app/id1506502185)
- Incredibox: [Press](https://www.incredibox.com/info/press) · [App Store](https://apps.apple.com/gb/app/incredibox/id1093131935)
- Zigazoo: [App Store](https://apps.apple.com/app/zigazoo/id1506092240) · [Fortune](https://fortune.com/2022/06/28/web3-nft-company-zigazoo-raises-17-million-series-a-funding) · [MediaPost](https://www.mediapost.com/publications/article/362633/in-the-battle-to-create-social-media-for-kids-zig.html)
- Dance-lesson apps: [HiDance](https://apps.apple.com/app/id6745404519) · [CLI Studios](https://apps.apple.com/us/app/-/id1132586579) · [STEEZY](https://apps.apple.com/us/app/steezy-learn-dance-faster/id1296001664?uo=2)
- Tonies FY 2025: [Press release](https://www.mynewsdesk.com/uk/tonies/pressreleases/tonies-reaches-upper-end-of-fy-2025-guidance-portfolio-expansion-and-internationalization-drive-profitable-growth-with-record-adjusted-ebitda-margin-3430791) · [Spielwarenmesse](https://www.spielwarenmesse.de/en/mag/toy-market-news/tonies-profitable-growth-with-record-results-in-2025/)
- Osmo: [Wikipedia](https://en.wikipedia.org/wiki/Osmo_(game_system))
- Roblox emotes: [FlashGet guide](https://parental-control.flashget.com/how-to-dance-in-roblox-with-parental-control-tips)
- Apple Arcade: [Working with Apple Arcade](https://developer.apple.com/apple-arcade) · [Apple Newsroom, April 2026](https://www.apple.com/newsroom/2026/04/apple-arcade-brings-endless-family-fun-with-nick-jr-replay-on-may-7/) · [Cult of Mac](https://www.cultofmac.com/news/apple-arcade-future-kids-games-smell-of-death)

Monetization
- RevenueCat: [Kids-app monetization](https://revenuecat.com/blog/growth/whats-the-best-way-to-monetize-kids-apps/) · [State of Subscription Apps 2025](https://revenuecat.com/blog/company/the-state-of-subscription-apps-2025-launch) · [2026](https://www.revenuecat.com/state-of-subscription-apps-2026/)

Regulation
- COPPA amendments: [Federal Register](https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule) · [Latham & Watkins](https://www.lw.com/en/insights/2025/05/ftc-publishes-updates-to-coppa-rule)
- EU KIDS Act: [European Commission](https://commission.europa.eu/news-and-media/news/eu-kids-act-helping-children-navigate-safer-online-world-2026-09-17_es) · [Euronews](https://www.euronews.com/2026/09/22/eu-kids-act-the-eus-plan-to-make-the-internet-safer-for-kids) · [Lewis Silkin](https://www.lewissilkin.com/insights/2026/09/21/eu-kids-act-would-restrict-social-media-platforms-access-to-children-in-the-eu-102o1no?page=765) · [European Parliament](https://www.europarl.europa.eu/news/en/press-room/20251120IPR31496/)
- Loot boxes: [Osborne Clarke on PEGI](https://www.osborneclarke.com/insights/games-loot-boxes-get-16-plus-age-rating-europe-under-pegi-overhaul) · [heise](https://heise.de/-11209911) · [Gamepressure](https://gamepressure.com/newsroom/lootboxes-only-for-adults-new-german-law-one-step-away/zb2eac) · [game.de statement](https://www.game.de/wp-content/uploads/2026/01/Stellungnahme-Entschliessung-BR-MV-JuSchG-Games-und-Lootboxen-akt.pdf)
