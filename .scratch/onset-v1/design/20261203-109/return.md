Design return for tickets 109.

## New tokens

None. The hidden-score mark and the "Scores hidden" note take the text color of the row or screen they sit on, the checkbox uses the field border at rest (`gray-500`), `blue-600` and the focus outline (`blue-500`), all existing.

## New components

**Hidden score (the placeholder).** The eye-off mark (an eye with a slash, drawn from the same 24px stroke set as the bot mark and the settings gear), 2.5px stroke on the 24px grid, round caps and joins, one mark at every size. It stands in for the number in the same slot: its box is the number's line box, a square of the number's font size, so no row, chip or panel changes height when the room ends; the name (which truncates) absorbs the few pixels of width a one-digit score had. Drawn in `currentColor`, the row's own text color, so it holds exactly the contrast that row's text has, and it is held to the 4.5:1 text bar on every fill, though it is a graphic: it stands in for text, so the stricter bar. Accessible name, not drawn: "Score hidden" (`role="img"`, the same fixed string on every use, never a number). Not an animation, not a dash, not a zero: a slashed eye reads as "hidden", where a dash or dots read as zero or as loading.

Sizes, where each is used:

| Place | Mark | Stands in for |
|---|---|---|
| Big screen rail, 1920 | 40px | the 48px score |
| Big screen rail, 1280 | 30px | the 36px score |
| Player screen portrait chip | 16px | the 15px score |
| Player screen landscape row | 16px | the 15px score |
| Player screen computer row | 18px | the 17px score |
| Waiting header, portrait | 24px | the 24px score (landscape 22px, computer 28px follow the header's number) |

Contrast of the mark on each fill (the callout on `hide-big-correct-dark` shows every cell). Dark: big rail plain (white on `gray-950`) 20.13:1, header (`gray-50` on `gray-950`) 19.27:1, plain chip or row (`gray-50` on `gray-900`) 16.98:1, own (`gray-50` on `gray-800`) 14.05:1, claiming (`gray-950` on `yellow-400`) 13.15:1, locked plain `muted` on `gray-900` 4.65:1 (on the rail's `gray-950` 5.28:1), locked own `gray-400` on `gray-800` 5.77:1. Light: big rail plain and header (`gray-900` on `gray-50`) 16.98:1, plain chip or row (on white) 17.74:1, own (on `gray-100`) 16.12:1, claiming 13.15:1, locked plain `gray-500` on white 4.84:1 (on the rail's `gray-50` 4.63:1), locked own `gray-600` on `gray-100` 6.88:1. All at or above 4.5:1; the claiming row is the same in both themes.

**Scores hidden note.** The same mark (12 to 18px) and the words "Scores hidden" (the spec's wording), sentence case, secondary text (dark `gray-400`, 7.93:1 on `gray-950`, 6.99:1 on `gray-900`; light `gray-600`, 7.23:1 on `gray-50`, 7.56:1 on white). It takes no height anywhere, so it never moves SET!, the pill slot or the board:
- Big screen rail: on the "Players" heading's own 28px line, right-aligned over the score column, 18px at 1920 and 16px at 1280.
- Player screen portrait: 11px on a 14px line, centered, out of flow, 4px below the top of the board's box. With 8 players and 18 cards the 54×76 cards sit 23.5px below the scoreboard, so the note fits above them and no card moves.
- Landscape: 11px, directly under the 8 rows in the scores column, before the deck line (30px spare in that column).
- Computer: 12px on a 20px line, straddling the scoreboard panel's top border from 14px in, like a fieldset legend, its background the page above the border and the panel below it; the panel keeps its size, so the status panel, SET! and the pill do not move.
- Not on the Waiting screens (they have no scoreboard; they carry the line below).

**Hide scores line.** "Scores are hidden until the game ends" with the same mark beside it. Big screen waiting hero: 16px on a 22px line, semibold, primary text, with an 18px mark, last line of the text column beside the QR, under the rules line. Player Waiting, portrait: 13px on an 18px line, weight 500, body text (`gray-300` dark), a 14px mark, tucked 4px under "You're in" as a subtitle of the title, so it is not a separate flex child. Landscape and computer Waiting, derived: the same subtitle at 12px and 16px.

**Hide scores checkbox.** "Hide scores until the end", unchecked by default, a native checkbox in the Start a game form: a 44px row (the whole row is the target), a 24px box, 6px radius, 2px edge, 12px from the box to the 16px label (weight 500, primary text), 4px inset on both sides so the box lines up under the toggle's rounded edge. In the form, between the toggle and Start a game, 14px gaps on desktop and 10px on the phone as the form's. Looks, light and dark (callout on `hide-landing-d-dark`):
- Unchecked: edge `gray-500` on the input fill (dark `gray-950`, white in light). Dark edge 3.67:1 on the `gray-900` card and 4.16:1 on its own fill (4.16:1 on the phone page `gray-950`, 3.67:1 on its `gray-900` fill); light 4.84:1 on white and on the card (4.63:1 on the `gray-50` phone page). Label 16.98:1 dark, 17.74:1 light.
- Checked: `blue-600` fill and edge with a white check (16px, 3.5px stroke): the box edge 3.43:1 on the dark card (3.90:1 on the dark phone page), 5.17:1 on white (4.95:1 on the light phone page); the white check on it 5.17:1.
- Keyboard focus: the focus outline, `blue-500` 2px, offset 2px, around the box: 4.82:1 on the dark card (5.47:1 on the page), 3.68:1 on white (3.52:1 on the `gray-50` page). Checked takes the same ring.

## New or changed rules

- In a Hide scores room every points number is replaced by the hidden-score mark in the same slot: big screen rail rows (waiting and playing), the player screen's chips and rows, the Waiting header. Rows and panels keep their heights.
- Hidden-score rows keep the existing fills: own entry surface tint, claiming row solid `yellow-400` with `gray-950` text, locked entry in muted text (secondary on the own entry) with the dot at 45% and the red Locked tag unchanged. The mark takes each row's text color.
- Scoreboards run in join order while scores are hidden (all boards drawn in join order).
- The "Scores hidden" note goes where it takes no height: on the heading line (big screen), in the board's free band (portrait), under the rows (landscape), on the panel's top border (computer). Never a new row inside the scoreboard.
- The Correct panel and the found-set banner lose "+1" and nothing replaces it: their box, cards, dot and text keep their size and place, the text left-aligned, as the Wrong panel already leaves its space when there is no "−1" to show. The found-set banner covers the scoreboard (and so its note) in portrait for its 3 seconds, as before.
- Big screen waiting hero at 1280×800 and shorter windows, in a room with an option line: the hero's text lines after the code (the rules line and each option line) take 16px on a 22px line, instead of 20px on 28px for the rules line alone. The hero's height, the room code (80px), the QR (176px), the pills (24px text rooms of up to 6, 20px with 8) and Start game (80px) are unchanged. At 1920×1080 the lines keep their 24px sizes (not drawn).
- Landing: the checkbox sits between the toggle and Start a game in the Start a game form, in the same order on the phone (join form, divider, toggle, checkbox, Start a game).
- The two boards that predate v7 and v9 for the code field's border and the locked entry follow this file: the code field's border at rest is `gray-500` and a locked entry is muted text, never opacity.

## Decisions the spec does not cover

- **The placeholder's form: the eye-off mark.** Instead of a dash (reads as zero or empty), dots (read as loading), "?" (reads as an error) or a lock (collides with the Locked tag). It is one mark at all six sizes and inherits its row's text color, so no new contrast case exists.
- **The note carries the mark too, and the mark is the placeholder's legend:** the eye on a row and the eye beside "Scores hidden" are the same symbol, so the placeholder never looks broken.
- **What takes the "+1"'s space: nothing.** Alternatives: a check mark in its place (a new sign the spec does not give), a larger "found a Set" (the panel's type would depend on the option), centering the content (a different alignment in a Hide room). The Wrong and Time's up panels already leave the "−1"'s space empty for a player with nothing to lose, so the three panels now agree.
- **Hero line at 1280×800: a smaller rules line, not a smaller room code or a one-line note.** The line goes in the text column beside the QR (the column is 220px against the QR column's 240px, so one line costs no height: the hero keeps its 514 of 552px and the 38px slack for the pills). The cost: the rules line steps from 20px to 16px in a room with an option line. It is what lets ticket 110's second line fit as well (Open questions). The room code and the QR are untouched.
- **Player Waiting, portrait: the line is a subtitle of "You're in"** (not above the invite, not in the header): the header is one line tall and the invite and the "I'm ready" slot are fixed.
- **Header on Waiting: the mark replaces the "0".** The header's name and dot are unchanged.
- **Computer note on the panel's top border:** the panel and the column below it have 24px of slack, but any row added inside the panel would push the status panel and SET! down; the legend placement adds none.
- **Checked checkbox color: `blue-600`,** the same blue as Start a game, so the form has one accent; First to 5 keeps `violet-600` for the mode only.
- **Boards use Classic card colors** (the starting landscape board predates the palette setting and drew the Color-blind colors without marks), and the player screens' viewer is "Ada" with the own entry on her row, as the older boards.
- **Locked rows:** the big screen's Priya, the portrait chip Jonas, the landscape row Mei and the computer row Jonas, in muted text with the dot at 45%, the red Locked tag unchanged.

## Open questions

- **Waiting line on landscape and computer Waiting (7 players, host), derived: it fits.** Landscape (`bot-waiting-l7-dark`): the left column has 345px (375 − 6 − 24); header 32, "You're in" 24, roster 116, add-bot 40, I'm ready 50 and four 10px gaps make 302, so 43px are free. The line as a 12px/16px subtitle 4px under "You're in" costs 20px: 23px left, one line (about 252px wide against the column's 327px). Computer (`bot-waiting-c7-light`): the roster panel's inner height is 416px; "You're in" 36, roster 168, add-bot 48, I'm ready 56 and three 18px gaps make 362, so 54px are free; a 16px/22px subtitle 6px under the title costs 28px: 26px left, 322px wide in a 454px panel. Neither Waiting screen scrolls.
- **The rail's note at 1280×800 and 1280×720 with 8 players: it fits, because it adds no height.** It sits on the "Players" heading's own 28px line, so every row height, the add-bot tile and the clearance above the settings button are exactly as built: at 1280×800 waiting the rail ends at y 694 against the button's top at 704 (52px rows as `bot-big-waiting8-light`, 10px of clearance), and the same at 1280×720 with ticket 71's rows, since the heading line is the same there. Sideways, "PLAYERS" (about 100px) and the 16px note (about 130px) share 384px: 150px to spare. I did not draw 1280×720; the claim rests on the note taking no height there.
- **Ticket 110's second lines (not drawn).** Landing phone: with the second checkbox as a 44px row directly under the first (no 10px gap) the phone's content is 660px of 667px: 7px to spare; with the "Room not found" error showing it is 686px, 19px over, so the fanned cards and caption at the foot would have to drop in that state (the page then grows 19px and the footer follows it). Landing desktop: the card grows by 102px with both rows, still far inside 800px. Big hero at 1280×800: two lines at 16px/22px with 8px between them make the text column 250px (272px if the rules line wraps), the hero 524px (546px) of 552px: 28px (6px) to spare. Player Waiting portrait, host with 8 players: one line leaves 16px; a second line makes the body 557px of 553px, so the body gap steps from 14px to 12px (549px, 4px to spare). Landscape: 3px to spare with two lines. Computer: 2px to spare with two lines. A third line on any of the Waiting screens would not fit.
- **Rules line size.** I drew the 16px rules line only when an option line is present. The alternative is 16px in every room at windows under 820px tall: one rule, no dependence on the option, a smaller rules line for rooms without an option. Recommend the first (smaller change); a build that finds one rule easier may take the second.
- **Not drawn, derived from these:** landscape and computer Waiting, the portrait found-set banner, the locked-out and Wrong panels, the big screen's Wrong and Time's up panels, the game over screens and the big screen's ended state (they show the real scores, unchanged), 12-card and 3-player portrait layouts (the note goes below the scoreboard's last chip row, out of flow, whatever the number of rows), the Color-blind cards and every theme combination not named.
- The older boards still draw locked entries at 45% opacity, the older code field border and, on the older player boards, the viewer "Ada" with the Color-blind cards; the next brief that touches them redraws them.

## Artboards added or changed

Canvas: https://claude.ai/artifact/123TNq7nwcKGoXDaroSGcM. A title note "14 · Hide scores (ticket 109)" at x 0, y 53538, and eight new boards in a row at y 53818, 80px apart, `project/canvas.json` updated for them. No existing board changed.

- `hide-landing-d-dark.dc.html`: Landing, desktop, 1280×860 with the byline footer, dark. The checkbox unchecked between the toggle and Start a game. Beside the frame (a 920px callout, the board is 2200px wide): the checkbox unchecked, checked and keyboard-focused, dark and light, with the ratios.
- `hide-landing-p-light.dc.html`: Landing, phone, 375×727 with the byline footer, light. The checkbox checked, after the toggle and before Start a game.
- `hide-big-waiting-light.dc.html`: Big screen, waiting, 1280×800, light, 8 players with long names and 3 bots, Add a bot disabled. The hero carries "Scores are hidden until the game ends"; the rail's Players scoreboard in join order with the hidden-score mark and the "Scores hidden" note.
- `hide-big-correct-dark.dc.html`: Big screen, playing, 1920×1080, dark, Classic cards, 12 cards, 5 players, Correct panel without "+1", rail in join order with the mark on every row and the note, Priya Locked. Beside the frame (a 1100px callout, the board is 3020px wide): the mark at each place's size on each row fill in both themes, with the ratios.
- `hide-waiting-p8-dark.dc.html`: Player screen, Waiting, portrait 375×667, dark, host with 8 players and 3 bots, voted, Add a bot disabled. The header's score is the mark; "Scores are hidden until the game ends" under "You're in"; no scroll.
- `hide-play-p8-light.dc.html`: Player screen, play, portrait 375×667, light, idle, 8 players and 18 cards. Chips in join order with the mark, the note above the cards, Ada's own chip, Jonas's chip with the Locked tag.
- `hide-play-l-dark-found.dc.html`: Player screen, play, landscape 667×375, dark, found-set banner "Alex found a Set" without "+1"; scores column rows with the mark, the note under the rows, Ada's own row, Mei's row with the Locked tag.
- `hide-play-c-light.dc.html`: Player screen, play, computer 1024×640, light, idle, 8 players and 18 cards. Scoreboard rows above the status slot, SET! and the pill, the note on the panel's top border, Ada's own row, Jonas's row with the Locked tag.
