# 213: Player waiting room shows the QR code by default where there is room

Status: needs-triage
Kind: visual
Design gap: yes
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
