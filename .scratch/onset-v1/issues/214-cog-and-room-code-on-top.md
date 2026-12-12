# 214: Settings cog and room code move from the footer to the top

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

The settings cog and the room code move from the footer to the top of the screen, the cog at top right as convention has it.

Triage decides whether the room code goes top middle or top right beside the cog, and whether the same placement applies to the app's other screens (the user expects it could: big screen, landing and content pages each carry the cog today).

## Comments

Design gap: SPEC §8 Player screen says "A strip of the player's color across the top, "Room CODE" footer", and its Deck bullet puts that footer directly under the deck line in the computer layout during play, centred on the board, so SPEC places the room code where the request moves it from. Where the settings button sits is the design pass's (SPEC §8 Settings menu, Opening it), and the landing, join page, How to play, stats and form pages already carry it at the top right (design system, Settings button placement): only the player screen and the big screen have it at the bottom.

**The room code at the top of the player screen.** The footer holds only the code and the settings button, so moving both removes it and gives its height to the body; in portrait during play the new top row sits above the scoreboard, with 8 players and 18 cards still fitting 375×667.

**1.** One top row in every state and layout, under the color strip, the settings button at its right end and the room code in it, the footer gone; whether the code is centred or sits beside the button left to the design pass (recommended: where it sits in the row is how it looks, and the footer's height pays for the row)

**2.** As 1, the room code centred in the row

**3.** As 1, the room code at the right beside the settings button

**Other screens.**

**4.** The player screen only; the big screen keeps its settings button bottom right and its room tile in the rail (recommended: the big screen's top right holds the deck line and the rail's room tile, and its small-window layouts from ticket 205 are still marked exploring on the canvas)

**5.** The player screen and the big screen, the big screen's settings button moving to the top right too

Gap settled in SPEC §8 Player screen (the new Top row paragraph, the Deck bullet), §8 Settings menu (Opening it) and §10 Visual system (the muted text list); checked against the spec changes since deploy-20261212-1515 (212's roster and 213's on-screen QR, same screen: both sit in the waiting body, and 213's QR sits above the invite's own room code, not the footer's, so the top row takes neither's room) and the open tickets' requests (none moves the footer, the settings button or the room code). Next: the design pass draws the top row in every state and layout.

Decided: on the player screen "Room CODE" and the settings button move to one top row under the color strip in every state and layout, the button at the top right, and the footer goes; whether the code is centred or beside the button, and whether in landscape and computer during play the row spans the screen or only the right-hand column's top, are left to the design pass, because the request left the code's place to triage and where something sits in a row is how it looks, while a full-width row in landscape would cost the board height the footer never took. Instead of: the code fixed centred, or fixed beside the button.

Decided: the big screen keeps its settings button bottom right, under the rail, and its room tile in the rail; the landing, join page, How to play, stats and form pages already have it top right, so the move applies to the player screen alone, because the big screen's top right holds the deck line and the rail's room tile, and its 8-player rail fit (tickets 67, 71) and small-window layouts (ticket 205) were built around the bottom-right corner, a refit of every big screen layout that is a ticket of its own. Instead of: moving the big screen's button to the top right in this ticket.

Decided: the big screen's move is filed as a follow-up of its own (Deferred below), because the request expected the placement could apply there too and filing is undone with wontfix. Instead of: dropping it.

Decided: held for the next round, its brief folder 20261212-212-213-216-217-218, because the top row in every state and layout needs 9 boards (Waiting, play and game over in portrait, landscape and computer), over the 6-board round once 212 and 213 take 4. That round's Waiting boards keep the "Room CODE" footer as built, for this ticket to move. Instead of: briefing it in this round, over the cap.

Decided: the built player screen boards `deck-play-p8-dark`, `deck-play-l-light`, `deck-play-c-dark`, `back-over-p-dark`, `back-over-l-light` and `back-over-c-dark` are left as they are and copied into new `top-*` boards, the code being the truth for the parts the brief does not touch, because the footer they draw has not changed since build 46 (2026-11-19, before v14 and v15 drew them) and no ticket since changed the parts this brief moves. Instead of: redrawing them from the code first.

Decided: the Waiting boards are copied from the unbuilt `roster-wait-p8-dark`, `roster-wait-l7-light` and `roster-wait-c8-dark` (tickets 212, 213, 216, 217, 218, exploring) into new boards, never edited, because their bodies are the design those tickets build and this ticket only moves the footer they draw as built. Instead of: drawing Waiting from the built `bot-waiting-*` boards, which v23 replaces.

Deferred: Big screen: the settings button moves from the bottom right to the top right, as on the player screen and every other page, in every layout (two columns and the small windows), keeping the 8-player rail fit and no page scroll. Filed as 215.

Design question: with the settings button at the top right the portrait menu runs 42px to 332px during play and SET! sits at 503px to 607px, so SPEC §8 Settings menu, "The game carries on under it", saying "on the portrait player screen it covers SET! until it is closed", no longer holds. A tap on SET! while the menu is open is already settled by "Closing it" (a tap outside only closes the menu and never reaches what it lands on); the design tool recommends keeping that, so the SPEC sentence needs rewording only. SPEC §8 Leaving after the game's "the link sits under the last thing above the footer" is stale the same way.

Decided: design-entry v24 takes the return as drawn: "Room CODE" and the settings button sit beside each other at the top right, at the right end of the name header on portrait and computer Waiting and Game over (no row of their own, so the body gains the footer's height instead of the row taking it), in a 28px row under the strip during play in portrait, in a 32px row across the whole top during play on computer, and at the top of the right-hand column in landscape; the header's score moves from the header's right end to right after the name; the computer play button grows from 40×28 to 40×32; the rules changed are v6, v7, v8, v14, v15 and v23's footer lines, Components > Settings button, Settings menu (Placement), Deck level line and Screens > Settings button placement, because the Request and the settled gap moved the footer to the top and left the code's place and the row's width to the design pass, the canvas's 9 boards match the return, and the computer play row spans the screen since over the side column only it would leave 546px for the column's 562px. Instead of: a centred code, or a row over the right-hand column only on computer during play. Triage checks SPEC's "the row takes the height the footer had": on Waiting and Game over in portrait and computer the row takes none.
