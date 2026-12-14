# 213: Player waiting room shows the QR code by default where there is room

Status: deployed
Kind: visual
Blocked by: 212
Priority: normal
Feature: Waiting room
Model:
Effort:
Changelog: On a computer window 720px tall or more, the waiting screen shows the QR code above the room code, with no Show QR button to tap.

## Request

The player screen's waiting room shows the QR code by default, above the room code, instead of a "Show QR" button, where there is room.

In the user's screenshot (player-waiting, wide window) the right-hand panel holding the room code, "or open onset.joaotorr.es and enter the code", Copy link, Show QR and "Show on a big screen" is mostly empty space, so the QR fits without a tap. On small windows (phones, short landscape), triage decides whether to keep the current "Show QR" button or adapt it, as the user asked: whatever makes sense for the space there.

## Spec references

- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", state 1 Waiting, the invite's bullets "The QR on screen" and "Show QR", and the no-page-scroll paragraph after them ("With 8 players and the invite...")
- `SPEC.md` "## Shared: 10. Cards and visual system", the QR codes line (dark modules on a white tile); "## Shared: 17. Telemetry", Custom events, the `invite_shared` row (`qr` only when Show QR opens)
- `docs/design-system.md` "## Shared: Rules added in v23", the QR on screen bullet (ticket 213); "## Components" > "### players/controller/_invite" and "### players/controller/_qr_sheet", their v23 sentences; "## Screens" > "### Player screen, Waiting (tickets 10, 47, 48)", the "Waiting in one numbered column (v23...)" bullet; boards `roster-wait-c8-tall-light` (QR on screen) and `roster-wait-c8-dark` (1024×640, Show QR kept)
- The v23 changelog entry for ticket 213

## Scope

- `app/views/players/controller/_invite.html.erb`: add the on-screen QR tile above the room code, shown only in the computer layout on a window 1024px wide and 720px tall and up, chosen by CSS media query alone (a new Tailwind custom variant beside the existing `h-under-*` ones, `(min-width: 1024px) and (min-height: 720px)`), never by measuring the page or by script. The tile: white, 12px padding, radius 12, 200px square holding 176px of modules from `join_qr_svg` (the join page URL, as the sheet and the big screen encode), centred, 22px above the room code; light adds the 1px `gray-200` inset edge (the existing `light:shadow-[inset_0_0_0_1px_var(--color-gray-200)]`). The tile is `role="img"` with the accessible name "QR code to join room CODE" (the room's code); the SVG inside is hidden from assistive tech. 176px at every height from 720px up, not growing
- On those windows Show QR is not shown (`display: none`, so it is neither seen nor reachable by keyboard) and Copy link (or Share link) alone spans the invite's width. Below 720px tall in the computer layout (1024×640 included), and in portrait and landscape, the tile is `display: none` and the invite is as built: Copy link and Show QR side by side, Show QR opening `_qr_sheet`
- `_qr_sheet` stays in the markup (the `invite` controller's `sheet` target) on every window; nothing opens it where the QR is on screen. The `invite` Stimulus controller is unchanged: `invite_shared` with `qr` still fires only from Show QR, so nothing fires for the on-screen QR
- `app/views/players/_controller_status.html.erb`, the Waiting branch, only as far as the invite column needs to hold the taller invite on computer: the QR stack (tile, code and address, Copy link, the big screen link) fits the invite panel at 1024×720 (v23: 435px of 496px) and the roster beside it keeps the rows v23 names
- A room update re-renders `#controller_status`: the tile comes back with it, as the invite does
- Must not touch: the roster (ticket 212), the top row and footer (214), the header (216), the bot rows and level control (217), the add-bot buttons (218), the pressed and pending looks and `active:scale-95` (219), the big screen's join hero, the sheet's own look

## Acceptance criteria

- At 1024×720, 1280×800 and 1920×1080, on every player's Waiting screen, the invite shows the QR tile above the room code: visible, 200px square, its QR 176px, white, centred, encoding the join page URL; there is no visible Show QR button, and Copy link (or Share link) spans the invite's width
- At 1024×640, 1024×719, 375×667 and 667×375 the on-screen tile is not visible and Show QR is, side by side with Copy link, and opens the sheet as today
- Resizing an open page across 720px tall (1024×640 to 1024×720 and back) swaps the tile and Show QR with no reload
- The tile is announced as an image named "QR code to join room CODE" with the room's code; where it is hidden it is not in the accessibility tree, and where Show QR is hidden it is not reachable by Tab
- Loading the Waiting screen where the QR is on screen sends no `invite_shared` event; Show QR on a shorter window still sends `invite_shared` with `qr`
- With 8 players, on the host's screen with 3 bots and both option lines, there is no page scroll at 1024×720 and 1280×800, the whole QR tile, Copy link and the big screen link inside the viewport; at 1280×800 all 8 roster rows show with no scroll inside the roster
- In the light theme the tile carries the 1px `gray-200` inset edge; in dark it is the plain white tile on the `gray-900` panel
- The tile survives a room update (someone joins or votes) on a 1280×800 window

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- `spec/requests/games/waiting_spec.rb`: the invite in `#controller_status` holds the on-screen tile, `role="img"` named "QR code to join room CODE", with an SVG, beside Show QR and the sheet's dialog, which stay in the markup
- A new system spec file under `spec/system/waiting_invite/` (the "waiting invite" shared context): at 1024×720 and 1280×800 the tile is visible and Show QR is not; at 1024×640, 375×667 and 667×375 the reverse; one page resized from 1024×640 to 1024×720 and back swaps them; no `invite_shared` call on load at 1280×800 (record `window.jtTrack` calls with the helper in `spec/support/system/telemetry.rb`)
- A fit case with 8 players, host, 3 bots and both option lines at 1024×720 and 1280×800: no page scroll, the tile, Copy link and the big screen link inside the viewport, and at 1280×800 the roster's `scrollHeight` not over its `clientHeight`. `spec/system/waiting_invite/eight_players_spec.rb` and `qr_sheet_spec.rb` must still pass unchanged
- Keep each spec file under 8 s: add a new file rather than growing one past it

## Out of scope

- The QR on screen in portrait, landscape or computer windows under 720px tall
- A QR larger than 176px on taller windows, or a QR that steps by height
- A new telemetry event for the on-screen QR
- Restyling Copy link, Show QR or the sheet, and the pressed and pending looks (ticket 219)
- The roster, the top row, the header, the bot rows, the add-bot row (tickets 212, 214, 216, 217, 218)
- The big screen's join hero

## Comments

Design gap: SPEC §8 Player screen, state 1 Waiting, the invite's Show QR bullet, says "The QR stays behind this tap so the waiting screen fits without it", so it rules out a QR shown by default, and names no window where there is room for one. The layout is chosen by the viewport alone, so "where there is room" needs a rule the page knows without measuring: the design system's computer Waiting has 2px spare at 1024×640 with 8 players.

**Where the QR shows without a tap.**

**1.** The computer layout (1024px wide and up) on windows tall enough for it, the design pass naming the height; shorter computer windows, portrait and landscape keep Show QR and its sheet as today (recommended: a phone is what scans, so the phone's own QR is rarely needed, and the 1024×640 column has no room)

**2.** The computer layout at every height, the QR shrinking with the window down to 160px, the floor the big screen keeps so a phone still scans it

**3.** Every layout where the window's height allows, phones in portrait and landscape included, each with a threshold the design pass names

**Show QR where the QR already shows.**

**4.** Gone: the QR is on screen, and a phone scans the 160px and up tile (recommended)

**5.** Kept, opening the larger sheet as today, for a phone held further away

Gap settled in SPEC §8 Player screen, state 1 Waiting, the invite's new "The QR on screen" bullet, its Show QR bullet and the no-page-scroll line; checked against the spec changes since deploy-20261212-1515 (212's roster, same screen: the computer layout keeps the roster and the invite side by side, so the QR in the invite column does not compete with the rows, and the spec says it never makes the roster scroll) and the open tickets' requests (214 moves the footer's "Room CODE", not the invite's room code: no conflict). Next: the design pass draws it and names the height.

Decided: the QR shows without a tap in the computer layout (1024px wide and up) only, from a window height the design pass names, chosen by the window's size alone; shorter computer windows (1024×640 among them), portrait and landscape keep Show QR and its sheet, because the request leaves small windows to triage, a phone is what scans so its own QR is rarely needed, and the 1024×640 Waiting has 2px spare. Instead of: the QR at every computer height shrinking to 160px, or on phones too where the height allows.

Decided: where the QR is on screen there is no Show QR button and no sheet, and no `invite_shared` event for it since nothing is tapped, because the QR is already there at 160px or more, the size the big screen keeps for a phone to scan. Instead of: keeping Show QR beside it for the larger sheet.

Decided: design-entry v23 changes the v2 `_invite` and `_qr_sheet` rules on computer windows 720px tall and up: the QR on screen (176px on a 200px tile) above the room code, no Show QR and no sheet, Copy link alone spanning the invite, the height SPEC left to the design pass set at 720px (61px spare at 1024×720; nothing of 160px fits at 640). Instead of: asking first, since the request and the triage answer asked for it.

Triage: design pass v23 (fed7881) covers this ticket, with no Design proposes, conflicts or questions left; v24 (8b379a9, the top row) and v25 (7fc2a55, tap feedback) leave the QR rule as it stands. The spec change is 6747020; the spec changes since deploy-20261212-1515 (212, 214, 215, 216, 217, 219) and the open tickets' requests do not conflict with it. Ready.

Decided: the tile and Show QR are both in the markup and a CSS media query (1024px wide and 720px tall and up) shows one or the other, because SPEC has the layout chosen by the window's size alone and a resize then swaps them with no reload or script. Instead of: a Stimulus check of the window height, or rendering only one of them server-side.

Decided: blocked by 212, because v23's fit (the rows shown at 1024×720 and 1280×800 beside the taller invite) assumes 212's one-column roster that scrolls inside itself, and both edit the same Waiting branch. Instead of: building both in either order against the two-column roster.

Decided: the sheet stays in the markup on every window and `invite_shared` keeps firing only from Show QR, so the on-screen QR sends nothing, because SPEC says nothing is tapped and the `invite` controller needs no change. Instead of: a new event for the QR being seen.

Decided: the fit spec checks the QR stack fits the invite panel (no overflow) instead of all 8 host rows showing at 1280×800 with 3 bots and both option lines, because the roster is 28px short there today whatever the invite holds (the invite sits beside it and takes no height from it) and v23's fit counts on 214's top row and 218's 36px add-bot row, both outside this ticket's scope; `eight_players_tall_spec.rb` still checks all 8 rows of a guest's room at 1280×800. Instead of: shrinking the roster column's parts here.

Decided: the "waiting invite with a pointer and no Web Share" shared context opens a 1400×700 window, so `qr_sheet_spec.rb` and `copy_link_spec.rb` run unchanged where Show QR shows; the suite's default 1400×1400 is now a window with the QR on screen. Instead of: editing those spec files.

Deferred: On the host's player screen Waiting at 1280×800, with 8 players (the host and 3 bots among them) and both option lines, all 8 roster rows show with no scroll inside the roster, as 213's criterion and DESIGN v23's fit ask; 213 left it until 214's top row and 218's 36px add-bot row were built, and both now are, but no spec checks it (`spec/system/waiting_invite/qr_on_screen_fit_spec.rb` checks only the invite, `eight_players_tall_spec.rb` a guest's room). Add the check beside `eight_players_tall_spec.rb` and, if the roster still falls short, trim the roster column's parts within DESIGN v23 until it fits, keeping no page scroll at 1024×720 and 1280×800. Filed as 223.

Deferred (minor): Two system specs redefine a helper instead of sharing it, against CLAUDE.md Testing ("never as a second copy"): `spec/system/waiting_invite/qr_on_screen_spec.rb:34` copies `style(selector, property)` from the "theme" shared context (`spec/support/system/theme.rb:69`), so it should include that context; and `spec/system/bots/host_player_screen_spec.rb:9` and `spec/system/bots/host_player_screen_fit_spec.rb:9` (split for 218) both define `row`, the add-bot group's selector, which should move into a shared context in `spec/support/system/`. Filed as 224.
