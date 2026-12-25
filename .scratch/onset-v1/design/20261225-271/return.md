Design return for tickets 271.

## New tokens

None

## New components

**Link "Back to the main screen" (big screen, waiting and playing).** An `<a href>` in sans semibold, underlined 2px, no fill, border or icon. Not shown once the game has ended: the ended screen keeps its own link as it is.

- Dark: `#60A5FA` on `#030712`, 7.92:1; hover `#93C5FD`, 11.17:1. Light: `#1D4ED8` on `#F9FAFB`, 6.41:1; hover `#1E40AF`, 8.35:1
- Hover, only under `@media (hover: hover)`: the hover color and a 3px underline
- Focus: 2px `#3B82F6` outline, 2px offset, 5.48:1 dark and 3.52:1 light. The outline is never cut
- It stays the same while a claim runs: no fill, no motion

Place and size per layout, the same waiting and playing:

- **Wide, 1280x720 and up, under 1010px tall:** in the page's 40px top padding, absolute from the page's top left. Box x 36, y 8, 24px tall, padding 0 4px, radius 6px, about 190px wide; 16px/24px text, so the text starts at x 40, the play area's left edge. The outline ends at y 36, 4px above the play area. Nothing moves
- **Wide, from 1010px tall:** the same place, 20px/28px text, box x 36, y 6, 28px tall, about 227px wide. The outline ends at y 38. Nothing moves
- **P1 (portrait phones):** in the Players line, after the label. 12px/16px text, left edge 76px from the column's left (88px from the window's), no side padding. The 24px box runs from 6px above the 20px line to y 18 in it (padding-top 8px), so the text is on the label's line and no row moves. Tightest at 360x640: 12px free after "Players", 11.5px before "Scores hidden"; the outline is 2px clear of the row above and of the first players. The place is the same with no "Scores hidden" note
- **P2 (portrait tablets):** the same place, right after the label, 14px text, 24px box. Nothing moves
- **L1 (landscape phones):** left end of the right column's first row, beside the 36px settings button and centred on it. 13px/24px text, box 4px from the column's left, 24px tall, padding 0 4px, 159.5px wide, so the text lines up with "Players" at 8px. About 20px free between its outline and the button
- **L2 and L3:** the same place, 15px/24px text, a 24px box 179.5px wide, centred on the 56px button. 232px (L2) and 256px (L3) are free beside the button

**Link "Back to the start page" (TV room, waiting, playing and ended).** An `<a href>` at the left end of the 4.5vh status row, in the same place in every state.

- Text 2.4vh, semibold (17.3px at 720 tall, 25.9px at 1080). Box 3.4vh tall, no side padding, radius 0.6vh, inset 1.1vh from the column's left edge, from 1.1vh to 4.5vh in the row. Its baseline is the deck number's
- `#60A5FA` on `#030712`, 7.92:1; hover `#93C5FD`, 11.17:1, only under `@media (hover: hover)`
- The underline is a gradient at the foot of an inner span, since Chromium 69 has neither `text-decoration-thickness` nor `text-underline-offset`: `linear-gradient(currentColor, currentColor) 0 100% / 100% .25vh no-repeat`, padding-bottom .1vh; .4vh thick on hover
- Focus on `:focus`: `outline: none` and `box-shadow: 0 0 0 .5vh #030712, 0 0 0 1.1vh #93C5FD`. The ring stays inside the 5% margin and 0.9vh above the board
- It sits outside the part that the room's updates replace, so an update never takes the focus from it
- Nothing is focused when the page opens

## New or changed rules

- **`tv-focus`:** also applies to the TV room's link, so the room screen is no longer without a focusable element
- **TV status row:** the link holds the left end in every state. The message, "Reconnecting…" or the no-JavaScript line, follows it: margin-left 3.2vh, baseline aligned, where before it started at the row's left end. "Reconnecting…" stays 2.7vh. "This screen needs JavaScript to update." drops from 2.7vh to 2.2vh, so it fits beside the longest deck line: at 1280x720, 43px spare with "Deck: beginning" and 64px with "12 cards left in the deck". The row's height, the board, the band and the rail do not change
- **L1, L2 and L3, playing:** the room tile goes from beside the settings button to under it and takes the column's whole width (180px to 224px on L1). The tile and the scoreboard move down 44px on L1 and 64px on L2 and L3. 8 players still fit: L1 uses 342 of 351px at 667x375 and 326 of 336px at 640x360, L2 504 of 560px, L3 576 of 720px. Waiting moves nothing. Ended keeps the tile beside the button
- **Wide page's top padding:** holds the link. It was empty before; its 40px do not change
- **Portrait Players line:** holds the label, the link and the "Scores hidden" note. Its 20px height does not change

## Decisions the spec does not cover

None

## Open questions

None

## Artboards added or changed

All six are new, on the row "33 · A way out of a room on the big screen and the TV screen (ticket 271)". No other board changed.

- `leave-big-wait720-dark.dc.html`: big screen 1280x720, dark, waiting, host, 8 players with 3 bots, three option lines. Callouts: 1920x1080 waiting; the link at rest, hovered and focused, both themes and both sizes
- `leave-big-play720-light.dc.html`: big screen 1280x720, light, playing, 18 cards, a claim running, a Locked row. Callouts: the top of 1920x1080 in dark with "Deck: middle"; the link focused
- `leave-small-p-dark.dc.html`: big screen P1 375x667, dark, waiting, 8 players with 3 bots, two option lines. Callouts: 375x667 playing; 360x640 waiting; the link at rest and focused at twice its size; P2 in words
- `leave-small-l-light.dc.html`: big screen L1 667x375, light, playing, 18 cards, 8 players. Callouts: 667x375 waiting with 2 bots; 640x360 playing, the link focused at twice its size; L2 and L3 in words
- `leave-tv-play-720-dark.dc.html`: TV screen 1280x720, playing, a claim running, a Locked and a Forfeited row, "Reconnecting…", nothing focused. Callouts: the link focused; the no-JavaScript line beside each deck line; rest and hover
- `leave-tv-wait-1080-dark.dc.html`: TV screen 1920x1080, waiting, 8 players with 3 bots, three option lines, no message. Callouts: ended with "Alex wins"; a room nobody has joined
