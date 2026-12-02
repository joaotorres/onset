Design return for tickets 104, 105.

## New tokens

**Caller shades.** Three shades, all computed from `Player#color` (the hex, `C` below) by a fixed percentage per theme, so no theme-specific markup and no hand-picked value: a room from before ticket 54 with any hex gets the same rule. CSS can compute each with `color-mix`, keyed on `<html>`:

| Shade | Dark | Light |
|---|---|---|
| `tint` (band fill, status panel fill) | `color-mix(in srgb, C 10%, transparent)` | `color-mix(in srgb, C 12%, transparent)` |
| `ring` (band 2px edge, status panel 2px border, pick ring) | `C` | `color-mix(in srgb, C 70%, black)` |
| `strong` (name, seconds, countdown progress, SET! ring progress) | `color-mix(in srgb, C 70%, white)` | `color-mix(in srgb, C 55%, black)` |

The dot stays `C` in both themes. The tint is an alpha fill, so it sits on whatever is under it: the page (band, `gray-950` / `gray-50`) or the panel surface (status panel, `gray-900` / white). Tracks are as built: `gray-700` on the big screen band, `gray-800` on the player screen's SET! ring in dark, `gray-300` in light.

What the formula gives, per preset (ratios are WCAG; the tint is composited over the page for the band and over the panel surface for the status panel).

Dark, `gray-950` page, band track `gray-700`, panel track `gray-800`:

| Color | ring | strong | name and seconds on band tint (4.5) | ring on page (3) | ring on band tint (3) | band progress on track (3) | name on panel tint (4.5) | ring on panel tint (3) | SET! ring progress on track (3) |
|---|---|---|---|---|---|---|---|---|---|
| red #E74C3C | #E74C3C | #EE8277 | 7.23 | 5.27 | 4.92 | 3.97 | 6.25 | 4.25 | 5.65 |
| green #2ECC71 | #2ECC71 | #6DDB9C | 10.42 | 9.58 | 8.47 | 6.03 | 8.77 | 7.13 | 8.59 |
| light yellow #F1C40F | #F1C40F | #F5D657 | 12.16 | 12.12 | 10.52 | 7.17 | 10.19 | 8.82 | 10.22 |
| purple #9B59B6 | #9B59B6 | #B98BCC | 6.80 | 4.31 | 4.02 | 3.74 | 5.86 | 3.46 | 5.32 |
| teal #1ABC9C | #1ABC9C | #5FD0BA | 9.61 | 8.36 | 7.47 | 5.51 | 8.12 | 6.31 | 7.84 |
| pink #E91E63 | #E91E63 | #F06292 | 6.22 | 4.63 | 4.39 | 3.35 | 5.43 | 3.84 | 4.78 |
| cyan #00BCD4 | #00BCD4 | #4DD0E1 | 9.76 | 8.77 | 7.81 | 5.61 | 8.24 | 6.59 | 7.99 |
| light green #8BC34A | #8BC34A | #AED580 | 10.68 | 9.59 | 8.46 | 6.20 | 8.98 | 7.12 | 8.83 |

Light, `gray-50` page, white panel, tracks `gray-300`:

| Color | ring | strong | name and seconds on band tint (4.5) | ring on page (3) | ring on band tint (3) | band progress on track (3) | name on panel tint (4.5) | ring on panel tint (3) | SET! ring progress on track (3) |
|---|---|---|---|---|---|---|---|---|---|
| red #E74C3C | #A2352A | #7F2A21 | 7.67 | 6.53 | 5.62 | 6.32 | 8.00 | 5.86 | 6.32 |
| green #2ECC71 | #208F4F | #19703E | 5.35 | 3.95 | 3.61 | 4.14 | 5.56 | 3.76 | 4.14 |
| light yellow #F1C40F | #A9890A | #856C08 | 4.59 | 3.20 | 3.02 | 3.45 | 4.77 | 3.14 | 3.45 |
| purple #9B59B6 | #6C3E7F | #553164 | 8.61 | 7.59 | 6.54 | 7.09 | 8.97 | 6.81 | 7.09 |
| teal #1ABC9C | #12846D | #0E6756 | 5.83 | 4.44 | 4.01 | 4.58 | 6.07 | 4.17 | 4.58 |
| pink #E91E63 | #A31545 | #801036 | 8.17 | 7.30 | 6.08 | 6.95 | 8.51 | 6.34 | 6.95 |
| cyan #00BCD4 | #008494 | #006775 | 5.64 | 4.27 | 3.85 | 4.44 | 5.87 | 4.01 | 4.44 |
| light green #8BC34A | #618834 | #4C6B29 | 5.37 | 3.93 | 3.63 | 4.12 | 5.59 | 3.78 | 4.12 |

Every preset passes every bar with the one formula, so no preset needs more than it gives. The tightest: light yellow in light (name 4.59 on the band, ring 3.02 on the band tint, progress 3.45) and purple in dark (ring 3.46 on the panel tint). Light yellow's progress passes 3:1 here, where the old `yellow-600` countdown (2.81:1) did not. A hex that is not a preset is not checked: a very light hex (near white) would not hold the dark-theme tint, and a very dark one would not hold the dark ring; presets are all mid-tones, and a pre-54 room is not expected to hold one. Said in Open questions.

**Pick ring gap color.** The gap inside the pick ring is the page color of the theme: `gray-950` `#030712` dark, `gray-50` `#F9FAFB` light. No new value, a reuse.

## New components

**Pick ring** (tickets 104). A two-part ring on the card's wrapper, drawn as two `box-shadow` spreads, so it follows the wrapper's corner radius (radius plus spread) and the card, its shapes, its colors and its size are never touched, and the board never moves:

1. a gap in the page color, `k` px wide, against the card, so the ring is flanked by the page on both sides (the card face is `#FAFAFA` near white, so a bright ring touching it would fall to 1.6:1 for the light yellow);
2. the ring, `w` px wide, in the caller's `ring` shade.

| Place | Card | Gap between cards | `k` | `w` | Reaches from the card | Half the gap |
|---|---|---|---|---|---|---|
| Big screen | 171×240 | 24px | 3px | 6px | 9px | 12px |
| Computer player screen | 106×148 | 12px | 2px | 3px | 5px | 6px |
| Phone portrait | 54×76 | 5px | 1px | 2px | 3px | 2.5px |
| Phone landscape | 55×77 | 5px | 1px | 2px | 3px | 2.5px |

On the big screen and the computer, two neighboring picked cards keep their rings apart (6px and 2px clear). On a phone two neighboring picked cards have rings that overlap by 1px, in the same color: the three picks of one claim read as one frame, no card of the neighbor is covered but 1px of its edge.

On the wrapper, in `box-shadow` order, top first: `0 0 0 {k}px <page>, 0 0 0 {k+w}px <ring shade>`. A pick ring is never drawn on a focusable card: the board is read-only on the screens that draw it (SPEC §8 state 4), so no focus outline competes with it.

Together with the other marks on one card:

- **Light card edge.** The wrapper's light edge (`0 0 0 1px #D1D5DB` and its soft shadow) stays on cards with no ring. A picked card in light shows the gap and the ring in its place: the gap, in `gray-50`, covers the 1px edge, and the soft shadow is dropped on that card. The ring is 2 to 6px wide and colored, the edge 1px and gray, so they never read as one.
- **Blue selected ring** (4px, `blue-400` / `blue-500`, scale 0.95). Never on the same screen: the claimer's own screen takes no pick broadcast and draws no pick ring, and every other screen draws no selected ring. Nothing to stack.
- **Green arrival outline** (3px). It stays against the card, as built, and the pick ring goes outside it past the same gap: from the card out, 3px `green-400` (`green-600` light), `k` px of page, `w` px of ring. On a phone that is 6px from the card against half a 5px gap, so the ring reaches 3.5px over the neighbor's edge; only while the outline shows. Drawn on `claim-p8-dark` (card with the teal ring and the outline) and zoomed in the sheet. The teal caller was chosen as the hard case: teal against `green-400` is 1.38:1, so without the gap the two would run together.
- **Focus outline.** Not on a pick: see above.

## New or changed rules

- **Claiming band** (big screen), replaces the "Band, Claiming" row of the tinted panels table: dark, the `tint` (10%) fill, a 2px `ring` edge (`C`), the countdown progress, the seconds and the name in `strong`, the track `gray-700`; light, the `tint` (12%) fill, a 2px `ring` edge (`C` 70% + black), the progress, the seconds and the name in `strong` (`C` 55% + black), the track `gray-300`. "is calling SET!" stays in the primary text color, as built. The bot mark in the band (Components > Bot mark) takes the band's name color, which is now `strong`, in place of `yellow-400` dark / `yellow-800` light.
- **Status panel, someone else claiming** (player screen), replaces the "Someone else claiming" row and the component line "`gray-900` with a `yellow-400` border": the fill is the `tint` over the panel surface (`gray-900` dark, white light), not a plain panel; the 2px border is the `ring` shade; the name is bold in `strong`; the dot stays `C`; "is calling SET!" stays `gray-300` dark / `gray-700` light; the bot mark stays `gray-400` / `gray-600` as built (16px, 4px closer to the name). The panel has no ring of its own: the SET! ring is the countdown.
- **SET! ring, someone else claiming**: 128px ring, 5px stroke, around the 100px disabled button, progress in `strong`, track `gray-800` dark / `gray-300` light. The seconds inside (38px) and the small "SET!" label (12px) stay in the disabled button's neutral colors (`gray-200` / `gray-400` dark, `gray-800` / `gray-600` light), as built.
- **Countdown progress row** (Disabled, rings, outlines): the `yellow-400` / `yellow-600` entry becomes "caller's `strong`" for the Claiming band and the SET! ring. `red-500` and `purple-400` entries are unchanged. The 2.81:1 note on `yellow-600` goes with it.
- **Meaning table, yellow row**, should read: "yellow-400: a claim in progress, on the scoreboard entries (both screens) and the claimer's own claim bar on their player screen. The call's announcement to everyone else, the big screen's Claiming band, the other players' status panel and SET! ring, and the rings on the cards the caller has picked, shows in the caller's player color instead (derived shades, Shared: Tokens), never a meaning color."
- **What stays yellow**: scoreboard rows and chips (solid `yellow-400`, `gray-950` text, the bot mark `gray-950` on it) on both screens, and the claimer's own "Your SET!" bar and its ring. **What stays neutral**: "is calling SET!", every hint line, the dot of the caller's row, every other word.
- **The caller's color against the yellow row**: the row is solid fill with dark text; the band and the status panel are never solid, always a tint with an edge and colored words. For the yellow player (`#F1C40F`) the light band is a pale gold tint (`#F8F4DF`) with an olive ring (`#A9890A`) and dark gold words (`#856C08`); the dark band a faint yellow wash with a bright ring and pale gold words (`#F5D657`). For the light green player the band reads green beside the yellow row. On the row itself the dot keeps its 2px black 20% edge as built, so a `#F1C40F` dot is seen on `#FACC15`.
- **Pick ring is not a new meaning**: it marks a card, in the caller's color; the words ("is calling SET!") say what is happening, a call, never a find or a miss. A caller whose color is near purple, red or green does not change the panel's words.
- **Opening with no picks** (a claim a tap started, a SET! call): no pick rings, the rest as drawn on the boards. Drawn on no extra board; `claim-p8-dark` or `claim-c-dark` with the rings removed.
- **The claimer's own screen** does not change: the blue selected ring, the tray, the n/3 count, the yellow "Your SET!" bar. No board.
- **Other band and panel states** (No Set, Refused, Correct, Wrong, Time's up, locked out) are unchanged: no board.

## Decisions the spec does not cover

- **The ring's form**: two parts (page-colored gap, then the ring), widths scaled to the card (gap 3, 2, 1px; ring 6, 3, 2px for big, computer, phone). Instead of: one ring touching the card, which falls to 1.6:1 against the card face for the light yellow in dark and gives no clean line against the arrival outline; and a one-size ring, which on a phone (5px gap) would cover the neighbor's card.
- **Where the ring sits**: outside the card on the wrapper, box-shadow, so it follows the corner radius and never restyles the card. Instead of: an inner ring or an overlay on the card.
- **On a card also just dealt**: the arrival outline stays against the card and the pick ring goes outside it past the gap. Instead of: the ring replacing the outline (the dealt card would look like any picked card), or the outline over the ring.
- **Ring offset when the outline ends**: the ring is at `k` from the card with no arrival outline and at `3 + k` while the outline shows (the 3-second window); at its end the ring steps inward 3px, when the outline is already invisible. Instead of: the ring always 3px out (it would cover the neighbors on a phone) or an animation of the offset.
- **Phone rings of neighbors overlap by 1px** when both are picked, in one color; the alternative (a 1.5px ring) would be thin on a 54px card.
- **Light card edge** is hidden under the gap and the soft shadow dropped on a picked card in light. Instead of: keeping the edge outside the ring (a gray hairline outside the colored ring).
- **One shade formula, three shades** (`tint`, `ring`, `strong`), `ring` and `strong` split only in light and dark respectively: in dark the ring is `C` itself and only the text and progress are lightened; in light the ring is `C` 70% + black and the text and progress `C` 55% + black. The countdown progress and the text share `strong`, because 4.5:1 on the tint and 3:1 against the `gray-300` track ask almost the same luminance. Instead of: eight hand-picked values, or a single shade for ring, text and progress (the dark ring would then be pale and the light ring too dark).
- **Dark ring is `C` itself**, so the dark band's edge and the pick ring are the player's exact color; the light ring is darkened to hold 3:1 on `gray-50`, so a light yellow caller shows an olive ring in light.
- **What "tint" is on the player screen**: the same alpha fill as the band (10% dark, 12% light) over the panel surface, with the ring-colored border, not a wash on the border only. Beside the No Set panel (`purple-950`, a solid deep violet, with a countdown ring and "n/m agreed") and the Refused panel (`gray-900`, `purple-500` border, no ring), a purple caller's panel is a faint violet wash with the dot, the name and "is calling SET!"; the words, the dot and the SET! ring with its seconds say it is a call. No other cue was added.
- **The status panel's countdown ring**: SPEC §8 state 4 lists "its countdown ring" among what takes the color. Read as the SET! ring, which is the only countdown on that screen. The panel gets no ring of its own. Instead of: adding a second ring to the panel.
- **The seconds in the disabled SET! and its "SET!" label** stay neutral (as built), the ring around them takes the color. Instead of: the seconds in `strong`.
- **Boards**: the caller of each screen is named Alex (or Hard bot) and the viewer Sam, with the other six presets in preset order; the claiming scoreboard entry is solid yellow; Sam's entry has the own-entry tint, `gray-800`/`gray-500` dark and `gray-100`/`gray-500` light.
- **Picks drawn**: board 1 two non-adjacent cards (4, 8); board 2 the three cards (3, 4, 5) a Set (all different in each attribute: blue 2 diamond outlined, orange 1 squiggle solid, magenta 3 oval striped), vertically adjacent, so the ring is seen next to the Color-blind orange and magenta; board 3 two vertically adjacent picks plus one, one of them also dealt; board 4 one; board 5 two.
- **Seconds drawn**: the big band at 11 of 15 (board 1), the bot's at 15 (board 2, the start of its claim), the player screens at 9, 14 and 7. Arbitrary points in the same countdown.

## Open questions

- **A hex outside the presets** (a pre-54 room): the formula is checked on the 8 presets only. A very light hex (near white) fails the dark tint's visibility and the light ring's 3:1; a very dark hex fails the dark ring's 3:1 on `gray-950`. Not designed for: for triage to decide whether the build clamps the lightness of an off-preset color.
- **The ring on the white card face in dark** is under 3:1 for green (2.01), light yellow (1.59), teal (2.31), cyan (2.20) and light green (2.01); red (3.66), purple (4.47) and pink (4.16) pass. The page-colored gap flanks the ring on both sides, so every ring is 4.31:1 or more on the page in dark and 3.20:1 or more in light (sheet), and the sheet marks the face ratio with an asterisk. No color was left without a ring that reads; this is a note, not an open color.
- **Build detail for the arrival outline**: `animate-arrive` fades to transparent and holds (`forwards`), so the class may stay on the card after the 3 seconds. The ring's extra 3px (past the outline) must end with the animation, not with the class's removal, or a card dealt earlier would keep a 3px-further ring. For the build, in the ticket's scope.
- **On a phone two adjacent picks overlap by 1px** (5px gap); a build that prefers no overlap would have to drop the ring to 1.5px.
- **The pre-existing boards disagree with the new ones**, on purpose (Boundaries): `l-big-claiming`, `bot-big-claiming-light`, `play-p8-other`, `play-p3-other`, `play-l-other`, `play-c-other`, `l-play-p-other`, `l-play-l-other`, `l-play-c-other` and `bot-play-p8-other-dark` draw the yellow band, panel and ring and no pick rings, and the light band as a solid `#FEFCE8` fill with an `#EAB308` ring (now a 12% alpha tint with the player's darkened ring); the older player boards also show "Ada" as the viewer and locked entries at 45% opacity, which the build has since changed (tickets 76, 91). The next brief that touches a claiming board redraws them.
- **Nothing found that a user would notice working differently from the spec.**

## Artboards added or changed

The title note: "13 · Claiming · picks and caller color (tickets 104, 105)", in a new row under "12 · Bots". Six boards added, all self-contained (no themed component imported), no existing board changed; `project/canvas.json` gained the note, the six boards and their `order` entries.

- `claim-big-dark`: big screen, 1920×1080, dark, Classic. Alex (`#9B59B6`) is calling SET!, band in purple, countdown at 11, 12 cards, 5 players on the rail, Alex's row solid yellow, 2 picks ringed.
- `claim-big-bot-light`: big screen, 1920×1080, light, Color-blind. Hard bot [bot mark] (`#F1C40F`) is calling SET!, band in olive/gold with the mark in the name color, countdown at the start (15), 15 cards, 5 players, the bot's row solid yellow with its mark, the bot's three cards ringed at once (blue, orange and magenta).
- `claim-p8-dark`: player screen, portrait 375×667, dark, Classic, 8 players, 18 cards. Alex (teal `#1ABC9C`) is calling SET!, 3 picks ringed, one of them also carrying the green arrival outline (two other cards carry the outline alone), panel and SET! ring in teal, No Set disabled.
- `claim-l-light`: player screen, landscape 667×375, light, Classic, 8 players, 18 cards. Alex (green `#2ECC71`) is calling SET!, 1 pick ringed.
- `claim-c-dark`: player screen, computer 1024×640, dark, Color-blind, 8 players, 18 cards. Alex (cyan `#00BCD4`) is calling SET!, 2 picks ringed.
- `claim-colors-sheet`: 1440×5344, the rule: formula, ring sizes, the ring at the three card sizes in both themes with the arrival stack, and for each of the 8 player colors in dark and light side by side the band sample, the status panel with SET! ring, the pick ring on the six card colors, the ratios and the shade values.

Only the six boards and their title note are new. No existing board, component or token file was edited.
