Design return for tickets 257.

## New tokens

- `tv-focus`: `#93C5FD` (blue-300), the focus ring on the TV code form only. 9.8:1 on the gray-900 panel, 11.2:1 on the gray-950 track. `blue-500` stays the focus color everywhere else

No other color is new. The TV uses the dark roles as fixed hex or `rgba()`.

## New components

- **TV code form** (`/tv`): two columns. Left, the h1 and its line. Right, a gray-900 card with a 0.2vh gray-800 edge: Room code, a line always kept for "Room not found", Card colors, Show the room
- **TV status row**: 4.5vh, the first row of the room's left column in every state. Its left end holds "Reconnecting…" or "This screen needs JavaScript to update.", 2.7vh, semibold, gray-300. Its right end holds the deck line while playing. Waiting and ended leave it empty, so the line covers nothing in any state
- **TV vote line**: one 5vh line where the big screen has its button. Waiting: "6 of 8 ready" (display, 4vh, bold, white), then "Tap I'm ready on your screen to start" (3vh, gray-300), 2.2vh apart. Cannot start: the reason alone, 3.4vh, semibold, white. Ended: "Tap Play again on your screen" (display, 4vh, bold, white), then "waiting for 3 more" (3vh, gray-300)

Everything else is a big screen part at TV sizes: hero, pills, room tile, scoreboard, deck line, band, podium.

## New or changed rules

**Layout.** Heights, text, paddings and radii are in `vh`; column widths are in `vw`. Left column 61.5vw, rail 26vw, 2.5vw between them, inside 5vw and 5vh. Nothing is "the smaller of two".

- Left column, playing: status row 4.5, gap 2, board 65.5, gap 2, band 16 = 90vh
- Left column, waiting and ended: status row 4.5, gap 2, then the content centred in 83.5vh
- Rail, playing and ended: room tile 16, gap 2.4, "Players" 4, then rows of 7.6 with 0.7 between. Waiting has no tile, so "Players" is at the top

**Focus on the TV (new rule, TV code form only).** A 0.6vh ring in `tv-focus`, past 0.5vh of the ground the control sits on, as a `box-shadow` of two spreads with `outline: none`. It shows on `:focus`, since `:focus-visible` is missing there. It replaces the 2px `blue-500` outline on this page only.

**Marked Card colors option (TV only).** The gray-500 fill with white text also carries a tick, so marked and focused never read as one: the ring alone is focus, the fill with the tick alone is marked.

**Card borders, in card units** (a card is 200×280, one set at every size):

| Part | Units | px at 1920×1080 | px at 1280×720, 18 cards |
|---|---|---|---|
| Card | 200×280 | 149×209 | 99×139 |
| Gap between cards | 36 | 27 | 18 |
| Free at the viewBox edge | 18 | 13 | 9 |
| Claim border: gap `k`, ring `w` | 4, 7 (reaches 11) | 3, 5.2 | 2, 3.5 |
| Arrival outline, against the card | 6 | 4.5 | 3 |
| Border on a card that also has the outline | 6 outline, 4 page, 7 border (reaches 17, under the half gap of 18) | 12.7 | 8.5 |

The viewBox is 948 high and 944, 1180 or 1416 wide for 4, 5 or 6 columns. The `<svg>` is 61.5vw by 65.5vh with the default `preserveAspectRatio`, so the board sits centred with no CSS maths. Card (0, 0) is at (18, 18), the next column 236 on, the next row 316 on. The arrival outline touches the card, where the big screen's stands 4px off it.

The boards copy the canvas's card drawing. The TV uses the shared card partial's shapes, as the spec says.

**Sizes.**

| Part | Unit | 1920×1080 | 1280×720 |
|---|---|---|---|
| Margin, sides / top and bottom | 5vw / 5vh | 96 / 54px | 64 / 36px |
| **Code form** | | | |
| Left column / card width | 41vw / 44vw | 787 / 845px | 525 / 563px |
| Card, from the top / padding / radius | 14 / 3.6 / 2.4vh | 151 / 39 / 26px | 101 / 26 / 17px |
| h1, from the top / text | 17 / 12vh | 184 / 130px | 122 / 86px |
| Line under it, text / line | 3.6 / 5vh | 39 / 54px | 26 / 36px |
| Labels and options, text | 3vh | 32px | 22px |
| Field, height / code text / border | 11 / 6.4 / 0.4vh | 119 / 69 / 4.3px | 79 / 46 / 2.9px |
| "Room not found", line kept / text | 4.6 / 2.8vh | 50 / 30px | 33 / 20px |
| Card colors, track / option height | 9.4 / 6.8vh | 102 / 73px | 68 / 49px |
| Show the room, height / text | 10 / 4vh | 108 / 43px | 72 / 29px |
| Focus ring, width / gap | 0.6 / 0.5vh | 6.5 / 5.4px | 4.3 / 3.6px |
| **Room, every state** | | | |
| Left column / rail | 61.5vw / 26vw | 1181 / 499px | 787 / 333px |
| Status row, height / text | 4.5 / 2.7vh | 49 / 29px | 32 / 19px |
| "Players", height / text | 4 / 2.4vh | 43 / 26px | 29 / 17px |
| Scoreboard row, height / between | 7.6 / 0.7vh | 82 / 7.6px | 55 / 5px |
| Row: name / score / hidden mark | 3 / 4.5 / 3.8vh | 32 / 49 / 41px | 22 / 32 / 27px |
| Row: dot / bot mark / side padding / between parts | 2.2 / 2.7 / 1.8 / 1.4vh | 24 / 29 / 19 / 15px | 16 / 19 / 13 / 10px |
| Locked and Forfeited pill, height / text / side padding | 3.4 / 2 / 1.1vh | 37 / 22 / 12px | 24 / 14 / 8px |
| Room tile, height / "Room" / code / host | 16 / 2.2 / 6 / 2.4vh | 173 / 24 / 65 / 26px | 115 / 16 / 43 / 17px |
| **Waiting** | | | |
| QR / tile padding / tile radius | 30 / 2.6 / 2.4vh | 324 / 28 / 26px | 216 / 19 / 17px |
| QR tile to the words | 2.5vw | 48px | 32px |
| "Scan to join, or open" / address line | 3 / 3.4vh | 32 / 37px | 22 / 24px |
| Room code | 10vh | 108px | 72px |
| Rules line, on two lines | 2.4vh | 26px | 17px |
| Option lines, text / mark | 2.7 / 3vh | 29 / 32px | 19 / 22px |
| Pill, width / height / text | 30.2vw / 6vh / 2.9vh | 580 / 65 / 31px | 387 / 43 / 21px |
| Pill gaps, across / down | 1.1vw / 1vh | 21 / 11px | 14 / 7px |
| Vote line, height / first part / rest | 5 / 4 / 3vh | 54 / 43 / 32px | 36 / 29 / 22px |
| **Playing** | | | |
| Board height | 65.5vh | 707px | 472px |
| Deck line, number or level / words | 4 / 2.7vh | 43 / 29px | 29 / 19px |
| Deck marker, width / height (40×30 viewBox) | 4.4 / 3.3vh | 48 / 36px | 32 / 24px |
| Band, height / side padding / radius / edge | 16 / 3 / 2.4 / 0.25vh | 173 / 32 / 26 / 2.7px | 115 / 22 / 17 / 1.8px |
| Band ring or flag circle / digits / flag | 11 / 4.2 / 4.8vh | 119 / 45 / 52px | 79 / 30 / 35px |
| Band headline: Claiming, Correct, Forfeited, text / line | 5 / 5.8vh | 54 / 63px | 36 / 42px |
| Band headline: No Set, Refused, Wrong, Time's up, text / line | 4.6 / 5.3vh | 50 / 57px | 33 / 38px |
| Band subline / "+1" and "−1" / "n/m" / "agreed" | 2.9 / 7 / 6 / 2.6vh | 31 / 76 / 65 / 28px | 21 / 50 / 43 / 19px |
| Empty band text | 3.4vh | 37px | 24px |
| **Ended** | | | |
| "Game over" | 2.8vh | 30px | 20px |
| Headline, short / long | 10 / 6.4vh | 108 / 69px | 72 / 46px |
| Podium column, width / between | 17 / 1.2vw | 326 / 23px | 218 / 15px |
| ★ / first name / other names / points | 5 / 3.8 / 3.2 / 2.6vh | 54 / 41 / 35 / 28px | 36 / 27 / 23 / 19px |
| Bars, first / second / third | 32 / 21 / 14vh | 346 / 227 / 151px | 230 / 151 / 101px |
| Rank, first / others | 4.6 / 3.8vh | 50 / 41px | 33 / 27px |

**Spare px**, worst case of each state (8 players, 20-character names, three option lines, a two-line headline). Worked out from the sizes, not measured in a browser.

| Column | 1920×1080 | 1920×980 | 1536×780 | 1280×720 |
|---|---|---|---|---|
| Waiting, left, height | 52 | 47 | 37 | 35 |
| Waiting, rail, height | 219 | 199 | 158 | 146 |
| Playing, 18 cards, left, height | 0 | 0 | 0 | 0 |
| Playing, 18 cards, board, width | 124 | 222 | 182 | 83 |
| Playing, rail, height | 21 | 19 | 15 | 14 |
| Ended, left, height | 77 | 70 | 55 | 51 |
| Ended, rail, height | 21 | 19 | 15 | 14 |

The playing column has 0 by design: its five parts are fixed at 90vh and nothing in them grows with content. Use `box-sizing: border-box` and fixed heights there.

**Band text.** The words after the name are one unbreakable group. In Claiming, No Set, Refused, Correct and Forfeited the group drops to a second line when the name leaves it no room, never to a third. In Wrong and Time's up the headline is one line and only the name gives. A name wider than the whole line is cut with an ellipsis.

**Waiting pills on the TV.** Always two columns, one size for every number of players. Not-ready pills keep secondary text. The bot mark and the ✓ always show whole.

**Ended headline on the TV.** Two sizes, picked by the server from the winner's name: 10vh up to 8 characters and for "It's a tie", 6.4vh from 9 characters. The long size may take two lines, with `overflow-wrap: break-word`, so the whole name always shows.

**Scoreboard heading on the TV.** "Scores hidden" sits on the "Players" line, at the right, 2.4vh, as on the big screen.

## Decisions the spec does not cover

- The room tile, with the code and the address, also shows once the game has ended, as on the big screen
- "Reconnecting…" and the no-JavaScript line have a place of their own at the top left of the screen instead of covering part of the picture
- "Need a person to play" and "Need at least 2 players" take the vote line's place alone, with no ready count beside them
- The code form's marked Card colors option shows a tick beside its name

## Open questions

None

## Artboards added or changed

All new, in the row "31 · The TV screen, /tv and /tv/:code (ticket 257)". No existing board changed.

- `tv-code-1080-dark.dc.html`: `/tv` at 1920×1080, the form at rest, Room code focused, Classic marked. Callouts: the field at rest, focused and after "Room not found"; Card colors with each option marked and with focus on a marked and an unmarked one; Show the room at rest and focused; the form at 1280×720, at 60%, with its sizes
- `tv-wait-720-dark.dc.html`: `/tv/:code` at 1280×720, waiting, 8 players with 3 bots, 6 ready, three option lines, hidden scores. Callouts: a room just created with no players; the hero with no option line; "Need at least 2 players" and "Need a person to play" alone
- `tv-play-720-dark.dc.html`: 1280×720, playing, 18 Classic cards, 8 players, a claim with 2 picks, one Locked and one Forfeited row. Callouts: "Reconnecting…" and "This screen needs JavaScript to update." in place
- `tv-play-1080-dark.dc.html`: 1920×1080, playing, 12 Color-blind cards, 5 players, just after a found Set's deal, the band empty. Callouts: the green and red borders; a picked card that just arrived; the deck line at beginning, middle and end; the scoreboard of a Hide scores room
- `tv-band-sheet-dark.dc.html`: every band panel at 1920×1080 and, with 20-character names, at 1280×720; Claiming in all 8 player colors
- `tv-ended-1080-dark.dc.html`: 1920×1080, ended, "Alex wins", the podium, the final scoreboard with a Forfeited row, 3 still to vote. Callouts: a tie; the vote line with nobody voted yet; the column at 1280×720 with a 20-character winner and a bot on the podium
