# 206: The big screen's small-window layouts, and playing on them

Status: deployed
Kind: visual
Blocked by:
Priority: high
Feature: Page layout
Model:
Effort:
Changelog: The big screen now fits phones and tablets while playing, in portrait and landscape, with no page scroll.

## Request

Split from 205. Below 1280×720 the big screen takes a portrait or a landscape layout, picked by the viewport alone, in place of the two columns, so on a phone or a tablet nothing overlaps and the page never scrolls. This ticket builds the two layouts and the playing state on them: the layout steps, where each part sits, the compact Players scoreboard, room tile and deck line, the board with its smaller gap and claim border, the band's height by window (its empty box taking no room while waiting and once ended), and the settings button with its menu. The owner's sheet rows it fixes: "Big screen: playing, idle" and "Settings menu open: on the big screen, playing".

## Spec references

- SPEC 8. Big screen: opening paragraph; Small windows; Announcement band (the height bullet); Scoreboard; Playing
- SPEC Shared: 10. Cards and visual system > Component (Big screen grid: the 24px gap from 1280×720 up, the small-window gap from the design system)
- SPEC 8. Settings menu (Opening it: never moves the board, keeps the no-page-scroll rule); 8. Byline footer (the big screen has none, no page scroll)
- SPEC 11. Selection submission UX (the claim border on the big screen, unchanged in kind)
- Design system v22: Shared: Rules added in v22 (layout steps P1, P2, L1, L2, L3; portrait and landscape order; band heights; the band's empty box; board flow and card size formula; board gap by step; scoreboard rows; names on one line; settings button); Components > Claim border (the v22 rows and note); Components > Settings button (small windows); Screens > Settings button placement (Big screen, small windows); Screens > Big screen (Small windows, Small windows, the parts: Scoreboard, Room tile, Deck line; Small windows, Fit, playing with 18 cards)
- Boards: `small-big-claiming-p-dark` (layout, scoreboard, board and gap, claim border k1 w2; its band panel is 207's), `small-big-menu-l-dark` (landscape L1, idle band text, settings menu open), `small-big-noset-l-light` (landscape L1 layout and 80px band; its panel is 207's)

## Scope

- `app/views/games/show.html.erb` and the CSS in `app/assets/tailwind/application.css`: below 1280px wide or 720px tall, the small-window layout, portrait when the height is at least the width, landscape otherwise, CSS only (media queries and custom variants beside the `h-under-*` ones), never markup chosen per viewer, since `#board`, `#announcement`, `#room_tile` and the scoreboard are shared broadcast targets (SPEC §7). From 1280×720 up nothing changes
- Portrait: the Players scoreboard on top, the state area (`#board`), the band, a footer row with the room tile at the left and the settings button at the right. Landscape: the play area at the left (deck line, board, band), a right column with the room tile, the Players scoreboard and the settings button at its foot. The padding, gaps, footer height and right column width per step, as Shared: Rules added in v22 names them
- `games/_scoreboard` and the "Players" heading: the compact rows per step and height (portrait 2 columns of 4, filled column first; landscape one column), the Hide scores note and mark, claiming and Locked rows, names on one line with an ellipsis
- `games/_room_tile` (playing and ended): the compact tile, portrait footer and L1 sizes. While waiting its place holds the add-bot control: give that place its size in the layout, the control's compact look is 208's
- The deck line (count and `games/_deck_line` / `_deck_marker` for Deck levels): the compact row, right-aligned
- The board in `games/_board.html.erb` (playing): the 3-row column flow, the card size formula of Shared: Rules added in v22, the gap 8px on P1 and L1, 12px on P2, 16px on L2 and L3; the claim border's `--claim-k` / `--claim-w` for `[data-board-card]` following the gap (k1 w2, k2 w3, k2 w4), and the arrival outline's `--arrive-extent` matching, so the border stays inside half the gap
- `#announcement`: 144px from 500px tall, 112px from 420px to 499px, 80px under 420px on small windows; its box takes no room while waiting and once ended there (`games/_announcement` renders nothing then); the idle "Spot a Set? Hit SET! on your screen." at the compact size (16px P1, 15px L1). The panels' compact contents are 207's: here they only must not push the page into a scroll
- `layouts/_settings` big screen variant: 44×44 on P1, 56×56 on P2, 36×36 (radius 10, 18px icon) on L1, bottom right in the footer row or the right column's foot; the menu opens above it, right-aligned 12px from the window's right, 8px above the button, over the board, without moving it
- Must not touch: the wide layout's sizes and rules (every existing `spec/system/big_screen_fit` spec stays green), the player screen, the waiting hero and pills (208), the ended view (209), the band panels' contents (207)

## Acceptance criteria

- At 360×640, 375×667, 390×844, 640×800, 768×1024 (portrait) and 640×360, 667×375, 844×390, 1280×600, 1024×768 (landscape), playing with 8 players of 20-character names and 18 cards, dark and light: no page scroll, no part overlaps another, every scoreboard row shows, and every card is inside the board area above the band
- The layout follows the viewport alone: 667×375 is landscape, 375×667 portrait, a square window portrait, and 1280×720 and up keep the two columns and the 26rem rail
- The board gap is 8px at 375×667 and 667×375, 12px at 768×1024, 16px at 1280×600 and 24px at 1280×720; a claiming pick's border reaches less than half the gap (two neighbouring picks' borders never touch)
- Cards match the Fit table within 2px (for example 51×72 at 375×667, 52×73 at 667×375 with 12 cards, 56×78 at 844×390)
- The band is 144px at 375×667 and 390×844, 112px at a window 450px tall, 80px at 667×375 and 844×390, and the same height in every playing state on one window; while waiting and once ended on a small window `#announcement` takes no height
- A scoreboard name of 20 characters takes one line and ends in an ellipsis where it does not fit; no word breaks across lines anywhere on the screen
- The settings button sits at the bottom right at its step's size; opening the menu at 844×390 and 640×360 shows it whole, over the board, and no card moves
- The resize from a phone size to 1280×720 and back changes layout live with no reload

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a new `spec/system/big_screen_small/` folder (the "resizable window" shared context's `emulate_viewport` for sizes under 500px), one file per concern kept under 8 s: the layout choice and no page scroll across the windows above while playing; the board gap, card sizes and the claim border's reach; the band height by window and its collapse while waiting and ended; the settings button and the open menu. Then run `bin/screens` and look at the "Big screen: playing, idle" and "Settings menu open: on the big screen, playing" rows at the four phone viewports in `tmp/screens/index.html`.

## Out of scope

- The compact band panels (Claiming, No Set, Refused, Correct, Wrong / Time's up): 207
- The waiting hero, pills, Start game and the add-bot control's compact look: 208
- The ended view: 209
- Any change from 1280×720 up, and the player screen
- Windows under 360px on their shorter side

## Comments

Built: one unlayered CSS section at the end of `application.css` (range-syntax media queries, so HeightSteps never reads them; each step sets `--sw-*` numbers on `main[data-big-screen]`), plus data hooks in the views. The new specs are in `spec/system/big_screen_small/` and `spec/support/system/big_screen_small.rb`. `bin/screens` passes, 26 rows, and the playing and menu shots at the phone sizes look as on the boards.

Decided: the arrival outline on small windows sits against the card (3px, offset 0, `--arrive-extent: 3px`), as on the player screen, so it stays inside half of the 8px gap.
Decided: the settings button is 56×56 (radius 16, 26px icon) on L2 and L3, and the room tile takes the L1 sizes (64px tall, ROOM 10, code 22, address 11) in every landscape step; DESIGN v22 names only P1, P2 and L1.
Decided: 44px scoreboard rows (P2 from 900px tall, L3) use an 18px name on a 24px line and a 26px score, one step up from the 36px rows' 16 and 22.
Decided: until 207 the band's panel text may spill past the band's box on small windows, inside `main`, which never scrolls; clipping it hid the caller's name, and `bin/screens` checks it.
