Design return for tickets 215, 219.

## New tokens

- Pressed fills, meaning colors (both themes): blue-600 to blue-700, green-700 to green-800, purple-700 to purple-800, violet-600 to violet-700 (First to 5), red-700 to red-800 (Delete account)
- Pressed fills, gray buttons: dark gray-800 rest, gray-700 hover, gray-600 pressed, border gray-700 to gray-500; light gray-100 rest, gray-200 hover, gray-300 pressed, border gray-300 to gray-400
- Pressed fills, controls with no fill at rest: where hover already fills (level word, remove control), pressed is one step past it: dark gray-700, light gray-300. Where hover only changes the text (settings button, menu close button, unselected segment, unchecked checkbox box), pressed is the hover fill of that ladder: dark gray-800, light gray-200
- Pressed selected segment: dark gray-700 to gray-600, light gray-800 to gray-700
- Pressed checked checkbox: blue-600 to blue-700
- Pressed outlined purple (There's a Set): dark purple-400 at 15% fill, light purple-100 fill; border and text unchanged
- Pressed swatch ring: 3px ring 3px out from the swatch, dark gray-500, light gray-400 (never the selected ring)
- Pressed card ring: 3px ring in the pick border's place, dark gray-300, light gray-600
- Spinner: three-quarter arc, diameter = the label's font size (the icon's size on icon-only controls), stroke 1/8 of the diameter with a 2px minimum, round cap, one turn in 0.8 s linear, color = the label's color
- Card pending pulse: the pressed ring's opacity 1 to 0.35 and back, 1 s ease-in-out alternate
- Pending delay: 100 ms after the tap's request leaves with no answer

## New components

- Pending indicator: the spinner, centred in the control's box over the label. The label and icon go `color: transparent`, so the box keeps its size and the control keeps its accessible name. Under prefers-reduced-motion it is a still three-dot glyph of the same size and color
- Card pressed ring: an overlay ring outside the card wrapper (inset -3px, radius 9 on the 54x76 wrapper). The card face is untouched. When pending it pulses
- Settings button, big screen top right: the existing 56x56 radius-16 bordered button, unchanged in size, now at the top right of the rail on the wide layout (40px in) and at the pad on small windows (44 on P1, 56 on P2, 36 on L1, 56 on L2 and L3)

## New or changed rules

**Settings button placement, big screen (215).** The button sits at the top right of every big screen layout. A tile that fits beside the button sits beside it, and a tile that doesn't sits under it:

- Wide, playing and ended: the room tile sits beside the button, narrowed from 416 to 344 (416 - 56 - 16). The button is top-aligned to the tile and the rail's height is unchanged
- Wide, Waiting: the add-bot tile cannot fit 344 (three 22px buttons), so it sits under the button at full width. The rail starts 72 lower (56 + 16)
- Landscape small windows (L1, L2, L3): the room tile sits beside the button, at 180 on L1 (224 - 36 - 8), 224 on L2 (288 - 56 - 8) and 256 on L3 (320 - 56 - 8). In Waiting the add-bot control sits under the button. The aside's `padding-bottom: calc(var(--sw-button) + 8px)` goes, because the button + 8 moves from the column's foot to its head
- Portrait small windows (P1, P2): the footer row (room tile or add-bot control, plus the button) moves from the foot to the top, above the Players section, with the same height and gap

**Settings menu (215).** The menu opens below the button, its right edge on the button's right edge: 12px under it on the wide layout (`top-full mt-3`; at 1280x720 its top is at y 108) and 8px under it on small windows (P1 top at 64, L1 top at 56). This replaces the big screen's `bottom-full mb-3` and the small windows' `margin-bottom: 8px`. Width 304 and contents are unchanged.

**Tap feedback (219).**

- Pressed shows while the finger or pointer is down: the fill one step past hover, or past rest where hover has no fill (tokens above). Nothing moves or changes size. This replaces `active:scale-95` everywhere
- Pending starts 100 ms after a tap's request leaves with no answer. The pressed fill is held, the label and icon are hidden, and the spinner shows. It ends when the page updates (Turbo stream or navigation). The keyboard focus outline (blue-500, 2px, offset 2) stays drawn with it
- Disabled controls take neither look
- No look shows a tap's result early: pressed never uses a selected, checked or ready look
- Pressed only, no pending look: Submit, the picks during your own claim, Copy link, Show QR, the QR sheet's Done, and every choice (mode toggle, A bot choice and menu segments, checkboxes, settings button, menu close button, join and preference swatches)
- Pending only: SET!, whose own press look is not part of 219. Its pending fill is blue-700 with the glow kept
- Plain text links take no pressed look

**Fit, wide layout.** Rail heights from the code: room tile 152 at 1000+ tall, 144 at 800 to 999, 124 under 800; add-bot tile 136 / 128 / 128; rows 72 / 52 / 44; row gaps 8 / 6 / 4; heading 40 / 36 / 34; rail gap 32 / 16 / 12. Available height is the window height - 80.

| Window | Playing and ended (rail unchanged) | Waiting (button + 16 above the add-bot tile) |
|---|---|---|
| 1280x720 | 550 of 640 | 626 of 640 (14 spare) |
| 1366x768 | 550 of 688 | 626 of 688 |
| 1280x800 | 654 of 720 | 710 of 720 (10 spare) |
| 1440x900 | 654 of 820 | 710 of 820 |
| 1280x1024 | 856 of 944 | 912 of 944 |
| 1920x1080 | 856 of 1000 | 912 of 1000 |

Rejected: the button above the rail in every state. With a 12px gap it fails 1280x800 playing by 2px.

The wide main column (hero, pills, Start game, deck line, board, band) is unchanged on every window.

**Fit, small windows.**

- Portrait, P1 (360x640, 375x667, 390x844) and P2 (640x800, 768x1024): unchanged in Waiting, playing and ended. The row keeps its height (44 on P1, 56 on P2) and its 12 or 16 gap and only changes place. Values from v24 stand, for example 375x667 Waiting 598 of 643 and 390x844 636 of 820
- Landscape playing and ended: the right column frees the button + 8 at its foot, and the button now sits beside the room tile, so the column shrinks by that much. On L1 it is 44 (36 + 8): 640x360 drops from 326 to 282 of 336, 667x375 from 342 to 298 of 351, and 844x390 from 342 to 298 of 366. On L2 (1280x600) and L3 (1024x768) it is 64 (56 + 8), smaller by 64 than v24 on each
- Landscape Waiting: unchanged, because the button + 8 moves from the foot to the head. L1 at 667x375 is 342 of 351 as before. L2 and L3 match their v24 totals
- Left column (deck line, board, band): unchanged on every landscape window
- The 290-high menu fits at its new place: 56 + 290 = 346, within 360 and 375, so nothing is clipped at 640x360. On P1, 64 + 290 = 354, within 640

## Decisions the spec does not cover

- `active:scale-95` is removed wherever it is used and replaced by the pressed fill, so "no size moves" holds for every control
- Settings button pressed takes the dark gray-800 fill, the same as its open fill. Its only result is the menu opening on the same tap with no server wait, so nothing is shown early. Light takes gray-200, one step past the gray-100 open fill
- An unselected segment and an unchecked checkbox take the hover-ladder fill when pressed (dark gray-800, light gray-200), short of the selected or checked fill, so a press never looks picked
- The QR sheet's Done is pressed only. It closes the sheet locally with no request, so it can never be pending
- The card pending pulse animates only the ring overlay and leaves the card face alone. Under reduced motion the ring is steady
- Reduced motion: the spinner becomes a still three-dot glyph and the pulse stops. The pressed and pending fills are unchanged
- The pending focus outline stays drawn, because the brief asks the pending look to read with it in both themes
- On the wide Waiting screen the add-bot tile sits under the button rather than beside it. Its three 22px buttons need the full 416
- On P1 and P2 the moved row sits above the Players section, as the first thing on the screen
- Wide room tile at 1280x720 in light: the host line runs at 18px and truncates with an ellipsis at 344 wide

## Open questions

None

## Artboards added or changed

All six are new, in row 26 ("26 · Big screen settings button at the top right, and tap feedback"), at y 71914 under row 25. None of the existing boards changed.

- `cog-big-wait720-dark.dc.html`: big screen, Waiting, dark, 1280x720, host, 8 players with 20-character names and 3 bots, Hide scores and Deck levels on, Room full, 6 of 8 ready. The button is at the top right with the add-bot tile under it
- `cog-big-play720-light.dc.html`: big screen, playing, idle, light, 1280x720, 8 players, 18 cards, Deck middle, one row Locked. The button sits beside the room tile narrowed to 344. The callout shows the menu open below the button at 1280x720, and the same corner at 1920x1080 with the menu closed
- `cog-small-wait-p-dark.dc.html`: big screen P1, Waiting, dark, 375x667, host, 8 players with 3 bots, Hide scores and Deck levels on, Room full, 5 of 8 ready. The add-bot row and button sit at the top
- `cog-small-play-l-light.dc.html`: big screen L1, playing, idle, light, 667x375, 8 players, 18 cards, Deck middle, Hide scores on. The button sits beside the room tile narrowed to 180. The callout shows the menu open at 667x375 and at 640x360
- `tap-sheet-dark.dc.html`: tap feedback, dark. Every control family the brief lists, at rest, pressed, pending after 100 ms, pending with keyboard focus, and disabled
- `tap-sheet-light.dc.html`: the same sheet, light
