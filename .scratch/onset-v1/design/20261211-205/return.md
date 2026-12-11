Design return for tickets 205.

## New tokens

- Band height by window height, small windows only (below 1280 wide or 720 tall): 144px (9rem, as built) at 500px tall and up, 112px from 420 to 499px, 80px under 420px. The QR floor of 160px is unchanged.
- Board gap by layout step: 8px on phones (portrait P1, landscape L1), 12px on portrait P2 and tablets, 16px on landscape L2 and L3, 24px from 1280×720 up (as built).
- Claim border by gap, `0 0 0 {k}px <page>, 0 0 0 {k+w}px <border>`: gap 8 is k1 w2 (reaches 3px), gap 12 is k2 w3 (5px), gap 16 is k2 w4 (6px), gap 24 is k3 w6 (9px, as built). The border always stays inside half the gap, so neighbouring cards never touch and the board never moves.
- Layout steps:
  - Portrait (narrower than tall, or square): P1 under 600px wide (12px page padding, 8 to 12px gaps, 44px footer, 44×44 settings button, radius 12, 20px icon); P2 at 600px wide and up (24px padding, 16px gaps, 56px footer, 56×56 settings button).
  - Landscape (wider than tall): L1 under 420px tall (12px padding, 224px right column); L2 420 to 719px tall (20px padding, 288px right column); L3 720px tall and up while under 1280 wide (24px padding, 320px right column).
- Scoreboard row height in portrait: 28px under 780px tall (2px gap), 36px at 780 and up (4px gap), 44px on P2 at 900 and up. In landscape: 24px on L1 (22px under 370px tall, 2px gap), 36px on L2, 44px on L3.

## New components

- Small-window scoreboard, portrait: "PLAYERS" 11px .1em secondary on a 20px line, the "Scores hidden" note (12px, 14px eye-off mark) at its right in a Hide scores room; 8 rows in 2 columns filled column first, 4 rows each. Row: radius 8, padding 0 8, gap 6, dot 10, name 14px/18 semibold (16px at 36px rows) with ellipsis, bot mark 14, Locked tag 10px uppercase in the theme's Locked colors, score 18px display bold (22px at 36px rows), hidden-score mark 16. Claiming row solid `yellow-400` with `gray-950` text; a locked row in muted text, dot at 45% opacity (`small-big-claiming-p-dark`).
- Small-window scoreboard, landscape L1: one column of 8 rows of 24px in the right column, "PLAYERS" 10px with the note at 11px/12px mark; name 13px/16, score 16px display, hidden mark 14, dot 10.
- Compact room tile: portrait footer, 44px tall, panel radius 12, padding 4 12, "ROOM" 11px label and code 20px display on one line, address 12px under. L1: 64px tall, padding 9 12, "ROOM" 10px plus code 22px on one line, address 11px.
- Compact add-bot control: portrait footer row while waiting, in the room tile's place: a 72px label column ("Add a bot" 14px semibold, the disabled reason 12px secondary under it) and the three level buttons, 36px tall, radius 10, gap 6, 13px semibold with a 12px "+". L1: a 64px tile at the top of the right column, "ADD A BOT" 10px label then three buttons 30px tall, radius 8, 12px with an 11px "+". Same Raised style, disabled style and accessible names as built.
- Phone player pill (waiting roster): 24px tall, radius 8, panel fill (light: white with 1px `gray-200` inset), 2 per row with 4px row and 6px column gaps; dot 8, gap 5, name 13px/18 semibold with ellipsis, bot mark 13, ✓ 13px; on a bot, the 24×24 level meter (built player-screen level control, dark: filled `gray-300`, unfilled `gray-600`, `gray-700` border) and the 24×24 remove control with a 14px X.
- Compact waiting hero: QR tile 168 (QR 160, 4px white padding, radius 12; light adds the 1px `gray-200` inset), "Join from this computer →" 12px semibold link under it on one line; beside it the scan line 13 to 14px, the code 26 to 30px display .08em, the rules line 12px and the room's option lines 12px/15 semibold with a 14px mark (eye-off for Hide scores, the deck marker for Deck levels). Start row 36px: Start game 17px display on `green-700`, radius 10; "N of 8 ready" 14px with N in 17px display.
- Compact announcement band: P1 radius 16, padding 0 16, ring 80, seconds 28px, gap 14, headline 22px display bold line 1.1, subline 13px; L1 radius 12, padding 0 12, ring 56, seconds 20px, gap 12, headline 17px display bold on at most 2 lines, subline 12px/16. The headline name is an inline-block with max-width 100% and ellipsis, so it takes at most line 1 and the verb phrase goes to line 2. No Set count: L1 at the right ("3" 22px display bold, "/8" muted, "agreed" 12px under); portrait as a text line under the subline. Empty band: the empty-band text centered in muted, 15px L1, 16px P1.
- Compact deck line: right aligned, 24px row (20px on L1), 13px secondary (12px L1), number or level word 18px display bold (16px L1); the deck marker 5px bars 3px apart, 6/9/12px tall, 1.5px edge, 8px from the words.
- Compact ended view: "GAME OVER" 12px/16 .3em; headline at `min(32px, (100vw - 24px) / 18)` (19.5px at 375 wide), weight 800, line 1.05, name on its own line with ellipsis, then "wins"; podium 3 columns 2-1-3 with 8px gaps, bars 96/72/56px (radius 16 16 0 0, player color at 85%, rank 22px white), ★ 18px `yellow-700`/`yellow-400` over first, name 16px bold with ellipsis, "N pts" 13px; Play again 44px full width; "Back to the main screen" 15px on a 24px box, 4px under.
- Small-window settings button and menu: the button at the bottom right of the window (end of the portrait footer row; bottom of the landscape right column), open state `gray-800` fill with white icon and `aria-expanded="true"`. The menu (built SettingsMenu, 304 wide, max-width 100% minus 24px) opens above the button, right aligned at right 12px and 8px above the button (portrait bottom 64px, L1 bottom 56px), overlaying the board without moving it. At 844×390 its top sits at 44px; at 640×360 at 14px, fully inside the window.

## New or changed rules

- The viewport alone picks the layout: below 1280 wide or 720 tall, portrait when height ≥ width, else landscape. No page scroll in any state; every part of the wide layout stays in every state.
- Portrait order, top to bottom: Players scoreboard, the state area (deck line and board, or waiting hero, or ended view), the band, the footer row (room tile or add-bot control at the left, settings button at the right).
- Landscape: play area at the left (deck line, board, band), right column with the room tile (playing, ended) or the add-bot tile (waiting), then Players, then the settings button at the bottom right.
- Card grid on every small window keeps the wide layout's flow, 3 rows filled into columns, centered in the space between the deck line and the band. Card width = min((area width − (cols − 1) × gap) / cols, ((area height − 2 × gap) / 3) / 1.4), height = width × 1.4, cols = ceil(cards / 3) (6 for 18, 7 for 21).
- Per-window fit, playing (18 cards, 6 columns), band height in brackets:
  - 360×640, P1 [144]: fixed 422 (padding 24, scoreboard 142, deck 24 + 8, band 144, footer 44, gaps 36), board area 218, card 48×67, grid 328 wide of 336.
  - 375×667, P1 [144]: board area 245, card 51×72 (width-limited, 346 of 351).
  - 390×844, P1 rows 36 [144]: fixed 460, board area 384, card 54×76 (width-limited).
  - 640×800, P2 rows 36 [144]: fixed 512, board area 288, card 63×88.
  - 768×1024, P2 rows 44 [144]: fixed 544, board area 480, card 108×152 at gap 12.
  - 640×360, L1 rows 22 [80]: play area 380 × 222, card 48×68; right column 326 of 336.
  - 667×375, L1 [80]: play area 407 × 237, card 52×73; right column 342 of 351.
  - 844×390, L1 [80]: play area 584 × 252, card 56×78; right column 342 of 366.
  - 1280×600, L2 rows 36 [144]: play area 932 × 368, card 80×112 at gap 16; right column 504 of 560.
  - 1024×768, L3 rows 44 [144]: play area 632 × 524, card 92×129 (width-limited) at gap 16; right column 576 of 720.
- Band states not drawn, all at the band height above:
  - Idle: the empty-band text centered, muted, no panel.
  - Refused: the No Set panel's tint and ring with the block countdown; "Alex says there's a Set" in the compact headline (2 lines, name ellipsized), "No Set is back when the ring runs out" as subline. P1 needs 48 + 4 + 36 = 88 of 144; L1 37 + 2 + 16 = 55 of 80.
  - Correct: green panel, "Alex found a Set", "+1" at the right in the No Set count's place; one line on P1, 2 on L1 with the name ellipsized.
  - Wrong / Time's up: red panel, "Alex · Wrong!" or "Alex · Time's up!" headline, reason as subline ("Not a Set · locked out for 3 seconds", "2 cards picked, not 3"), "−1" at the right. L1 subline is one line with ellipsis: "Not a Set · locked out for 15 seconds" is about 240px at 12px against about 260px free at 667 wide, so it fits at 640 wide too (233px free; ellipsis only on the longest text).
- Waiting fit (the band box collapsed, Open question 1, option 1):
  - Portrait P1: scoreboard 142 + 12 + hero 188 + 8 + rules 32 + 8 + pills 108 + 8 + start 36 + 12 + footer 44 = 598 at 375×667 (45 spare); 360×640 fits with about 3 spare (text column 148 wide, option lines about 170 of 188 each on 2 lines); 390×844 rows 36: 636 of 820.
  - P2: 640×800 688 of 752; 768×1024 720 of 976.
  - L1: hero 188 + 8 + pills 108 + 8 + start 36 = 348 of 351 at 667×375 and of 366 at 844×390; at 640×360 (under 370 tall) gaps 4, start 32, pill gap 3: 333 of 336.
  - L2 1280×600: 458 of 560. L3 1024×768: 490 of 720.
- Waiting with 0 bots: plain pills, nothing else changes. With 2 bots: the 2 bot pills carry the meter and remove control (48px); at 375 wide a pill is 172px, leaving about 65px for the name, so "Medium bot 2" shows "Medium b…" while the bot mark and the meter still say it is a bot and its level. Remove and meter keep their 24×24 hit areas. On P2, L2 and L3 the pill is wide enough for the level word (built player-screen roster control) in place of the meter.
- Start game disabled: the button in the disabled style (dark `gray-800` with `gray-500` text, light `gray-200` with `gray-600` text), the reason in place of "N of 8 ready" on the same 36px row, 14px secondary: "Need at least 2 players" or "Need a person to play". Button about 120 + 12 + reason about 150 = 282 of 351 at 375 wide, of 407 on L1.
- Ended in landscape: the ended view in the play area, the room tile and the scoreboard (score order) in the right column. L1 headline `min(32px, play width / 18)` (22px at 667), 2 lines 46; podium bars 64/48/36, ★ 16, name 14px/18, pts 12px/16; Play again 40; link 24. Total 272 of 351 at 667×375, 336 at 640×360 and 366 at 844×390. L2 and L3 use the portrait P2 sizes, 1280×600 382 of 560, 1024×768 382 of 720.
- Ended in portrait: 321 of 433 at 375×667, 297 of 406 at 360×640.
- Settings menu: opens above its button, right aligned 8px above it, overlays and never moves the board; at the smallest landscape (640×360) its top stays 14px inside the window.
- The QR tile never drops below 168px (QR 160); the join link stays on one line at 12px (≤ 168 / 13.8 = 12.17).
- Every name truncates with an ellipsis, never breaks mid-word: scoreboard rows, pills, the band headline (line 1 only), the ended headline and the podium.

## Decisions the spec does not cover

- The board keeps the wide layout's 3-row flow on every small window, tall phones included; portrait phones keep spare height above and below the board, which stays centered. One rule for the code, and the claim border stays tied to the gap.
- On phones (P1, L1) a bot's level shows as the 24×24 meter on the pill, not the word; on wider steps it shows the level word, as the built player-screen roster control does.
- The settings button sits bottom right in every small layout: at the end of the portrait footer row, at the bottom of the landscape right column. The menu opens above it and overlays the board.
- In portrait the No Set count ("3/8 agreed") is a text line under the subline, since the band has no room at its right beside a 2-line headline at 351px.
- Portrait puts the scoreboard at the top and the room tile in the footer, so the board and band sit between them; in waiting the add-bot control takes the room tile's place in the footer (the QR, code and address are already in the hero).
- The claiming pick's yellow border is k1 w2 at the 8px phone gap.

## Open questions

**The band's box while waiting and at the end of a game.** As built, the band is an empty box in waiting and ended, and Small windows keeps every part. With the box kept, waiting does not fit without scroll on most phones: at 375×667 portrait it needs 754 of 643 (111 over), in landscape L1 at every phone size (88 over at 667×375), at 640×800 (48 over) and at 1280×600 (50 over). The ended view at 375×667 portrait is 44 over, 9 over at 667×375. 390×844, 768×1024 and 1024×768 fit with it.

**1.** On small windows the band's box shows while playing only; in waiting and ended its height goes to the hero, the roster and the podium, since it holds nothing there (recommended). Players see the same screens as drawn: nothing empty, nothing cramped.

**2.** Keep the box wherever it fits (portrait 780px tall and up, landscape 720px tall and up) and drop it only below that. The tall windows show an empty strip under the hero and podium, as the wide layout does; phones look as in option 1.

## Artboards added or changed

- `small-big-waiting-p-dark.dc.html` (added): big screen, portrait, dark, 375×667, waiting, host view, 8 players with 3 bots, Hide scores and Deck levels on (both option lines, hidden marks, "Scores hidden" note), add-bot disabled with "Room full", 5 of 8 ready, band box collapsed (option 1).
- `small-big-waiting-l-light.dc.html` (added): big screen, landscape L1, light, 667×375, waiting, 8 players with 2 bots, Hide scores on, add-bot enabled, Start game enabled, 6 of 8 ready, band box collapsed (option 1).
- `small-big-claiming-p-dark.dc.html` (added): big screen, portrait, dark, 390×844, playing, claiming: 18 cards at 54×76, one pick in the yellow k1 w2 border, caller "Alexandria Pemberton" in `#E91E63` shades with the name ellipsized, countdown 11, the caller's row solid yellow, one row Locked, room tile footer, "45 cards left in the deck".
- `small-big-noset-l-light.dc.html` (added): big screen, landscape L1, light, 667×375, playing, No Set call, 80px band, ring at 9, "Bartholomew Nakamura called No Set", "Agree on your screen, or find one first", 3/8 agreed, "Deck: middle" with 2 of 3 marker bars filled, 12 cards at 52×73.
- `small-big-ended-p-light.dc.html` (added): big screen, portrait, light, 375×667, ended: "MAXIMILIANO WOLFGANG wins", podium 2-1-3 with the winner's name ellipsized, Play again, Back to the main screen, scoreboard in score order, room tile footer, band box collapsed (option 1).
- `small-big-menu-l-dark.dc.html` (added): big screen, landscape L1, dark, 844×390, playing, idle, 18 cards at 56×78, Hide scores on, the empty-band text, settings button open and the settings menu above it (Theme Dark, Card colors Classic) overlaying the board.
- No existing board changed.
