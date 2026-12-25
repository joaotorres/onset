Design return for tickets 266.

Pixel sums and contrast ratios below are worked out from the classes and tokens, not measured in a browser.

## New tokens

None

## New components

- **Game options button** (waiting screen, host only). Words only, "Game options", no icon, so it is not taken for the gear. At the right end of the "You're in" line. The gray bordered button: dark gray-800 / gray-700 / gray-600 at rest, hover, pressed, border gray-700 and gray-500 while pressed; light gray-100 / gray-200 / gray-300, border gray-300 and gray-400 while pressed; primary text. Focus: 2px blue-500 outline, offset 2px. While the options are open it holds the hover fill, with `aria-haspopup="dialog"` and `aria-expanded`
  - Portrait: 30px high, 13px/600, padding 0 10px, radius 8
  - Landscape phone: 28px high, 13px/600, padding 0 10px, radius 8, margin -2px 0 on the 24px title line
  - Computer: 36px high, 15px/600, padding 0 12px, radius 10
  - It takes no height from the roster at any size
- **Game options sheet**, in the as-built dialog family of Show QR and the Forfeit confirm. Title "Game options" (Bricolage 26px 800), the segmented toggle (54px track, 44px segments), Win by 2 points right under it, 10px, Hide scores until the end, Show the deck as levels (44px rows), then Done (blue-600, hover blue-500, pressed blue-700). No Save, no Cancel
  - Portrait: bottom sheet, padding 24px 20px 20px, radius 24 at the top, Done 52px across. About 353px high
  - Landscape phone: centered card 600px wide, padding 16px, radius 22. Title and a 120 by 44px Done on one line, then two columns with a 20px gap: mode and Win by 2 left, the other two right, 5px lower so the rows balance. About 188px high, fits 375px and 360px without scrolling
  - Computer: centered card 352px wide, padding 32px, radius 24. About 374px high. Behind the button at every window height, never laid open in the panel

## New or changed rules

- **TV start screen, measures** (replaces the start screen's own numbers; all in vh and vw so they hold at 1080 and 720). The field and its message now end at 43.6vh instead of 38vh, which still clears the TV's on-screen keyboard; the title starts at 6.2vh instead of 17vh, level with the right column

| Part | Size | 1920×1080 | 1280×720 |
| --- | --- | --- | --- |
| Page margin | 5vw / 5vh | 96 / 54 | 64 / 36 |
| Columns, left / right | 41vw / 44vw | 787 / 845 | 525 / 563 |
| Top of both columns | 6.2vh | 67 | 45 |
| Title | 12vh | 130 | 86 |
| Line under the title, text / line | 3.6vh / 5vh | 39 / 54 | 26 / 36 |
| Create a room, height / text | 10vh / 4vh | 108 / 43 | 72 / 29 |
| Each message line, height / text | 4.6vh / 2.8vh | 50 / 30 | 33 / 20 |
| Code card, top / height | 20.8vh / 35.2vh | 225 / 380 | 150 / 253 |
| Code card padding, top / sides | 2.4vh / 3.6vh | 26 / 39 | 17 / 26 |
| Labels and options, text | 3vh | 32 | 22 |
| Code field, height / text | 11vh / 6.4vh | 119 / 69 | 79 / 46 |
| Field border | 0.4vh | 4.3 | 2.9 |
| Field and its message end at | 43.6vh | 471 | 314 |
| Show the room, height / text | 9vh / 3.6vh | 97 / 39 | 65 / 26 |
| Card to the Card colors label, gap | 4vh | 43 | 29 |
| Card colors track / option | 9.4vh / 6.8vh | 102 / 73 | 68 / 49 |
| Column ends at | 74.4vh | 804 | 536 |
| Focus ring, width / offset | 0.6vh / 0.5vh | 6.5 / 5.4 | 4.3 / 3.6 |

- **TV start screen, order and weight.** Create a room is the one blue-600 button, first in the column and first in focus. Show the room becomes gray: gray-800, 0.2vh gray-700 border, gray-50 words. Down goes Create a room, Room code, Show the room, Card colors
- **TV start screen, messages.** Create a room keeps its own message line under it, the code field keeps its own, both always taking their height so nothing moves when a message shows. Red-400
- **TV start screen, Card colors.** The choice moves out of the card to the page, so its track is gray-900 there
- **TV room with nobody in it.** The options line takes the vote line's existing look and place (3.4vh semibold white, 5vh line)
- **The options sheet never changes height.** With Standard selected the Win by 2 points row goes and its 44px stay empty, so the toggle, the other rows and Done do not move
- **Pending, for the choices in the options sheet only** (the exception to v25's rule that a choice has no pending look, because these are sent to the server at once)
  - Segment: the pressed fill holds (not selected: gray-800, light gray-200; Standard selected: gray-600, light gray-700; First to 5 selected: violet-700), the label goes transparent and keeps its width, a 16px spinner sits in its place. The other segment keeps its look until the answer
  - Checkbox: the same look from checked and from unchecked, so it reads as neither: gray-800 fill (light gray-200), gray-500 edge, a 16px spinner in primary text where the check goes. The label stays
  - Reduced motion: the existing three still dots in the spinner's place
- **Hover and pressed for the same choices.** Segment not selected: words turn primary on hover, gray-800 fill (light gray-200) while pressed. Checkbox unchecked: gray-800 fill (light gray-200) on hover and pressed. Checkbox checked: blue-500 on hover, blue-700 pressed. Focus: 2px blue-500, offset 2px, on the segment or the box
- **Roster rows visible** (whole rows, host with the button in place, same as before it)

| Size | Option lines | Roster height | Whole rows |
| --- | --- | --- | --- |
| 375×667 | 3 | 135px | 4 |
| 375×667 | 2 | 144px | 4 |
| 667×375 | 2 | 93px | 3 |
| 667×375 | 3 | 75px | 2 |
| 640×360 | 2 | 78px | 2 |
| 640×360 | 3 | 60px | 2 |
| 1024×640 | 1 | 218px | 5 |
| 1024×640 | 3 | 170px | 4 |
| 1280×800 | 1 | 378px | all 8 |

## Decisions the spec does not cover

- The button's words and the sheet's title: "Game options". The close button: "Done"
- On opening, focus goes to the selected mode choice. On closing, it returns to the Game options button
- Done and Escape close the sheet, as the Show QR sheet works today. A tap outside does not, also as today
- Closing while a choice is still pending is allowed: the choice was already sent

## Open questions

None

## Artboards added or changed

Six added in a new row, "32 · Create a room on the TV screen, and the host's Game options (ticket 266)". No existing board changed.

- `project/opt-tv-start-1080-dark.dc.html`: TV start screen, 1920×1080, dark. Create a room above the code card. Callouts: its states and messages, and 1280×720 with the TV keyboard
- `project/opt-tv-empty-720-dark.dc.html`: TV room screen, 1280×720, dark, a room made there with nobody joined, "No one yet" in the rail and the line that the first to join picks the game options. Callouts: after the first join, and the options line once First to 5 with Win by 2 is on
- `project/opt-wait-p8-dark.dc.html`: player screen, waiting, 375×667, dark. Host, 8 players with 3 bots, not voted, Room full, three option lines, the button at rest. Callouts: the button at rest, pressed, focused and with the options open in both themes, and the host alone in a room made on a TV
- `project/opt-open-p8-light.dc.html`: the same room, 375×667, light, options open: First to 5, Win by 2 points and Hide scores on, Deck levels off. Callouts: Standard selected in both themes, and every segment, checkbox and Done at rest, pressed, pending, focused and pending under reduced motion, in both themes
- `project/opt-open-l7-light.dc.html`: player screen, 667×375, light. Host voted, 7 players with 2 bots, options open: First to 5 with Win by 2 off, Hide scores and Deck levels on. Callouts: the screen at rest, and the options at 640×360
- `project/opt-wait-c8-dark.dc.html`: player screen, waiting, 1024×640, dark. Host, 8 players with 3 bots, Standard, Hide scores on, not voted, Room full, the button at rest. Callouts: options open at this size, 1280×800 with the QR in the invite, and hover on the button, a segment and a checkbox in both themes
