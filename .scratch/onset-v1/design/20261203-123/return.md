Design return for tickets 123.

## New tokens

None. The link uses the existing `blue-*` link role. Two palette steps of that family are named for the hover look only: `blue-200` (`#BFDBFE`, dark computer hover) and `blue-800` (`#1E40AF`, light hover). Everything else is `blue-300`, `blue-400`, `blue-500` and `blue-700`, already in the design system.

## New components

**Back to the main screen link** (one link, reused on the big screen's Ended state and on every player screen's Game over; the words are fixed, no icon, no arrow). A plain text link to the landing, same tab, no confirmation, drawn as an `<a>`:

- Weight 600, sans (not the display face), underlined, no fill, no border, so Play again stays the one primary action.
- Color role is the existing link role, the one the join page's "Use this screen as the big screen instead" and the big screen's "Join from this computer →" use. Not a quieter gray: a gray link on a game over screen would read as a label.
- Big screen: 24px text on a 40px click box (padding 4px 8px, radius 8), underline 2px, offset 6px, from 1010px tall up; under 1010px tall 20px text on a 24px click box, underline 2px, offset 4px. Gap above the link: 24px at 1080px tall and up, 16px under 1080, 8px under 1010. Dark: `blue-400`. Light: `blue-700`.
- Player screen, all three layouts: a block the full width of its column, 44px tall (the design system's touch target for links), text centred, underline 1px, offset 4px. Text 16px portrait, 15px landscape, 18px computer. Dark: `blue-300`. Light: `blue-700`. No gap above it: it starts where the button or the voted line ends, so the text sits about 12px (portrait), 13px (landscape), 10px (computer) under the button.
- Contrast (text needs 4.5:1):
  - Big screen, dark, `blue-400` on `gray-950`: 7.92:1. Light, `blue-700` on `gray-50`: 6.41:1.
  - Player screen, dark, `blue-300` on `gray-950`: 11.17:1. Light, `blue-700` on `gray-50`: 6.41:1 (6.70:1 on white).
  - On every screen the link sits on the page ground, never on the `gray-900` standings panel.
- Hover, only where the device hovers (`@media (hover: hover)`: the big screen and the computer player screen; portrait and landscape player screens have none): the color steps one stop and the underline thickens by 1px. Big dark `blue-400` to `blue-300` (11.17:1), big light `blue-700` to `blue-800` (8.35:1), underline 2px to 3px. Computer dark `blue-300` to `blue-200` (14.17:1), computer light `blue-700` to `blue-800` (8.35:1), underline 1px to 2px.
- Keyboard focus, everywhere: the design system's outline, 2px `blue-500`, offset 2px, radius 8 (6 on the 24px big screen box). 5.48:1 on `gray-950`, 3.52:1 on `gray-50`, both over the 3:1 a focus ring needs.
- Telemetry `main_screen_opened` with `screen` is unchanged by the look.

## New or changed rules

- **Leaving after the game** (Screens, Player screen Game over and Big screen Ended): the link sits under Play again, or under the voted line once the player has voted, on every game over screen, whether or not it has hover. Nothing else on either screen changes.
- **Big screen Ended fit, link steps** (extends Fit): the link steps with the window's height, as the rest of the Ended state does: 24px text from 1010px tall up, 20px under 1010. Gap above it 24px at 1080 and up, 16px from 1010 to 1079, 8px under 1010. It never makes the play area overflow at any height from 720 up, with a one-line or a two-line headline (checks below).
- **Player screen Game over, link row**: 44px tall, full column width, directly under Play again or the voted line, above the Room line on landscape and above the "Room CODE" footer on portrait. On computer the settings button stays in the 32px footer.
- **Link hover looks** extend the hover rule of v10 (`@media (hover: hover)`) to this link.
- **Muted text on the dark player footer**: the boards draw the "Room CODE" text and the settings icon in the v7 `muted` (`#7C8390`), not the `#6B7280` the older game over boards use, which is 4.17:1 on `gray-950`. No code change: DESIGN already says so.

What it costs each screen's fit, from the boards (every line height is set on the board, so the numbers are exact for it; the build's line heights may differ by a few px):

- **Big screen, 1920×1080**: link + 24px gap add 64px to the column. 700px of the 832px play area becomes 764px, 68px spare. The column stays centred, so everything in it, Play again included, rises 32px. Nothing steps down.
- **Big screen, 1280×720, wrapped headline** (`back-big-ended-720-light`): play area 472px. Before the link 434px (28 label, 12, 96 two-line headline, 16, 206 podium, 20, 56 button), 38px spare. The link is 20px text on a 24px box with 8px above it, 32px: 466px, 6px spare. Nothing existing steps down; the link takes the step-down sizes above. With a one-line headline: 386px, 418px with the link, 54px spare.
- **Big screen, 1280×800**: area 552px. Used 402px (one line) or 450px (two lines); with the link 434px or 482px; 118px or 70px spare. Fits.
- **Big screen, 1366×768**: area 520px. Same 402px or 450px used; with the link 434px or 482px; 86px or 38px spare. Fits.
- **Big screen, 1440×900**: area 652px. Used 543px (one line, 60px headline) or 603px (two lines); with the 20px link 575px or 635px; 77px or 17px spare. Fits. A 24px link with 16px above it (the 1010-to-1079 size) would have cost 56px and overflowed a wrapped headline by 7px, which is why the 20px step starts under 1010, not under 900.
- **Player portrait 375×667, 8 players** (`back-over-p-dark`): body content 553px (581 less 28 padding). Top block 136px (16 label, 64 rank, 18, 20, three 6px gaps), two 12px gaps, Play again and link 100px (56 + 44): 553 - 136 - 24 - 100 = 293px for the list, which needs 8 x 32 + 7 x 4 = 284px. **All 8 rows still show with no inner scroll, 9px spare** (53px before the link). The list starts scrolling inside itself under 658px of screen height (593px before). Play again, which sits at the foot, rises 44px.
- **Player landscape 667×375, 8 players, voted** (`back-over-l-light`): content 345px (375 - 6 - 24). Left column: header 32 + 6 + label 16 + 6 + rank 70 + 6 + 18 + 6 + 20 = 180px, a 6px gap, then voted line 50 + link 44 + 2px + Room line 28 = 124px: 310px, 35px spare (79px before). The standings column is untouched, 8 x 34 + 7 x 4 = 300px. Play again and the voted line rise 44px.
- **Player computer 1024×640, 8 players** (`back-over-c-dark`): left column content 474px. The group was 312px (14 label, rank 114, 22, 28, the 28px gap, button 60, plus 10px gaps) and is 356px with the link, 118px spare. The standings panel is unchanged (428px of 474). The group is centred, so the rank, winner line and Play again rise 22px; the settings button stays in the footer.

## Decisions the spec does not cover

- **Link look**: the blue link role, semibold, underlined, no icon or arrow, because it is the only thing that tells a lone text link under a filled button apart from a label, and no arrow because the words are fixed and nothing leaves the product. Instead of: a gray text link (reads as a label) or a "→" as on "Show on a big screen →" (that one points to another screen of the same room; this one leaves it).
- **"Never moves Play again" read as: never changes its size, colors, place in the order or primacy; not as keeping its pixel offset.** On the three player layouts Play again is the last thing above the footer, so a link under it must lift it by the link's height (44px). On the big screen and the computer the column is centred, so it rises by half of what the link adds (32px, 32px at 720 steps to 16px, 22px). Instead of: hanging the link outside the centred group so Play again stays put, which works on the computer and at 1080 but not in portrait or landscape and not at 1280×720 with a wrapped headline.
- **Tap target**: 44px tall and the full column width on all three player layouts, computer included, since the layout is chosen by the viewport and a computer-width window can be a touch screen. The big screen has none: a 40px (24px) click box.
- **Hover** only where the device hovers; focus on every screen (a phone with a keyboard has it).
- **The "Game over" label is drawn on all three player boards**, as the built screens have it (12px uppercase portrait and landscape, 14px computer); the older boards omitted it. It is part of the fit numbers above.
- **A 20-character winner in the podium column**: 224px cannot hold it at 30px bold, so the name is drawn on one line with an ellipsis ("MAXIMILIANO WO…"), and the headline carries the full name. The spec says only that the headline name is never cut. One line keeps the fit arithmetic as it is; wrapping to two lines would add 36px to the podium and is not drawn.
- **The wrapped headline is drawn wrapped on purpose**: "MAXIMILIANO WOLFGANG" on line 1, "wins" on line 2, because the wrapped case is the one that decides the fit.
- **Rail at 1280×720** (not part of this ticket): 8 rows of 44px (32px name, 30px score, 6px padding, 4px gap) and a 116px tile with 12px between: 542px, ending 42px above the settings button, as `bot-big-long720-dark` draws its rail.
- **Own row**: the player screen boards keep the game over boards' own-row tint (dark `gray-800` with `gray-600`, light `gray-100` with `gray-400`).

## Open questions

- **Does a 20-character name wrap the headline at 1280px?** I could not measure it (no render is run on a canvas). By estimate a name of capitals such as "MAXIMILIANO WOLFGANG" is about 660px at 48px extra bold, plus " wins" about 110px, against 744px of play area (1280 - 80 - 40 - 416); a name in mixed case of the same length is about 490px and does not wrap. The board forces the wrap, so it shows the tight case either way. The build should check which 20-character names wrap before the fit tests for it are written.
- **Podium names that do not fit 224px**: the board truncates with an ellipsis. If the build wraps them instead, the 720 wrapped case loses 36px of spare and the 20px link no longer fits at 1280×720 without a further step-down. SPEC could say which.
- **Portrait slack is 9px** at 375×667 with 8 players on the board's line heights. If the build's lines run taller, the standings list scrolls inside itself at exactly 375×667, which the spec allows ("never the page") but the 8-rows-visible goal would be lost. The first thing to give up would be the 12px gap above the Play again block, not the 44px link.

## Artboards added or changed

All new, in a new row under the note "16 · Leaving after the game (ticket 123)" (x 0, y 57218, `title1`), boards at y 57498 from x 0, 80px apart. No existing board changed.

- `back-big-ended-1920-dark.dc.html`, x 0, 3020×1080: big screen, Ended, 1920×1080, dark, Classic cards. "Alex wins", 5 players, podium of 3, Play again with the link under it (24px gap), and a 1100px callout beside the frame of the link at rest, hovered and keyboard-focused in dark and light with ratios and the step-down sizes.
- `back-big-ended-720-light.dc.html`, x 3100, 1280×720: big screen, Ended, light, 8 players, 20-character winner with the headline wrapped to two lines, the link under Play again inside the play area, above the 9rem band's space.
- `back-over-p-dark.dc.html`, x 4460, 375×667: player Game over, portrait, dark, 8 players, 2nd, before voting; Play again, the link, then the Room footer with the settings button.
- `back-over-l-light.dc.html`, x 4915, 667×375: player Game over, landscape, light, 8 players, 2nd, voted ("Ready ✓ · waiting for 2 more"); the link under the voted line, above the Room line.
- `back-over-c-dark.dc.html`, x 5662, 1024×640: player Game over, computer, dark, 8 players, 2nd, before voting; the link under Play again in the 360px column, settings button in the 32px footer.
- `project/canvas.json`: the note and the five boards added to `notes`, `boards` and `order`.
