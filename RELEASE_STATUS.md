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
| Pages bundle | DONE (local) | `index.html`, `privacy.html`, `support.html`; `tools/check_pages.py` PASS |
| CI workflow | DONE (written) | `.github/workflows/ci.yml` |
| GDD | DONE | `docs/GDD.md` |
| Metadata draft | DONE | `docs/APP_STORE_METADATA_DRAFT.md` |
| GitHub repository | PENDING | Planned `lm203688/misstruck-coin` |
| GitHub Pages | PENDING | Planned https://lm203688.github.io/misstruck-coin/ |
| ASC bundle ID and app record | PENDING | Planned bundle `com.lixing.compileerrorsmisstruckcoin`, SKU `misstruckcoin-ios-001` |
| Metadata, screenshots, price, privacy, availability | PENDING | Draft ready in `docs/APP_STORE_METADATA_DRAFT.md`; price $2.99, 4+, exclude mainland China |
| Xcode 27 / iOS 27 archive upload | PENDING | Reuse CI archive pipeline |
| Review recording and 2.1 notes | PENDING | Reuse review-lab driver |
| Review submission | PENDING | App not yet submitted |
| Post-release Windows backup | PENDING | `C:\Users\xing\Desktop\应用\游戏\iOS游戏备份\LanternDepths` format to be reused for `MisstruckCoin` after release |

## Next actions

1. Create `lm203688/misstruck-coin`, push `app/`, enable GitHub Pages from `main` root, wait for `misstruckcoin-ci` green and Pages 200 on all three pages.
2. Register bundle ID and ASC app record; fill metadata, 8 iPhone + 6 iPad screenshots, price, privacy label, 4+ rating, availability excluding mainland China.
3. Archive with Xcode 27 / iOS 27 SDK, upload build 1, attach to version 1.0.
4. Record review demo, attach to review detail, add Guideline 2.1 notes, submit for review.