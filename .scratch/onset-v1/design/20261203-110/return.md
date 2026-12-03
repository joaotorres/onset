Design return for tickets 110.

## New tokens

None. Every color is one v13 already has: the marker's lit steps take primary text, its unlit steps the field border at rest (`gray-500`), the words secondary text. The checkbox is the v13 Hide scores checkbox, unchanged.

## New components

- **Deck levels checkbox** (ticket 110): "Show the deck as levels", the second row of the landing form, directly under Hide scores. Same looks as the Hide scores checkbox in both themes: 44px row, 24px box, radius 6, 2px edge, 12px to the 16px label (weight 500, primary text), unchecked by default, `blue-600` fill when checked, the focus outline. 14px gap above it on desktop, 10px on the phone. It submits `deck_levels=1`. The label is the spec's own phrase: it is a verb phrase like "Hide scores until the end", so the pair reads as two options of one kind, and it says what the room does, not what the game is. Boards `deck-landing-d-light` (Hide scores unchecked, Deck levels checked) and `deck-landing-p-dark` (both checked).
- **Deck level marker** (three steps), the glance beside the words:
  - Form: three bars side by side, ascending, so it reads as a stair and a level. Corner radius 3px at the big screen, 1.5px on the player screen. One, two or three steps lit for beginning, middle, end.
  - Three states: one lit, two lit, three lit. A lit step is solid, filled with the primary text color. An unlit step is hollow, with an edge in `gray-500` and no fill. Lit and unlit differ by fill and by lightness, never by hue, and the words repeat the level.
  - Sizes: big screen bars 10px wide, 5px apart, 14, 22 and 30px tall, edge 2.5px (30px tall in the 36px row). Player screen portrait and landscape: bars 5px wide, 3px apart, 6, 9 and 12px tall, edge 1.5px. Player screen computer: bars 6px wide, 3px apart, 7, 11 and 15px tall, edge 1.5px.
  - Place: after the words, 12px from them on the big screen, 8px in portrait and computer, 6px in landscape.
  - Accessibility: `aria-hidden="true"`, no `title`, no label, no number. A screen reader reads "Deck: middle" and nothing more.
  - Contrast, dark, on the page `gray-950`: lit step gray-50 19.27:1 (white on the big screen, 20.12:1), unlit edge `gray-500` 4.16:1. Light, on the page `gray-50`: lit step `gray-900` 16.98:1, unlit edge `gray-500` 4.63:1. The lit steps clear the 3:1 graphic bar by a wide margin. The unlit steps measure 4.16:1 dark and 4.63:1 light, so the empty steps still show and the whole scale reads, though no bar requires it of them.
- **Deck level line** (replaces "N cards left in the deck" in the same slot, every layout): "Deck:" in secondary text, the level word, then the marker. No transition between levels is drawn.

  | Place | "Deck:" | Level word | Marker | Row it sits in |
  |---|---|---|---|---|
  | Big screen, top right | 20px, secondary (dark `gray-400` 7.93:1, light `gray-600` 7.23:1) | 30px display type, bold, primary (dark white 20.12:1, light `gray-900` 16.98:1) | 10px bars | the 36px row, right-aligned, as the count's |
  | Player portrait | 13px, secondary | 13px, weight 600, primary (dark `gray-50` 19.27:1, light `gray-900` 16.98:1) | 5px bars, 12px tall | the 24px slot under the board, centred |
  | Player landscape | 12px, secondary | 12px, weight 600, primary | 5px bars, 12px tall | one 16px line in the scores column, above the footer |
  | Player computer | 14px, secondary | 14px, weight 600, primary | 6px bars, 15px tall | the 28px line under the board, centred, "Room CODE" footer directly under it |

  Widths, estimated from the sizes since nothing here measures text: the widest level, "Deck: beginning", is about 255px with its marker on the big screen where the count was about 250px, in a row as wide as the play area (so about 205px of 744px at 1280px wide, where the line keeps the count's sizes). Portrait about 130px against the count's about 145px, in a 351px slot. Landscape about 117px against the 132px column, on one line where the count wrapped to two (the level line is 16px tall, the count was up to 31px). Computer about 137px against the count's about 168px, in a 696px column. No row, board, SET!, pill slot or footer changes size or place in any layout.
- **Deck waiting line** (beside the Hide scores line of v13, Components > Hide scores line): "The deck shows as beginning, middle or end", with the marker in its scale form as its mark: three hollow steps, no lit one, edge and fill in the line's own text color, so it reads at the text's 4.5:1 and implies no level. It is the Hide scores line's counterpart: same size, weight and color as that line, the mark where its eye-off mark is. Big screen hero: 16px on a 22px line, semibold, primary text, 18px mark (bars 4px wide, 2px apart, 8, 13 and 18px tall, 1.5px edge). Player Waiting portrait: 13px on an 18px line, weight 500, body text (dark `gray-300` 13.66:1, light `gray-700` 9.86:1), 14px mark (bars 4px, 2px apart, 6, 10 and 14px tall). Landscape 12px on 16px and computer 16px on 22px, derived. Boards `deck-big-waiting-light`, `deck-waiting-p8-light`.

## New or changed rules

- Deck levels (ticket 110): in a Deck levels room, the deck line replaces "N cards left in the deck" in the same slot of every layout and shows no number anywhere on a screen (Components > Deck level line, Deck level marker).
- The deck line's words are secondary text ("Deck:") and primary text (the level), so the level is the word the eye lands on, as the number was. The marker is decorative: it never carries the level alone, is `aria-hidden`, and holds lit steps at 3:1 or more in both themes.
- The checkbox pair on the landing: Hide scores first, Deck levels directly under it, both between the mode toggle and Start a game, on both layouts, in the phone order the join form, the divider, the toggle, both checkboxes, Start a game.
- Waiting lines: when both options are on, "Scores are hidden until the game ends" comes first and "The deck shows as beginning, middle or end" under it, the same order as the landing's checkboxes. With one option on, its line alone, as 109 draws.
- Player screen Waiting, portrait, both lines: the lines are a two-line subtitle under "You're in", 4px under the title, 2px between the lines. The body gap steps from 14px to 12px so the body is 549px of 553px (4px spare). With one line the gap stays 14px.
- Player screen, landscape: the deck line is one 12px line in the scores column, after the Hide scores note and above the footer. Computer: the deck line and the "Room CODE" footer share one centre, the board column's.
- Not drawn, derived (see Open questions for the arithmetic): the Waiting screens in landscape and computer keep both lines inside their no-scroll rules; the big screen's 1280×720 hero takes two option lines with 4px spare; at 1920×1080 the hero keeps its height.

## Decisions the spec does not cover

- The checkbox label is "Show the deck as levels", SPEC's own phrase, because it pairs with "Hide scores until the end" as a verb phrase and says what the option does.
- The marker's form (ascending bars, solid lit and hollow unlit), its sizes at each layout and its colors (lit in primary text, unlit in `gray-500`), as written under New components. Decided for: a stair reads as a level at a glance, a hollow step tells off from on without hue, and no new token is needed.
- The deck line's words: "Deck:" quiet, the level word large and bold, so the level is read first at 2 m on the big screen and at arm's length on a phone. On the player screen the sizes are 13px portrait, 12px landscape and 14px computer (the count was 12, 12 and 14px).
- The marker sits after the words, so on the big screen it stays at the right edge of the row and does not move when the word's width changes between levels.
- The waiting line carries a mark: the marker's scale form (three hollow steps), so both option lines have a leading 14 to 18px glyph, and the player sees the same sign again once play starts. None was the alternative.
- Waiting line order: Hide scores first, then Deck levels, the landing's order. No reason of meaning.
- The second waiting line shares the first's size, weight and color on both screens.
- The big screen's idle band text on `deck-big-play-dark` is the built style (24px on a 32px line, muted text).
- The landing "Room not found" state with both options on: see Open questions. Nothing is drawn for it.
- No transition between levels is drawn, as the brief says.

## Open questions

- **Landing phone, "Room not found" with both options on.** Arithmetic from the design system's own numbers: the phone's content is 660px of 667px with both rows (7px spare; the second row costs 44px plus a 10px gap, 54px). With "Room not found" under the code field it is 686px, 19px over, so the page grows to 746px and the footer follows the content (SPEC §8 Byline footer, Where), which is the rule as written. Recommended: draw and build nothing special; nothing interactive moves, only the fanned cards and the byline sit 19px lower, so a user scrolls 19px at most, in a state they are in for a moment. Alternative: drop the fanned cards and caption in that state only (124px with their gap, leaving 562px, 105px spare, page 727px), which keeps the no-scroll look but adds a state that hides decoration. Nothing else on that page needs to drop. Not drawn on a board; for the owner to say if they prefer the alternative.
- **Landing desktop height.** Each checkbox row costs 44px plus the 14px form gap, 58px; both rows 116px (the design system's 102px does not match my sum). The card is about 485px tall in 800px of main, so the board stays 860px and no desktop part moves.
- **Landing phone height.** `deck-landing-p-dark` is 727px with the footer at the foot: default state, no error.
- **Big screen hero at 1280×800, two option lines.** Rules line and both option lines at 16px on 22px with 8px between: the text column is 220 + 30 = 250px against the QR column's 240px, so the hero is 250px (it was 240px with one line): 250 + 20 + 20 + 80 Start game = 370, plus the pills' 154px, total 524px of the 552px play area, 28px spare, as the design system said. None of the three lines wraps: the option lines are about 333px and 375px, the rules line 447px, of a 496px column. If the rules line wrapped the column would be 272px and the spare 6px. Drawn on `deck-big-waiting-light`.
- **Big screen hero at 1280×720** (from `bot-big-long720-dark`): the lines are 16px on 22px as at 800. Text column 64 (scan line, two lines) + 76 (code 64px and its 12px margin) + 34 (rules line) + 30 + 30 (two option lines) = 234px against the QR column's 224px, so the hero grows 10px: 234 + 8 + 154 + 8 + 64 = 468px of 472px, 4px spare. It fits, with no room for the rules line to wrap (it measures about 447px of a 512px column, so it does not). With one option line the text column is 204px, under 224px, no cost.
- **Big screen hero at 1920×1080** (24px lines): text column 36 + 172 + 56 + 2 × (8 + 32) = 344px, under the QR column's 384px, so the hero keeps its height and the pills their 236px block: 40px spare in the hero. No line wraps (the longer is about 525px of a 992px column). Fits.
- **Waiting, player landscape** (from `bot-waiting-l7-dark`): 43px free in the 345px column; the first line costs 20px (4 + 16), the second 18px (2 + 16): 5px spare (3px with a 4px gap between the lines, the design system's figure). Each line is one line, about 275px of 327px. Fits, no scroll.
- **Waiting, player computer** (from `bot-waiting-c7-light`): 54px free in the 416px panel; the first line costs 28px (6 + 22), the second 24px (2 + 22): 2px spare. One line each, about 358px of 454px. Fits, with the thinnest margin of any screen here: a build should not add a pixel to that column.
- **Play, landscape, both options** (`deck-play-l-light`): scores column 353px; eight rows 245px, 8px gap, the note 14px: 267px; the deck line 16px, 4px, the footer 28px: 48px. 38px spare (30px with the count's two lines), and nothing, SET!, the pill slot or the board moves.
- **Play, computer, both options** (`deck-play-c-dark`): the deck line is the 28px slot the count had, the footer 28px under it, both centred in the board column, so they share one centre; the note stays on the panel's top border, the panel keeps its size. Nothing moves.
- **Play, portrait, both options:** the 24px deck slot holds a 16px line; the Hide scores note stays in the board's free band above the cards. Nothing moves.
- **Game over screens and the big screen's ended state:** no deck line, unchanged.
- **Transition between levels:** none drawn. I do not think one is needed: the level changes with a deal that already changes the cards on the board.

## Artboards added or changed

All eight are new, self-contained, in a new row at y 55658 under a new title note "15 · Deck levels (ticket 110)" (x 0, y 55378). No existing board changed.

- `deck-landing-d-light.dc.html`: Landing, desktop, 1280×860, light, byline footer, Standard selected, Hide scores unchecked, Deck levels checked.
- `deck-landing-p-dark.dc.html`: Landing, phone, 375×727, dark, byline footer, both checkboxes checked, default state (no error).
- `deck-big-play-dark.dc.html`: Big screen, playing, 1920×1080, dark, Classic cards, idle (empty band text, no panel, no rings), 12 cards, 5 players with real scores in score order, one Locked row, Deck levels on, Hide scores off, level middle. Width 3020px: a callout beside the frame shows the line at beginning, middle and end at the big screen's size, in both themes, with ratios.
- `deck-big-waiting-light.dc.html`: Big screen, waiting, 1280×800, light, 8 players with long names and 3 bots, both options on, two option lines in the hero (Hide scores first), the rail's hidden marks and "Scores hidden" note as v13.
- `deck-waiting-p8-light.dc.html`: Player screen, Waiting, 375×667, portrait, light, host, 8 players with 3 bots, voted, add-bot control disabled, remove controls as v13, both options on, two lines under "You're in", body gap 12px, no page scroll.
- `deck-play-p8-dark.dc.html`: Player screen, play, portrait 375×667, dark, idle, 8 players, 18 cards, Classic cards, Deck levels on, Hide scores off, real scores in score order, the viewer Ada with the own chip, one Locked chip (muted text, dot at 45%), level beginning. Width 1135px: a callout beside the frame shows the line at all three levels in the portrait, landscape and computer sizes, both themes, with ratios.
- `deck-play-l-light.dc.html`: Player screen, play, landscape 667×375, light, idle, 8 players, 18 cards, both options on, hidden marks and the "Scores hidden" note under the rows, level end.
- `deck-play-c-dark.dc.html`: Player screen, play, computer 1024×640, dark, idle, 8 players, 18 cards, both options on, hidden marks, note on the panel's top border, level middle, the deck line and "Room CODE" footer centred on the board.

`project/canvas.json`: the title note and the eight boards added, nothing moved.
