Design return for tickets 214.

## New tokens

None. The top row uses existing roles only: the room code in `muted` `#7C8390` (dark) and `gray-500` `#6B7280` (light), the code in semibold with `letter-spacing: 0.08em`; the settings button's closed and open looks as built (closed transparent, icon in `muted` / `gray-500`; open the raised borderless fill, dark `gray-800` `#1F2937` with the icon in `gray-50` `#F9FAFB`, light `gray-200` `#E5E7EB` with the icon in `gray-900` `#111827`); the focus outline, 2px `blue-500` `#3B82F6` at 2px offset.

## New components

None. The Settings button and the settings menu (`SettingsMenu`, 304×290) are reused as built; only the button's player-screen sizes and place change (below).

## New or changed rules

- **Settings button placement, player screen** (replaces the three player-screen lines):
  - Portrait: top right, at the right end of the screen's first row under the color strip, 8px from the screen's right edge. On Waiting and Game over that row is the 52px name header: the dot and name at the left, then (Game over, and Waiting when scores show) the header score right after the name, then at the right end "Room CODE" and the button, 4px apart. While playing it is a 28px row of its own under the strip holding only "Room CODE" and the button at its right end; the scoreboard follows it. No footer.
  - Landscape: top right, at the top of the right-hand column, level with the left column's first row. Waiting: a 32px row at the top of the invite column (gap 10 to the invite), the button pulled 8px into the content padding. Playing: a 28px row at the top of the scores column (gap 8 to the scoreboard); the board and the SET! column are untouched. Game over: a 32px row at the top of the standings column (gap 6), the button pulled 8px into the padding; the left column's Room line goes. No footer.
  - Computer: top right. Waiting and Game over: at the right end of the 64px name header, its right padding 32px (left 40px), so the icon lines up with the 40px content edge. Playing: a 32px row across the top under the strip (padding 0 16px 0 24px), "Room CODE" and the button at its right end; the main area's top padding drops from 24px to 12px. No footer.
- **Settings button, player-screen size** (replaces the player-screen size line): 40×28 with a 16px icon in portrait and landscape; 40×32 with an 18px icon on computer in every state (playing included, which was 40×28). Radius 8, no border.
- **Settings menu, Placement** (replaces the Placement line for the player screen): opens below the settings button, 8px under its bottom edge, its right edge aligned with the button's right edge. Portrait playing: top 42px, from 42 to 332px, over the scoreboard and the top of the board; SET! and No Set stay visible below it. Portrait Waiting and Game over: top 56px. Landscape: top 50px playing, 56px on Waiting and Game over, so it ends by 346px. Computer: top 46px playing, 62px on Waiting and Game over. The big screen's placement is unchanged (ticket 215 holds it).
- **Shared rules, "Room CODE"** (replaces each rule naming the "Room CODE" footer): the room code shows as "Room CODE" in the screen's top row, right-aligned just before the settings button: 12px in portrait and landscape Waiting and Game over, 11px in the landscape scores column, 13px on computer; "Room" in regular weight, the code semibold with 0.08em letter spacing, in `muted` (dark) or `gray-500` (light). The player screen has no footer. Rules that measured space "above the Room CODE footer" (the deck line in landscape and on computer) now measure to the bottom padding: landscape's deck line sits at the foot of the scores column, computer's under the board.
- **Header score on Waiting and Game over** (new): where the name header carries the player's score, it sits right after the name (name `flex: 0 1 auto`, ellipsis), and the room code takes the header's right end with `margin-left: auto`. The name truncates before the code or the button shrinks.

## Decisions the spec does not cover

None.

## Open questions

- SPEC's line on the settings menu says "on the portrait player screen it covers SET! until it is closed". With the button at the top right the menu opens at 42 to 332px, over the scoreboard and the top two card rows, and SET! (503 to 607px) stays visible and tappable beside it. The SPEC line needs correcting to say the menu covers the scoreboard and the top of the board, and SPEC should say what a tap on SET! does while the menu is open: close the menu only (the outside-tap rule as for any other tap outside it), or close it and call SET!. Recommended: close the menu only, as for every other outside tap, so no claim starts by accident.

## Artboards added or changed

All added in a new row 25, "Player screen top row (ticket 214)", at y 70714 on https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM (version 1797104854-b3fe). No existing board changed.

- `top-wait-p8-dark.dc.html`, 375×667, dark: Waiting, host, Hide scores, 8 players with 3 bots, not voted, Room full; menu closed; the settings button keyboard-focused (the 2px `blue-500` outline at 2px offset, ending 4px from the screen edge). Fit: before 6 strip + 52 header + 581 body + 28 footer = 667; after 6 + 52 (room code and button inside it) + 609 body = 667. The body gains 28px, all to the roster.
- `top-wait-l7-light.dc.html`, 667×375, light: Waiting, host, Hide scores and Deck levels, 7 players with 2 bots, voted; menu closed. Fit: content 375 − 6 − 24 = 345. Right column before: invite 313 + 4 + footer 28; after: row 32 + 10 + invite 303 (its contents need about 202). Left column unchanged.
- `top-wait-c8-dark.dc.html`, 1024×640, dark: Waiting, host, Hide scores, 8 players with 3 bots, Show QR kept; menu open (button raised `gray-800`, icon `gray-50`, `aria-expanded` true; menu at top 62, right 32). Fit: before 6 + 64 header + 538 body + 32 footer; after 6 + 64 + 570 body. The body gains 32px.
- `top-play-p8-dark.dc.html`, 375×667, dark: playing, idle, 8 players, 18 cards, Deck levels at beginning; menu open (top 42, right 8, 304×290). Fit: 6 strip + 28 row + 84 scoreboard + 285 board + 24 deck line + 64 spacer + 176 SET!/No Set = 667. This is the same total as before: the footer's 28px moved to the top, and the board, SET! and No Set are the same size. The menu ends at 332 and SET! starts at 503, so the menu no longer reaches SET! (see Open questions).
- `top-play-l-light.dc.html`, 667×375, light: playing, idle, 8 players, 18 cards, Hide scores and Deck levels at end; menu closed. Fit: scores column 375 − 6 − 16 = 353; row 28 + 8 + scoreboard 245 (8 × 28 + 7 × 3) + 8 + note 14 + 8 + deck line 16 = 327, 26 spare (before 323, 30 spare). "Room K7QF3M" at 11px (about 80px) + 4 + 40 = 124 of the column's 132. The board (6 × 55 + 5 × 5 = 355 by 241) and the SET! column (296 of 353) are unchanged.
- `top-play-c-dark.dc.html`, 1024×640, dark: playing, idle, 8 players, 18 cards, Hide scores and Deck levels at middle; menu closed. Fit: 6 + row 32 + padding 12 + content 566 + padding 24 = 640. Side column: scoreboard panel 274 + 14 + SET! group 274 = 562 of 566, 4 spare; the "Scores hidden" note rises 10px into the 12px top padding. Board column: 566 − 8 − 28 deck line = 530 for the board, which needs 468 (3 × 148 + 2 × 12; 106×148 cards, width-bound, unchanged); before it had 514. With the row only over the side column, the side column would have 546 for its 562, which is why the row spans the screen here.
- `top-over-p-dark.dc.html`, 375×667, dark: Game over, 8 players, 2nd, before voting; menu closed; score 7 right after "Ada". Fit: before 6 + 52 + body 581 with 5px spare; after 6 + 52 + body 609, 33px spare. The row costs nothing: it is the header.
- `top-over-l-light.dc.html`, 667×375, light: Game over, 8 players, 2nd, voted; menu open (button raised `gray-200`, icon `gray-900`; menu at top 56, right 8, ending at 346). Fit: content 345. Standings column: row 32 + 6 + standings 300 (8 × 34 + 7 × 4) = 338, 7 spare (before the 300 centred in 345). Left column: the Room line (28 + 2) goes, 30px freed above Ready and the link.
- `top-over-c-dark.dc.html`, 1024×640, dark: Game over, 8 players, 2nd, before voting; menu closed; score 7 right after "Ada". Fit: before 6 + 64 + body 538 + 32 footer; after 6 + 64 + body 570.

1280×800 Waiting (`roster-wait-c8-tall-light`, no board drawn): the same as 1024×640. It has the same 64px header with 40px padding and the same 32px footer with the button 40px from the right. So "Room CODE" and the 40×32 button go to the header's right end (right padding 32), header score 0 moves right after the name, and the footer's 32px goes to the body, giving the QR above the room code 32px more.
