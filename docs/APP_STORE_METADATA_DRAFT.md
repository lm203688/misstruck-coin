# App Store Metadata Draft — The Misstruck Coin

Status: draft for ASC setup. Fill actual IDs in `ids.json` after the app record exists.

## Core fields

- **App name:** The Misstruck Coin (17 chars)
- **Bundle ID:** com.lixing.compileerrorsmisstruckcoin
- **SKU:** misstruckcoin-ios-001
- **Primary language:** English (U.S.)
- **Subtitle:** Find the False Strike (22 chars)
- **Promotional text (170 max):** One coin on every plate was struck from the wrong die. Compare beads, petals and leaves across 120 Renaissance plates. A fresh daily assay. Offline, no ads, no IAP.
- **Keywords (100 max):** coin,puzzle,spot difference,odd one out,renaissance,visual,brain,offline,daily,find
- **Support URL:** https://lm203688.github.io/misstruck-coin/support.html
- **Privacy Policy URL:** https://lm203688.github.io/misstruck-coin/privacy.html
- **Marketing URL:** https://lm203688.github.io/misstruck-coin/
- **Copyright:** 2026 Compile Errors: Volume II

## Description

One coin on every plate was struck from the wrong die. Find it.

Florence, 1478. An apprentice at the mint fell asleep at the die and cut one stroke too many into a gold florin. He forked a leaf on the olive branch to hide it. The coin slipped into circulation — and now every tray that leaves the mint carries one false strike.

The Misstruck Coin is a hand-crafted visual puzzle for iPhone and iPad. Each plate shows a tray of 9 to 36 coins from one Renaissance mint. All but one were struck from the same die. Compare the rim beads, inner rings, rosette petals, the lily, legend ticks, the olive branch and the privy dot, then tap the odd coin.

FIVE RENAISSANCE MINTS
• Florence — 1478 gold florin, 3×3 to 4×5 trays
• Venice — 1479 silver grosso, 4×4 to 5×5 trays
• Rome — 1480 bronze quattrino, 5×5 to 6×5 trays
• Paris — 1481 billon blanc, 5×5 to 6×6 trays
• London — 1482 gold noble, 6×5 to 6×6 trays

120 PLATES · 14 FAULTS · ONE DIE BOOK
Every plate hides exactly one mis-struck coin and exactly one fault. Early plates show the fault on the face you see. Later plates are completely clean on the visible side: tap FLIP FACE to turn the whole tray and read the other die. Each fault you identify unlocks an entry in the Die Book, from a Missing Inner Ring to a Forked Branch, a Turned Mint Mark or an Extra Legend Tick.

THREE STRIKES LIGHT THE LAMP
No timer, no fail screen, no dead ends. A wrong tap leaves a red ring and a wax strike mark. Three wrong strikes light the LAMP automatically; you can also light it yourself at any time. The lamp rings the true coin in warm gold, but a lamp-assisted plate is rated CLEARED, not FLAWLESS.

A FRESH DAILY ASSAY
Every calendar date picks its own mint, fault and tray from a fixed seed. One misstruck coin a day, the same for every player. No streak to lose, no timer to beat — just one more quiet puzzle with your coffee.

QUIET BY DESIGN
• Premium offline game — no ads, no in-app purchases, no subscriptions
• No account, no analytics, no network connection required
• Progress is stored in one local file on your device and can be erased in SETTINGS
• Sound effects are synthesised on the fly and can be switched off
• Every coin is drawn at device resolution from the same die geometry

Read the tray. Flip the face. Light the lamp. Find the one false strike.

## App Store review notes (Guideline 2.1)

The Misstruck Coin is a completely offline single-player puzzle game. No login, account, network call, tracking or in-app purchase is required to play.

How to test the core loop:
1. On the title screen tap ENTER THE MINT.
2. Florence Plate 1 shows a 3×3 tray of nine gold florins. Exactly one coin is missing its raised inner ring; all other coins are identical.
3. Tap the odd coin to seal the plate. A modal appears with rating FLAWLESS, fault name Missing Inner Ring and a NEXT PLATE button.
4. To test a wrong tap, tap any ordinary coin: a red ring and wax strike mark appear. Three wrong taps light the LAMP and ring the true coin in gold.
5. To test the hidden-fault rule, tap NEXT PLATE until Plate 9 or use FIVE MINTS → Florence → resume. On Plate 9 the visible reverse is clean; tap FLIP FACE to reveal the obverse fault.
6. DAILY ASSAY on the title screen opens the seeded plate for today's date. It has no timer and can be cleared in one tap on the odd coin.
7. DIE BOOK lists all 14 fault types; entries unlock as plates are sealed. SETTINGS has a sound toggle and an erase-progress button that asks for a second confirming tap.

A screen recording from a physical iPhone/iPad is attached to the review detail if required by the reviewer.

## Pricing, rating and availability

- **Price:** USD 2.99 (tier equivalent), no in-app purchases
- **Age rating:** 4+ (no objectionable content)
- **Primary category:** Games / Puzzle
- **Secondary category:** Games / Board
- **Availability:** All App Store territories except mainland China
- **Devices:** iPhone and iPad, portrait; minimum iOS 16.0
- **Privacy label:** Data Not Collected

## Screenshot plan

- iPhone 6.9-inch (1320×2868): iphone-01 … iphone-08, ordered title → gameplay → lamp → solved → mints → daily → settings → daily cleared
- iPad 13-inch (2064×2752): ipad-01 … ipad-06, ordered title → mints → flip face → daily → gameplay → settings