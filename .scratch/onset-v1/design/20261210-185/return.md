Design return for tickets 185.

## New tokens

- Pick border (yellow): dark yellow-400 #FACC15 (13.2:1 on gray-950, the pick ring's color); light yellow-700 #A16207 (4.7:1 on gray-50 and on the card face). Yellow-400 or 500 on gray-50 is 1.5 to 2.0:1, so light cannot reuse the dark yellow.
- Found border (green): dark green-500 #22C55E (8.8:1); light green-700 #15803D (4.8:1).
- Miss border (red), for a wrong claim and for time's up: dark red-500 #EF4444 (5.4:1); light red-600 #DC2626 (4.6:1).
- Border widths, the pick ring's: gap k of the page color, then w of the border color. Big screen k 3, w 6 (at 1920 and at 1280); computer k 2, w 3; phones (portrait and landscape, every card size) k 1, w 2.
- Result panel timing: the big screen's Correct band and the player's Set found panel hold for 4 s and fade over the last 1 s of RESULT_TIME (`found-set-fade-out` 5 s, opaque until 80%).

## New components

- Set found panel, the player's status slot while a found Set holds: radius 14, 2px border; dark green-950 #052E16 fill, green-500 #22C55E border; light green-50 #F0FDF4 fill, green-600 #16A34A border. Holds the finder's dot, the name bold in the primary text color, "found a Set" in #D1D5DB dark or #374151 light, and "+1" in Bricolage 800, green-400 #4ADE80 dark or green-700 #15803D light. role=status.
  - Portrait: fills the 64 px slot (slot padding 0 12px), one row, name 17px, +1 28px at the right.
  - Landscape: 144×104, centred column: dot and name 17px, "found a Set" 13px, +1 26px.
  - Computer: 248×76, one row, +1 32px at the right.
  - The finder's own screen reads "You found a Set" with their own dot. Hide scores room: no +1.
  - Shown with SET! disabled and no ring (100px #1F2937 with "SET!" #9CA3AF dark; #E5E7EB with #4B5563 light), No Set disabled, the cards not tappable. A viewer who is locked out keeps the red ring and countdown on SET! under the panel.
- Result border on a card: the pick border, recolored in place to green or red. Board `result-big-correct-light` has the reference sheet.

## New or changed rules

- One construction for the yellow, green and red borders: two box-shadow spreads on the card's wrapper, `0 0 0 k px <page>, 0 0 0 (k + w) px <border>`. The card is never restyled and the board never moves. At the result the yellow border turns green or red in place, at the same width and gap and on the same cards. The borders replace the pick ring, the selected ring and every overlay that showed a claim's cards.
- No scale on a picked card, the claimer's own picks included: the yellow border alone marks them, on every screen.
- With the arrival outline on the same card, the shadows run from the card out: 3 px arrival, k px of page, w px of border.
- Light: a bordered card drops its 1px gray-300 edge and soft shadow, because the page-colored gap covers them. Every other card keeps its edge.
- Focus on a bordered card: the outline sits past the border, with `outline-offset` k + w + 1 (4 px on phones, 6 px on the computer). Cards without a border keep the 2 px offset.
- Green border and green arrival outline are only 1.31:1 apart (dark) and 1.52:1 (light). They are told apart by form and by time, never by color alone:
  - the border stands off the card past a page-colored gap, while the outline touches the card;
  - the border holds solid for 5 s and leaves with its cards, while the outline comes on new cards and fades.
- The words still carry the call, so color is never the only sign: the band on the big screen; the status slot (claim bar, Set found panel, Wrong! panel, Time's up panel) on the claimer's screen; the Locked tag in the scores.
- A wrong claim seen by another player: their own status slot stays empty, SET! and No Set stay live, the cards stay tappable, the claimer's row shows Locked, and the red border holds 5 s on the claimer's picks.

## Decisions the spec does not cover

- Big screen at 1280×800 (no board drew it before): padding 40, gap 40, aside 416, so the play area is 744 wide. 15 cards in 5 columns at 106×148, gap 24; deck line 36 px; band 144 px; the borders keep the big screen's k 3, w 6.
- Big screen Time's up band: "<name> · Time's up!" with the name in the band's red name color, and the sub line "2 cards picked, not 3 · locked out for 15 seconds". No −1 is shown, because the player was at 0.
- Time's up panel for the claimer (dark): the Wrong! panel's fill and border with "Time's up!" and no −1 when the score was 0. The SET! ring runs over the 15 s lockout.
- The 4 s hold and 1 s fade of the result panels within the 5 s RESULT_TIME, above.
- No Set, on a claimer who is locked out after a wrong claim: drawn enabled (play stays open). The board shows Locked 3 s at 2 s left, as the brief gives.

## Open questions

- The Locked out boards still show the old overlay and must be redrawn or retired, because the red border now carries the miss:
  - every dark and light `-wrong` and `-timeup` board in portrait and landscape: play-p3-wrong, play-p3-timeup, play-p8-wrong, play-p8-timeup, play-l-wrong, play-l-timeup, l-play-p-wrong, l-play-l-wrong;
  - the computer ones other than the new board: play-c-wrong, play-c-timeup, l-play-c-wrong.

  `result-c-wrong-dark` is the truth for the claimer's wrong state, and its callout is the truth for time's up, until they are redrawn.

## Artboards added or changed

Added, in a new row "20 · A claim's picks and its result on the cards (ticket 185)" at y 64270:

- `project/result-big-correct-light.dc.html`: big screen 1920×1080, light, Classic. Alex found a Set: the 3 cards bordered green and the band Correct with no cards. Beside it, the callout:
  - the three borders at four sizes, in both themes and both palettes, each with and without the arrival outline;
  - the light edge and the focus outline;
  - contrast ratios, and what tells the borders apart.
- `project/result-big-timeup-dark.dc.html`: big screen 1280×800, dark, Color-blind, 15 cards. Tomás's time's up: his 2 picks bordered red, no −1 at 0, his row greyed with the Locked tag.
- `project/result-p8-found-dark.dc.html`: phone portrait, dark, 8 players. Alex found a Set: the 3 cards bordered green, the Set found panel, SET! disabled with no ring, No Set disabled. Beside it, the callout:
  - the panel at 3 sizes in both themes;
  - the finder's "You found a Set" and the Hide scores variant;
  - a locked-out viewer's SET! keeping its countdown.
- `project/result-p-mine-light.dc.html`: phone portrait, light, 3 players, 12 cards at 71×99. Ada's own claim: 2 picks bordered yellow with no scale, one of them also with the arrival outline, plus one arriving card unpicked. Claim bar 10 s, tray 2/3, Submit disabled.
- `project/result-l-other-light.dc.html`: phone landscape, light, Color-blind. Priya is calling SET! on Sam's screen: her 3 picks bordered yellow, one also with the arrival outline, and the caller panel and ring at 12 s.
- `project/result-c-wrong-dark.dc.html`: computer, dark. Ada's wrong claim: her 3 picks bordered red, Wrong! −1, Locked 3 s drawn at 2 s left, No Set enabled, her row Locked. Beside it, the callout:
  - another player's wrong claim on her screen;
  - the dark Time's up panel with no −1 and the ring at 15 s.

Changed: none.

Superseded, kept on the canvas for the design entry to retire:

- Big screen: l-big-correct, l-big-wrong, l-big-claiming, claim-big-dark, claim-big-bot-light, hide-big-correct-dark, cb-big-correct-dark, cb-big-correct-light.
- Player screen:
  - play-*-found, play-*-wrong, play-*-timeup, play-*-claiming, play-*-other, play-*-submitted, and their l-play-* light counterparts;
  - claim-p8-dark, claim-l-light, claim-c-dark;
  - hide-play-l-dark-found;
  - cb-play-p-found-dark, cb-play-p-found-light, cb-play-p-claim2-dark, cb-play-p-claim2-light.
