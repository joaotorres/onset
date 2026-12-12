# 214: Settings cog and room code move from the footer to the top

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
