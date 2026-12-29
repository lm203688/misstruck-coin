# Release Status — The Misstruck Coin

Last updated: 2026-12-29

| Area | Status | Evidence / note |
|------|--------|-----------------|
| Local Godot project | DONE | `app/` with `project.godot`, `scenes/Main.tscn`, `export_presets.cfg` (iOS, team 98KA35Y747, bundle `com.lixing.compileerrorsmisstruckcoin`, 1.0 build 1, min iOS 16.0, project-only export) |
| Content data | DONE | 120 campaign plates, 5 mints, 14 faults, 366 daily assays, 3,076 campaign coins |
| Rule engine | DONE | `scripts/engine.gd` |
| UI and art | DONE | `scripts/main.gd`: title, five mints, game, die book, daily assay, settings; procedural coins; synthesised audio |
| Rule tests | DONE | `tests/test_rules.gd`: 4,485 checks, 0 fails |
| UI smoke test | DONE | `tests/smoke_ui.gd`: 40 checks, 0 fails |
| Three-resolution captures | DONE | `shots/` 14 at 360x640; `shots_tall/` 14 at 360x780; `shots_wide/` 14 at 480x640; pointer hit test ok |
| App icon | DONE | `assets/icon.png` 1024x1024 RGB; `web/icon.png` |
| Store frames | DONE | `store/iphone-01..08.png` 1320x2868; `store/ipad-01..06.png` 2064x2752 |
| Web gallery | DONE | `web/shots/shot-01..08.jpg` |
| Contact sheet | DONE | `docs/contact_sheet.png` |
| Pages bundle | DONE | `index.html`, `privacy.html`, `support.html`; `tools/check_pages.py` PASS |
| CI workflow | DONE | `.github/workflows/ci.yml`; run `52457061876` success (rules 4,485 / UI 40 / three-resolution captures / frames / Pages validation) |
| GDD | DONE | `docs/GDD.md` |
| Metadata draft | DONE | `docs/APP_STORE_METADATA_DRAFT.md` |
| GitHub repository | DONE | `lm203688/misstruck-coin` (public, main) |
| GitHub Pages | DONE | https://lm203688.github.io/misstruck-coin/ , `/privacy.html`, `/support.html` all HTTP 200 |
| ASC bundle ID and app record | DONE | bundle `com.lixing.compileerrorsmisstruckcoin` (`8HK63M776D`); App `6853474891`; version 1.0 `8e58fdbb-291f-4b3e-87d3-89aa25cba5c0` |
| Metadata, screenshots, price, privacy, availability | DONE | description 2,319 / keywords 83 / promotionalText 164 / subtitle `Find the False Strike`; support and marketing URLs live; copyright `2026 Xing Li`; GAMES / GAMES_PUZZLE / GAMES_BOARD; 4+; 8 iPhone + 6 iPad screenshots all COMPLETE; $2.99 price schedule; App Privacy published (Data Not Collected); availability 174 territories, mainland China off |
| Xcode 27 / iOS 27 archive upload | DONE | workflow `followdeck-ios/.github/workflows/misstruckcoin-ios-archive.yml`; run `52460813017` success on `xcode-27` (Xcode 27.2, Godot 4.8); build `00ba38b8-225d-43bc-a545-87ab2a643d67` version 1 VALID, minOs 16.0, usesNonExemptEncryption False; bound to version 1.0 |
| Review recording and 2.1 notes | DONE | `misstruck-coin-1.0-review-recording.mp4` (720x1280, 87.55 s, 3,291,103 B, md5 `6133c10e51e063021c7aa8c40548dd53`); ASC attachment `a084b5ec-f4f3-4d68-8030-060442c3482c` COMPLETE; notes 1,875 -> 2,968 chars |
| Review submission | DONE | submission `52834921-9feb-4a05-b487-372049b6931a` state `WAITING_FOR_REVIEW`, submittedDate `2026-12-29T06:06:06.306Z`; version 1.0 `WAITING_FOR_REVIEW` with build 1 |
| Post-release Windows backup | PENDING | `C:\Users\xing\Desktop\应用\游戏\iOS游戏备份\MisstruckCoin` after release |

## Next actions

1. Monitor App Store Connect review status for version 1.0; on rejection read review detail/messages and resolve.
2. After `READY_FOR_SALE`, run the Windows local backup to `C:\Users\xing\Desktop\应用\游戏\iOS游戏备份\MisstruckCoin`.
