# 213: Player waiting room shows the QR code by default where there is room

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

The player screen's waiting room shows the QR code by default, above the room code, instead of a "Show QR" button, where there is room.

In the user's screenshot (player-waiting, wide window) the right-hand panel holding the room code, "or open onset.joaotorr.es and enter the code", Copy link, Show QR and "Show on a big screen" is mostly empty space, so the QR fits without a tap. On small windows (phones, short landscape), triage decides whether to keep the current "Show QR" button or adapt it, as the user asked: whatever makes sense for the space there.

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
