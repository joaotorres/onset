# 215: Big screen's settings button moves to the top right

Status: deployed
Kind: visual
Blocked by: 214
Priority: normal
Feature: Settings button placement
Model:
Effort:
Changelog: On the big screen the settings button now sits at the top right, as on every other screen, with the room code beside it during a game and the add-a-bot tile under it while waiting.

## Request

Deferred from 214. Big screen: the settings button moves from the bottom right to the top right, as on the player screen and every other page, in every layout (two columns and the small windows), keeping the 8-player rail fit and no page scroll.

## Spec references

- SPEC §8 Big screen (The settings button paragraph; the Scoreboard bullet; the Small windows bullet)
- SPEC §8 Settings menu (Opening it; Outside every broadcast target)
- `docs/design-system.md`: Shared: Rules added in v25 (the big screen bullets: the button, wide playing and ended, wide Waiting, small windows landscape and portrait, the menu); Shared: Rules added in v22 (the portrait and landscape bullets, as v25 amends them); Components > Settings button, Settings menu (Placement), Add-bot control (big screen); Screens > Settings button placement (Big screen), Big screen (Small windows, the parts: Room tile, Add-bot control; Settings button at the top right; the Fit tables); boards `cog-big-wait720-dark`, `cog-big-play720-light`, `cog-small-wait-p-dark`, `cog-small-play-l-light`

## Scope

The big screen only (`/games/:code`): `app/views/games/show.html.erb`, the settings partial's big screen variant (`app/views/layouts/_settings.html.erb`), the room tile and add-bot tile's width or place where the button now sits (`games/_room_tile`, `games/_add_bot`) and the small-window rules in `app/assets/tailwind/application.css` (Big screen, small windows).

- Wide layout (1280×720 and up): the 56×56 radius-16 bordered button moves from the bottom right to the top right, 40px in from the top and the right, size and look unchanged
  - Playing and ended: the room tile sits beside the button, top-aligned to it, 344px wide (416 − 56 − 16); the rail's height and every row size are unchanged. At 1280×720 in light the tile's host line runs at 18px and truncates with an ellipsis
  - Waiting: the add-bot tile sits under the button at the rail's full 416px, 16px below it, so the rail starts 72px lower; the rail's row sizes and their height steps are unchanged
  - The menu opens below the button, its right edge on the button's, 12px under it (`top-full mt-3`, its top at y 108 at 1280×720), replacing `bottom-full mb-3`
- Small windows (under 1280px wide or 720px tall): the button keeps its step's size (44×44 P1, 56×56 P2, 36×36 L1, 56×56 L2 and L3) and moves to the top right at the page padding
  - Portrait (P1, P2): the v22 footer row (the room tile, or the add-bot control while waiting, and the button) moves from the foot to the top, above the Players section, the first thing on the screen, at the same height (44px P1, 56px P2) and gap (12px, 16px)
  - Landscape (L1, L2, L3): the button heads the right column; the room tile sits beside it, top-aligned, at 180px on L1, 224px on L2 and 256px on L3; while waiting the add-bot control sits under the button. The aside's `padding-bottom: calc(var(--sw-button) + 8px)` goes
  - The menu opens below the button, its right edge on the button's, 8px under it (top at 64px on P1, 56px on L1), replacing the `margin-bottom: 8px` and the 12px-from-the-window's-right offset; it overlays the board and moves nothing
- The button and its menu stay outside every broadcast target (`#room_tile`, `#scoreboard`, `#board`, `#announcement`), as today, so a room update never closes or resets the menu; the room tile's narrower width comes from CSS or a wrapper outside the target, never from markup that differs per viewer
- Update the comments that describe the bottom-right corner (the partial's variant comment, `show.html.erb`, the small-window block's header in `application.css`)

Must not touch: the player screen and its settings variant (ticket 214), the pressed and pending looks (219), the menu's contents, width and close behaviour, the wide main column (hero, pills, Start game, deck line, board, band) and its Fit sizes, the rail's row sizes and height steps, the room tile's and add-bot tile's contents.

## Acceptance criteria

- At 1280×720, 1366×768, 1280×800, 1440×900, 1280×1024 and 1920×1080, waiting, playing and ended: the settings button ("Settings") is 56×56, its top 40px from the window's top and its right edge 40px from the window's right (±1)
- Playing and ended at those windows: the room tile is 344px wide (±1), its top aligned with the button's top (±1), its right edge 16px left of the button; with 8 players every scoreboard row shows in full, inside the window, and nothing in the rail overlaps the button
- Waiting at those windows, with 8 players (3 bots): the add-bot tile is 416px wide, its top 16px under the button's bottom (±1); the last scoreboard row ends inside the window's bottom padding (1280×720 and 1280×800 included) and no page scroll
- At 1280×720 in light, ended or playing, the room tile's host line does not wrap and ends in an ellipsis if it overflows
- The menu opens below the button, right-aligned to it, its top 12px under the button's bottom (y 108 at 1280×720), in every state
- Small windows at 375×667 and 390×844 (P1), 768×1024 (P2), 667×375 and 640×360 (L1), 1280×600 (L2) and 1024×768 (L3), waiting, playing and ended: the button is at the top right at its step's size, its top and right at the page padding; nothing overlaps it; no page scroll with 8 players of 20-character names and 18 cards
- Portrait: the room tile (playing, ended) or the add-bot control (waiting) and the button share the first row, above the Players heading; the Players scoreboard follows under it
- Landscape: the button heads the right column; playing and ended the room tile sits beside it, 180px wide on L1, 224px on L2, 256px on L3 (±1), top-aligned; waiting the add-bot control sits under it; the column has no empty space reserved at its foot
- Small windows: the menu opens below the button, its right edge on the button's, 8px under it (top 64px at 375×667, 56px at 667×375); at 640×360 the whole menu is inside the window
- With the menu open on the big screen, a room update (a join, a claim) leaves it open (existing behaviour, kept)

## Verification

`bin/test-all && bundle exec standardrb`

Write first: rewrite `spec/system/big_screen_theme/button_spec.rb` and `menu_spec.rb` for the top-right button and the menu below it, and `spec/system/big_screen_small/settings_spec.rb` for the top-right place at each step and the menu 8px below; add the room tile's 344px width beside the button and the waiting add-bot tile under it at the wide windows, and the landscape room tile widths and portrait top row on small windows (in the existing `big_screen_theme/rail_fit_*` and `big_screen_small/*` files, or new ones split by `describe` to keep each under 8 s); then update every rail fit and small-window spec that measures against the bottom-right button or the footer row (`rail_fit_720_spec.rb`, `rail_fit_1280_spec.rb`, `rail_fit_play_spec.rb`, `big_screen_small/layout_spec.rb`, `waiting_spec.rb`, `waiting_controls_spec.rb` among them).

## Out of scope

- The player screen's top row and its settings button (ticket 214)
- The pressed and pending looks on the settings button and the menu (219)
- Any change to the menu's contents, width or close behaviour
- The landing, join page, How to play, stats and form pages, whose button is already at the top right
- Resizing the rail's rows, the hero, the pills or the board to win back the 72px the waiting rail moves down

## Comments

Design gap: SPEC places the button where the request moves it from. §8 Settings menu, Opening it, says "on the big screen it stays at the bottom right, under the rail, its 8-player fit and small-window layouts being built around that corner (ticket 214)", and §8 Big screen, Scoreboard, says "With 8 players every row shows in full and the rail ends above the settings button", waiting, playing and ended. The big screen's top right already holds the deck line while playing and the rail's room tile once play starts (§8 Big screen), and its small-window layouts (ticket 205) are still marked exploring on the canvas.

**Where the big screen's settings button goes.**

**1.** The top right in every layout, the two columns and the small windows alike, as on the player screen and every other page; the design pass places it against the rail's room tile and the deck line, and refits the 8-player rail and the small-window layouts, which keep no page scroll and the Fit rules; SPEC's Settings menu and Scoreboard lines change to say so (recommended: what the request asks, one place for the button on every screen)

**2.** The top right in the two-column layout only (1280×720 and up); small windows keep it where ticket 205 put it until their layouts leave exploring

**3.** Kept at the bottom right, as 214 decided; 215 closes as wontfix

Answered by the owner: 1.

Gap settled in SPEC §8 Big screen (a new The settings button paragraph, the Scoreboard and Small windows bullets) and §8 Settings menu (Opening it); checked against the spec changes since deploy-20261212-1515 (212's roster, 213's on-screen QR and 214's player-screen top row: none touches the big screen, and 214's line keeping the big screen's button at the bottom right is the one this replaces, by the owner's answer) and the open tickets' requests (216 to 218 are the player screen's waiting room; none moves the big screen's button, rail or room tile). Next: the design pass places the button at the top right of every big screen layout and refits the rail and the small windows around it.

Decided: the big screen's settings button sits at the top right in every state and layout, the two columns and the small windows alike, and how it shares the corner with the room tile, the deck line and the right column is left to the design pass under the existing fit rules, because the owner chose option 1 and where it sits beside its neighbours is how it looks. Instead of: the two-column layout only, or keeping it at the bottom right.

Decided: held for the next round, its brief folder 20261212-212-213-216-217-218, because the big screen's button in the two columns and the small windows, waiting, playing and ended, needs more boards than the 2 left in a 6-board round after 212 and 213, over the 6-board round. Instead of: briefing it in this round, over the cap.

Decided: held for the next round, its brief folder 20261212-214, because 214 alone takes 9 boards (Waiting, play and game over in portrait, landscape and computer), over the 6-board round. Instead of: briefing it with 214, over the cap.

Decided: brief 20261212-215-219 draws 4 new boards for the button's place (cog-big-wait720-dark, cog-big-play720-light, cog-small-wait-p-dark, cog-small-play-l-light), copied from lvl-big-720-dark, deck-big-waiting-light, small-big-waiting-p-dark, small-big-noset-l-light and small-big-menu-l-dark, and leaves every built big screen board as it is, the code the truth for the parts the brief does not touch (hero, pills, band, cards, podium), because the move changes only the corner and what makes room for it, and the boards last changed with builds 206 to 209 match the corner as built. The small-big-* boards are marked exploring in the handoff doc, but tickets 206 to 209 built and deployed them, so no unfinished design work is at risk. Instead of: redrawing the built big screen boards from the code first.

Decided: design entry v25 (return 20261212-215-219) retires the big screen's bottom-right settings button and the rules built on it: Shared: Rules added in v22 (the portrait footer row at the foot, the settings button at the landscape column's foot, the menu 8px above the button), Components > Settings button (big screen place), Settings menu, Placement (`mb-3` above a corner button), Add-bot control (big screen tile at the rail's top, now under the button) and Screens > Settings button placement (big screen, small windows) and Big screen (the room tile and add-bot parts, the 1280×800 clearance above the button), because ticket 215's request and SPEC §8 Big screen, The settings button put the button at the top right in every layout and leave how it shares the corner to the design pass. Instead of: keeping the bottom-right rules beside the new ones.

Triage: design pass v25 (7fc2a55) covers this ticket, with no Design proposes, conflicts or question lines; SPEC already says what v25 draws (§8 Big screen, The settings button, Scoreboard, Small windows; §8 Settings menu, Opening it), so no spec change. Checked against the spec changes since deploy-20261212-1515 (212, 213, 214, 216, 217, 219: none places the big screen's button, rail or room tile; 219's pressed look on the button is independent of its place) and the open tickets' requests (210 and 211 reword other big screen lines; none moves the button).

Decided: no spec change, SPEC §8 Big screen, The settings button and §8 Settings menu, Opening it already covering the move as v25 draws it, because triage c2718c5 settled the gap and v25 stays within it. Instead of: restating v25's sizes in SPEC.

Decided: blocked by 214, because both change the `look` hash and the variant comment in `layouts/_settings.html.erb` (214 the player screen variant's menu place, this one the big screen's), so building them one at a time keeps the partial changed once at a time. Instead of: building it in parallel with 214.

Decided: the room tile's narrower width and the add-bot tile's place come from CSS or a wrapper outside `#room_tile`, never from markup that differs per viewer, because `#room_tile` is a shared broadcast target (SPEC §7) and the button must stay outside it. Instead of: rendering the button inside the room tile.

Decided: Priority normal, Feature "Settings button placement" (214's), Model empty (a visual layout change), no Security, because the owner chose this move for the big screen (option 1 above), so it is not low-priority polish of a follow-up, and it touches no auth or privacy. Instead of: low priority as a Deferred follow-up.

Decided: the wide room tile's 344px width and the add-bot tile's 72px drop come from `mr-18` on `[data-room-panel]` and `mt-18` on `[data-add-bot]`, markup the same for every viewer, and the small windows' places from `:has()` rules on `#room_tile` in application.css that reset those margins, because the broadcast replaces `#room_tile`'s contents whole and a margin inside it is the one place that survives each replace without a wrapper. Instead of: a wrapper element around `#room_tile` in show.html.erb.

Decided: the new small-window tests sit in top_row_spec.rb (split from layout_spec.rb) and menu_spec.rb (split from settings_spec.rb), because both files went over the 8 s limit with them. Instead of: keeping each in its first file.
