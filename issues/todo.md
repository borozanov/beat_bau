# BeatBau — Issues and TODO

> **This document is kept up to date.** Every finding from a review, every known defect
> and every accepted shortcut gets an entry here. Fixing one updates its status and records
> the commit in the same change.
>
> - **IDs are permanent** (`I-001`, `I-002`, …). Never reuse or renumber one.
> - **Status:** `open` · `in progress` · `done` (with commit) · `won't fix` (with reason).
> - **Severity:** `medium` (can lose a child's work or break a planned step) · `low` · `test` (test quality).
> - Architecture decisions live in `docs/ARCHITECTURE.md` §12, not here.
>
> Last updated: 2026-12-07

## Overview

| ID | Severity | Status | Area | Title | Source |
|---|---|---|---|---|---|
| I-001 | medium | open | Persistence | A new enum case in a saved type makes older builds set the whole routine aside | Review AV-2 (M1) |
| I-002 | medium | open | Persistence | Set-aside files are never recovered, even when a later build can read them | Review AV-2 (M2) |
| I-003 | medium | open | Persistence | A store that can't load still autosaves over the file outside the launch bootstrap | Review AV-2 (M3) |
| I-004 | low | open | Persistence | `unsupportedVersion` is reported for versions that aren't newer | Review AV-2 (L1) |
| I-005 | low | open | Persistence | The reason a file was set aside isn't logged | Review AV-2 (L2) |
| I-006 | low | open | Persistence | A non-string v0 colour makes the whole v0 routine unreadable | Review AV-2 (L3) |
| I-007 | low | open | Docs | `DancerSelection.resolved()` uses `AvatarCatalog`, which §10 doesn't allow for Models | Review AV-2 (L4) |
| I-008 | low | open | Dancer | An older build overwrites a newer build's dancer choice on the next skin tap | Review AV-2 (L5) |
| I-009 | test | open | Tests | Two `#expect`s combine several checks with `&&` | Review AV-2 (T1) |
| I-010 | test | open | Tests | A damaged dancer file is only tested at the planner level, not on disk | Review AV-2 (T2) |
| I-011 | low | open | Repo | `xcuserdata/…/xcschememanagement.plist` is tracked and changes on every Xcode run | Noticed during AV-1 |

---

## Review AV-2 + A — 2026-12-07

Scope: `mvp/av-1-avatarkit..mvp/av-2-dancer` (4 commits, 27 files). Nothing here breaks
today's behaviour. Security, memory and performance: nothing found.

### I-001 · medium · open — A new enum case in a saved type makes older builds set the whole routine aside
- **Where:** `BeatBau/Models/Routine.swift` (`RepeatCount: Int, Codable` decodes strictly), `BeatBau/Persistence/StorageBootstrap.swift` (`StoragePlanner` sets aside anything that fails to decode).
- **Scenario:** Step D adds `RepeatCount.endless`. A tester saves a routine with ∞, then installs an older TestFlight build. The older build can't decode the repeat count, so the launch bootstrap sets the **whole routine** aside and the child sees an empty train.
- **Fix:** a rule in `docs/ARCHITECTURE.md` §9, plus a test: a new case in a persisted enum either bumps `schemaVersion`, or the type decodes leniently (unknown value → a documented default). Decide before step D.

### I-002 · medium · open — Set-aside files are never recovered
- **Where:** `BeatBau/Persistence/StorageBootstrap.swift`. Nothing reads `*.unreadable-*.json` back.
- **Scenario:** newer build → older build (the newer routine is set aside) → newer build again. The newer build could read the set-aside file but starts with an empty routine anyway. The work is kept on disk but lost to the child.
- **Fix:** at launch, if `routine.json` (or `dancer.json`) is missing and a set-aside file of that kind is now readable, restore the newest one. Add this as a planner case with unit tests and one on-disk test.

### I-003 · medium · open — A store that can't load still autosaves over the file outside the launch bootstrap
- **Where:** `StudioStore.init` / `DancerStore.init` (catch the load error and start fresh), `JSONRoutineRepository.load` / `JSONDancerRepository.load`.
- **Scenario:** the bootstrap fails (a disk error, which is logged), or a file goes bad while the app is running. The store starts fresh, and its next autosave replaces the unreadable file. This is documented as a known limit in §9.
- **Fix:** the repositories set an unreadable file aside on load (reusing `StorageBootstrap.asideURL`) and return `nil`, so a later save can never overwrite it. Update §9.

### I-004 · low · open — `unsupportedVersion` is reported for versions that aren't newer
- **Where:** `BeatBau/Persistence/FileFormat.swift`, `RoutineFileCodec.decode`, `DancerFileCodec.decode` (`version ?? 0`).
- **Scenario:** `schemaVersion: 0`, a negative value, or a dancer file without a version all log "newer version", which misleads debugging.
- **Fix:** rename it to `unknownVersion(found:newestSupported:)`, or split it into `newerVersion` and `invalidVersion`.

### I-005 · low · open — The reason a file was set aside isn't logged
- **Where:** `StoragePlanner.plan` turns the decode `Result` into `.setAside` and drops the error.
- **Fix:** carry the error in the action (`.setAside(file, reason:)`) and log it when applying.

### I-006 · low · open — A non-string v0 colour makes the whole v0 routine unreadable
- **Where:** `RoutineFileCodec` decodes `LegacyColor.characterColor` as `String?` strictly.
- **Scenario:** only a hand-edited v0 file can hit this (the PoC always wrote a valid string), but the cards would be lost over a cosmetic field.
- **Fix:** if the colour can't be decoded, treat it as `nil`.

### I-007 · low · open — `DancerSelection.resolved()` breaks a §10 rule
- **Where:** `BeatBau/Models/DancerSelection.swift` uses `AvatarCatalog`; `docs/ARCHITECTURE.md` §10 lets Models use only the AvatarKit vocabulary.
- **Fix:** add `AvatarCatalog` (read-only lookups) to the Models row in §10. Moving the logic would only spread it out.

### I-008 · low · open — An older build overwrites a newer build's dancer choice
- **Where:** `DancerStore.init` resolves an unknown avatar to the starter in memory; the next `setSkin` saves that.
- **Scenario:** this only happens after going back to an older build.
- **Decision:** document it in §9 and don't change the code. The behaviour is acceptable, and preventing it would cost more than it's worth.

### I-009 · test — Two `#expect`s combine several checks with `&&`
- **Where:** `BeatBauTests/Unit/RoutineFileCodecTests.swift` (`test_encode_whenRoutine_writesVersionOneWithoutColour`), `BeatBauTests/Integration/StorageBootstrapTests.swift` (`test_run_whenRoutineIsDamaged_nextSaveDoesNotTouchKeptFile`).
- **Why:** a failure doesn't say which part broke, and it goes against "one logical assertion per test".
- **Fix:** compare one whole value (for example the sorted list of file names, or a decoded struct), or split into separate tests.

### I-010 · test — A damaged dancer file isn't tested on disk
- **Where:** `BeatBauTests/Integration/StorageBootstrapTests.swift` covers only the damaged routine.
- **Fix:** add an on-disk test: a damaged `dancer.json` is kept aside and the app starts with the starter dancer.

---

## Housekeeping

### I-011 · low · open — A per-user Xcode file is tracked in git
- **Where:** `BeatBau.xcodeproj/xcuserdata/vasil.xcuserdatad/xcschemes/xcschememanagement.plist`, committed in the initial commit even though `.gitignore` lists `xcuserdata/`.
- **Effect:** it shows as modified after every Xcode run and is noise in a public repo.
- **Fix:** `git rm --cached` the file (it stays on disk) in a housekeeping commit.
