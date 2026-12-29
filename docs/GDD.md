# The Misstruck Coin — Game Design Document (v0.2)

**Series:** Compile Errors: Volume II  
**Book:** 03 of 12  
**Genre:** Visual odd-one-out / die-search puzzle  
**Platform:** iPhone and iPad, portrait, offline, premium  
**Engine:** Godot 4.8 (Compatibility renderer)  
**Status:** Version 1.0 submitted for App Review on 2026-12-29 (`WAITING_FOR_REVIEW`); 120 campaign plates + 366 daily assays, UI, tests, screenshots, store frames, web pages and review recording complete.

## 1. Premise

Florence, 1478. An apprentice at the mint falls asleep at the die and cuts one stroke too many into a gold florin. He tries to hide it by forking a leaf on the olive branch with two quick cuts. The coin slips into circulation. Now the assay master must pick the one false strike out of every tray of coins that leaves the mint.

Each plate shows a tray of coins struck from a single die. Exactly one coin was struck from the wrong die. The player finds it by comparing hand-drawn details: rim beads, inner rings, rosette petals, the lily, legend ticks, the olive branch and the privy dot.

## 2. Core Loop

1. **Read the tray.** 9 to 36 coins from one mint; all but one are identical.
2. **Compare the die marks.** Beads, inner ring, rosette petals, lily alignment, legend ticks, branch leaves, mintmark orientation, privy dot.
3. **Flip when needed.** On later plates the visible face is completely clean. `FLIP FACE` turns the whole tray to the opposite die.
4. **Tap the odd coin.** A correct tap seals the plate. Wrong taps leave a red ring and a wax strike mark.
5. **Rate and catalogue.** A clean solve earns `FLAWLESS`; a solve using the lamp earns `CLEARED`. Identifying a fault unlocks its entry in the Die Book.

There is no timer, no failure screen, no energy system and no randomness in the answer: every plate has exactly one odd coin.

## 3. Content Structure

### 3.1 Five mints

| # | Mint | Coin | Metal | Seal | Motto | Grids (plates) |
|---|------|------|-------|------|-------|----------------|
| 0 | Florence | 1478 Gold florin | Gold | The Die | One stroke too many | 3x3 (1–6), 4x4 (7–14), 4x5 (15–24) |
| 1 | Venice | 1479 Silver grosso | Silver | The Thorn | A fork in the leaf | 4x4 (1–4), 5x4 (5–14), 5x5 (15–24) |
| 2 | Rome | 1480 Bronze quattrino | Bronze | The Cellar | The ledger remembers | 5x5 (1–12), 6x5 (13–24) |
| 3 | Paris | 1481 Billon blanc | Billon | The List | Count the petals | 5x5 (1–8), 5x6 (9–16), 6x6 (17–24) |
| 4 | London | 1482 Gold noble | Deep gold | The Five Dots | Five marks, one hand | 6x5 (1–12), 6x6 (13–24) |

Each mint has 24 plates. Campaign total: 120 plates, 3,076 individual coins.

### 3.2 Face and hidden-fault rule

- Plates 1–8 of each mint: `face = defect_side` — the fault is on the face first shown.
- Plates 9–16: `face = 1 - defect_side` — the fault is on the hidden face; the visible side is clean. The player must flip.
- Plates 17–24: alternate visible face on odd plates and hidden face on even plates.
- Twelve plates per mint hide the fault on the opposite face.

### 3.3 Fault families (14)

Obverse faults (7):

| Key | Die Book name | Note | Visual rule |
|-----|---------------|------|-------------|
| `missing_ring` | Missing Inner Ring | No raised inner ring | Inner ring omitted |
| `double_ring` | Double Inner Ring | Second ring inside | Extra concentric ring |
| `missing_petal` | Missing Petal | Rosette: 5 petals | One petal removed |
| `extra_petal` | Extra Petal | Rosette: 7 petals | One petal added |
| `rotated_rosette` | Turned Rosette | Rosette turned off-axis | Rosette rotated |
| `lily_shift` | Shifted Lily | Lily leans off-centre | Lily shifted sideways |
| `legend_tick` | Extra Legend Tick | One extra legend tick | Legend tick count +1 |

Reverse faults (5):

| Key | Die Book name | Note | Visual rule |
|-----|---------------|------|-------------|
| `extra_leaf` | Extra Leaf | Branch: one extra leaf | One leaf added to olive branch |
| `missing_leaf` | Missing Leaf | Branch: one leaf short | One leaf removed |
| `branch_fork` | Forked Branch | Short thorn forks out | Short fork on a branch |
| `privy_dot` | Privy Dot | Stray dot by mintmark | Extra dot near mintmark |
| `mintmark_turn` | Turned Mint Mark | Mintmark upside-down | Mintmark rotated 180 degrees |

Rim faults (visible on either face):

| Key | Die Book name | Note | Visual rule |
|-----|---------------|------|-------------|
| `extra_bead` | Extra Bead | Rim: one extra bead | One bead added to rim |
| `missing_bead` | Missing Bead | Rim: one bead short | One bead removed |

Each mint uses a pool of six fault types cycling four times across its 24 plates so that every mint mixes obverse, reverse and rim faults. Campaign-wide usage is balanced: `branch_fork` 16, `double_ring` 12, `rotated_rosette` 12, `lily_shift` 12, `extra_leaf` 12, `missing_petal` 8, `legend_tick` 8, `privy_dot` 8, `mintmark_turn` 8, `extra_bead` 8, `missing_ring` 4, `extra_petal` 4, `missing_leaf` 4, `missing_bead` 4.

### 3.4 Daily assay

- One seeded plate for every calendar date, keyed `MM-DD`, covering all 366 dates including `02-29`.
- Mint = day index modulo 5; fault rotates through the full 14-fault pool.
- Grids cycle through 4x4, 5x5, 5x6 and 6x6; hidden-face rule reverses every three days.
- The date picks a fixed seed, so every player gets the same assay on the same day. There is no streak, timer or penalty.

## 4. Scoring and Feedback

- **FLAWLESS:** solved with zero wrong taps and no lamp used.
- **CLEARED:** solved after one or more wrong taps or after using the lamp.
- **STRIKES:** up to three wax dots; each wrong tap turns a dot red and marks that coin.
- Third wrong tap automatically lights the lamp. Player may also press `LAMP` at any time.
- Tapping a coin already marked wrong adds no duplicate to `wrong_indices`; it still counts as another wrong strike.
- A solved plate locks all taps until `NEXT PLATE` / `MINTS`.

## 5. Save Model

Single JSON file at `user://misstruck_coin_save.json`:

- `solved`: map of campaign plate index (string) to `true`.
- `ratings`: map of plate index to `"FLAWLESS"` or `"CLEARED"`.
- `daily`: map of `MM-DD` to `true`.
- `seen`: map of fault key to `true` (Die Book unlocks).
- `settings.sound`: boolean.
- `current`: last opened campaign plate.

Erase progress asks for a second confirming tap within four seconds and keeps the sound preference.

## 6. Screen Map

- **Title:** large gold florin, series kicker, title, progress (`Plates sealed x/120 · Flawless y`), buttons `ENTER THE MINT`, `FIVE MINTS`, `DIE BOOK`, `DAILY ASSAY`, `SETTINGS`.
- **Five Mints:** five mint cards with metal medallion, years, seal, motto, progress bar and resume plate; bottom row `DIE BOOK x/14` and `BACK TO TITLE`.
- **Game:** mint name and code, `PLATE xx/24`, strike dots, face label (`OBVERSE · LILY` / `REVERSE · BRANCH`), tray with coin grid, instruction line, `LAMP` and `FLIP FACE`, solved modal with rating, fault name, die note and `NEXT PLATE` / `MINTS`.
- **Die Book:** 14 cards; locked entries show `UNSTRUCK`; unlocked show die note.
- **Daily Assay:** same game layout with `TODAY'S MISSTRUCK COIN` and date.
- **Settings:** sound toggle, assayer's pledge (offline, no account, local save), erase progress with confirm.

All UI, code comments, metadata and web pages are English only.

## 7. Visual and Audio Direction

- Palette: espresso/velvet brown background, antique gold highlights, parchment cream text, burgundy error accents. Each mint has its own metal palette: Florence gold, Venice silver, Rome bronze, Paris billon pale gold, London deep gold.
- Coins are drawn procedurally in `main.gd` (`_draw_coin`) using gradient fills, rim beads, inner ring, legend ticks, obverse lily/rosette or reverse shield/olive branch, mintmark and fault overlays. No bitmap coin assets are required.
- Audio is synthesised at runtime with `AudioStreamGenerator`: short metallic click on tap, low thud on wrong strike, four-note rising chime on solve. No audio files ship.

## 8. Technical Architecture

- `scripts/engine.gd`: pure static functions — defect face lookup, initial/flip state, lamp, tap result, rating, date keys, mint ranges, stage labels.
- `scripts/main.gd`: single Control drawing all screens, handling input via `_gui_input`, storing progress, audio synthesis.
- `data/levels.json`: 120 campaign plates, 5 mints, 14 faults, 366 daily plates.
- `tools/gen_levels.py`: deterministic generator.
- `tests/test_rules.gd`: 4,485 assertions.
- `tests/smoke_ui.gd`: 40 UI flow assertions.
- `scripts/capture_shots.gd`: real-window capture of 14 screens at 360x640, 360x780 and 480x640; includes pointer hit test.
- `tools/make_icon.py`, `make_store_shots.py`, `make_web_shots.py`, `make_contact_sheet.py`, `check_pages.py`.

## 9. Accessibility and Readability

- Faults are shape/count/alignment changes, never colour-only.
- Coins stay large and tappable at the densest 6x6 grid (360x640 minimum viewport).
- Sound is optional.
- No timer or reflex requirement; puzzles are turn-based and can be studied indefinitely.

## 10. Release Checklist

- [x] 120 campaign plates and 366 daily assays generated and validated
- [x] Rule tests (4,485 checks) and UI smoke (40 checks) passing locally
- [x] Three-resolution captures: 14 standard, 14 tall, 14 wide
- [x] Icon 1024x1024, 8 iPhone + 6 iPad store frames, 8 web shots, contact sheet
- [x] Static Pages pages: index, privacy, support
- [x] Privacy label target: Data Not Collected
- [x] App Store availability target: all countries except mainland China
- [x] CI workflow written
- [ ] Create GitHub repository `lm203688/misstruck-coin` and enable Pages
- [ ] Register bundle `com.lixing.compileerrorsmisstruckcoin` and ASC app record
- [ ] Metadata, screenshots, price $2.99, privacy, availability
- [ ] Xcode 27 / iOS 27 archive upload, review recording, 2.1 notes, submit
- [ ] Post-release local Windows backup and retrospective

## Retrospective (2026-12-29)

This retrospective is written at submission time. Verified facts come from local runs, GitHub Actions and App Store Connect read-backs; no post-launch user analytics exist yet because the app has not shipped.

### What worked
- The 14-fault system is honest: every plate is deterministic, has one odd coin, and the fault is legible without text. A single procedural coin renderer serves campaign, daily assay, die book, solved panel and store art, so there is no asset drift.
- Rule tests (4,485 checks, 0 fails) and a dedicated UI smoke test (40 checks, 0 fails) covered navigation, flip, lamp, three-strike auto-hint, daily assay, die book, settings and erase before release.
- Three-resolution capture (360x640, 360x780, 480x640) caught two layout defects that a single-resolution check missed: the chapter motto collided with the plate line, and the erase note overlapped the button. Both were fixed before screenshots were accepted.
- The store set (8 iPhone 1320x2868 + 6 iPad 2064x2752) and three web pages were generated from the same captures, and all 14 frames uploaded to App Store Connect reached `COMPLETE` on the first attempt.

### What hurt
- The first CI run failed in "Compose App Store frames" because CI captured only the default 360x640 set while the composer required `shots_tall/` and `shots_wide/`. Fix: capture all three resolutions inside CI in explicit order before composing. This class of failure should have been caught by running the workflow locally or by checking artifact inputs first.
- The first `appStoreVersionLocalizations` PATCH included `whatsNew` on a version with no build; App Store Connect returned `409 STATE_ERROR: Attribute 'whatsNew' cannot be edited at this time`, which failed the whole request. A narrow retry saved only `description`; keywords, promotional text, support URL and marketing URL had to be written again in a separate patch. Lesson: patch immutable-until-build fields separately, and always read back every field.
- The `xcode-27` archive run sat queued for 25 minutes with no job and no runner. A second dispatch obtained a runner in under a minute and finished successfully. The first queued run could not be cancelled through the REST API (409). Next workflow should declare a `concurrency` group so a re-dispatch automatically cancels stale queued runs, and dispatch should be retried if no job appears within about 8 minutes.
- The recording driver calls the game's own public test hooks (`_on_button`, `_tap_coin`) rather than raw OS pointers. This is the same accepted pattern used for prior books, but it means the recording verifies the shipped scene and rules, not touch hit-testing; a separate UI smoke test still owns pointer-hit coverage.
- The Die Book ships 14 clearly distinguishable faults, not the 24 listed in the early concept. The 14 are stable and documented everywhere (data, UI, metadata, GDD); the remaining 10 are deferred, not silently dropped. Adding them later would require a legibility study, not just more data.

### Facts to carry forward
- Submitted version: 1.0, build 1 (`00ba38b8-225d-43bc-a545-87ab2a643d67`, `VALID`, min iOS 16.0, `usesNonExemptEncryption=False`), bound to version `8e58fdbb-291f-4b3e-87d3-89aa25cba5c0`.
- Submission `52834921-9feb-4a05-b487-372049b6931a` entered `WAITING_FOR_REVIEW` at `2026-12-29T06:06:06.306Z`.
- App Privacy is published as "Data Not Collected"; availability is 174 territories with mainland China excluded; price is USD 2.99; age rating is 4+.
- Review recording: 720x1280, 20 fps, H.264, 87.55 s, 3,291,103 bytes, MD5 `6133c10e51e063021c7aa8c40548dd53`, attached as `a084b5ec-f4f3-4d68-8030-060442c3482c` (`COMPLETE`); review notes are 2,968 characters.

### Iteration checklist for the next book (Volume II, 04)
1. Define one manifest of required metadata fields and assert read-back values after every PATCH; never bundle `whatsNew` with pre-submission fields.
2. Add CI steps for all screenshot resolutions before the compose step; fail the job if any expected directory has fewer than the required count.
3. Add a `concurrency` group to the archive workflow; treat no-runner-after-8-minutes as a stale queue and re-dispatch once.
4. Keep the same acceptance gates for the next book: rule tests >= 1,000 checks and 0 fails; UI smoke covers every button and state transition; three-resolution captures with pointer hit-test `ok=true`; store frames measured for text overflow at production size; all store screenshots `COMPLETE`; Pages root/privacy/support HTTP 200; App Privacy published; availability 174 with CHN off; build `VALID` and bound; review recording `COMPLETE` and notes < 4,000 chars; submission `WAITING_FOR_REVIEW`.
5. Design each new fault so it is recognisable at the smallest coin size used in a 6x6 London plate; if a 15th+ fault cannot meet that bar, keep it out of the campaign rather than reducing clarity.
6. On `READY_FOR_SALE`, run the Windows local backup (source, store frames, captures, metadata, pages, release artifacts; exclude `.git`, `.godot`, build caches and all credentials) and update the backup manifest and checksum files.