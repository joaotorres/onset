Design return for tickets 212, 213, 216, 217, 218.

## New tokens

None. Every color is already in the palette: the level control's dark hover fill is `gray-700` `#374151` and its hover border `gray-600` `#4B5563`, both Tailwind defaults already used for borders and empty meter bars.

## New components

None. The roster number is a new part of the existing roster row, and the level control's Roster variant is restyled (see rules below).

## New or changed rules

- **Waiting roster, one numbered row per player (212), every layout.** Replaces the two-column grid. Each row reads number, dot, name, "you" / bot mark, then at the row's right end the ✓ (a person who voted) or, on the host's screen, the level control and remove control (a bot). Row heights and the gaps between a row's parts are unchanged (portrait 28px rows, 4px gaps, 6px between rows; landscape 26px, 4px, 4px; computer 36px, 8px, 8px).
  - Number: join order 1..n, bots included, right-aligned tabular numerals in secondary text (`gray-400` dark, `gray-600` light), weight 500, in a fixed column so names line up. Sizes: portrait 14px in a 16px column; landscape 13px in 14px; computer 16px in 18px.
  - The list is `flex: 0 1 auto; min-height: 0; overflow-y: auto`: it takes what the fixed parts leave and scrolls inside itself, never the page. Its scroll box has 4px top/bottom and 8px side padding offset by a matching negative margin, so focus outlines on its controls are not clipped. No fade or extra cue: the last visible row is cut part way, which shows there is more.
  - Computer: the list is capped at 456px wide inside the roster panel, so the ✓ and the controls stay near the name on wide windows.
  - What shows without scrolling, 8 players: portrait about 5 rows (one option line), landscape about 4.5 rows, computer 1024×640 about 5 rows, computer 720 tall about 7 rows, computer 800 tall all 8.
- **QR on screen, computer (213).** At 1024px wide and up, on a window at least **720px tall**, the invite shows the QR above the room code and there is no Show QR button; Copy link spans the invite's width. Below 720px tall (1024×640 included) the invite keeps Copy link and Show QR side by side, as built. Phones and landscape keep Show QR.
  - QR: 176px square of modules on a white tile with 12px padding (200px tile), radius 12, centred, 22px above the code (the invite's existing gap). In light the tile keeps the 1px `gray-200` inset edge; in dark it is the white tile on the `gray-900` panel. The tile is `role="img"` with the name "QR code to join room K7QF3M".
  - Fit at 720 tall: the invite panel's inner height is 496px; QR tile, code and its line, Copy link and the big screen link take 435px.
- **Waiting header without a score in a Hide scores room (216).** The header is the dot and the name only; no slot is reserved. Rooms without Hide scores keep the 0 (portrait 24px, landscape 22px, computer 28px). The "Scores are hidden until the game ends" line under "You're in" keeps its eye-off mark, unchanged. This replaces the Hidden score row "Waiting header, portrait" (and its landscape and computer sizes) for the Waiting screen.
- **A bot's roster row has no ✓ on the player screen (217).** A person's row keeps the ✓ once voted. Bot row: number, dot, name, bot mark, then on the host's screen the level control and the remove control. A non-host's bot row ends at the bot mark.
- **Level control, Roster variant, reads as a button (217).** Replaces v21's square box with no fill at rest:
  - Box: the secondary button's raised fill and border at rest (dark `gray-800` fill, `gray-700` border; light `gray-100` fill, `gray-300` border). It holds the level meter, as v21, and after it a cycle arrow (two strokes of a circular arrow, stroke 2.5) in secondary text, so it reads as "tap to change" and never as the bare deck level marker stair (hollow, unfilled steps with no box).
  - Sizes: portrait and landscape 40×24, radius 6, 16px meter, 12px arrow, 4px side padding, 2px between meter and arrow. Computer 52×32, radius 8, 20px meter, 14px arrow, 6px side padding.
  - Same width at every level, as v21. Meter colors as v21 (filled bars body text, empty `gray-600` dark / `gray-400` light).
  - Hover (computer): fill `gray-700` dark / `gray-200` light, border `gray-600` dark, filled bars and arrow primary text; empty bars unchanged.
  - Focus: the 2px `blue-500` outline at 2px offset, the rest as at rest.
  - Place: the row's right end (`margin-left: auto`), the remove control after it with its existing negative margins.
  - Accessible name and `id` unchanged; the meter and arrow are `aria-hidden="true"`.
- **Add-bot buttons as a secondary action (218).** The buttons size to their content instead of sharing the row (`flex: none`), the label column unchanged, "Room full" unchanged under it.
  - Portrait and landscape: 32px tall, padding 0 10px, radius 8, 13px weight 600, 12px plus, 4px gap inside, 6px between buttons. The row is 32px tall (was 44px portrait, 40px landscape).
  - Computer: 36px tall, padding 0 12px, radius 10, 15px weight 600, 14px plus, 5px gap inside, 8px between buttons. The row is 36px tall (was 48px).
  - Never under 24×24. Colors unchanged: enabled raised bordered, disabled `gray-800` with `gray-500` text dark, `gray-200` with `gray-600` text light.

## Decisions the spec does not cover

- QR threshold height: 720px window height, at 1024px wide and up. Chosen because the invite needs 435px for the QR stack and 720 leaves 61px spare, while 640 (the short computer board) cannot fit it with a QR of at least 160px.
- QR size: 176px of modules on a 200px white tile at every height from 720 up; it does not grow on taller windows.
- Where the QR shows, Copy link is the only button and spans the invite's width.

## Open questions

None

## Artboards added or changed

- Added `roster-wait-p8-dark.dc.html`: player screen Waiting, portrait 375×667, dark, host, Hide scores, 8 players with 3 bots, not voted (I'm ready), numbered rows scrolling inside the roster, header with no score, bot rows without ✓ and with the level control and remove control, add-bot buttons disabled with "Room full".
- Added `roster-wait-l7-light.dc.html`: player screen Waiting, landscape 667×375, light, host, Hide scores and Deck levels (both lines), 7 players with 2 bots, voted ("Ready ✓ · waiting for 2 more"), header with no score, add-bot buttons enabled, Medium bot's level control focused.
- Added `roster-wait-c8-dark.dc.html`: player screen Waiting, computer 1024×640, dark, host, Hide scores, 8 players with 3 bots, I'm ready, header with no score, Easy bot's level control hovered and Medium bot's focused, add-bot disabled with "Room full", Show QR kept (below 720 tall).
- Added `roster-wait-c8-tall-light.dc.html`: player screen Waiting, computer 1280×800, light, host, no option, 8 players with 3 bots, I'm ready, header score 0, QR on its white tile above the room code, no Show QR, add-bot disabled with "Room full".
- Added `roster-wait-p4-guest-light.dc.html`: player screen Waiting, portrait 375×667, light, not the host, no option, 4 players with 1 bot, viewer voted ("Ready ✓ · waiting for 1 more"), header score 0, the bot row with its mark, no ✓ and no controls, no add-bot row.
- Changed: none.
