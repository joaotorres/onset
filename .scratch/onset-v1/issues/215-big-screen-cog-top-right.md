# 215: Big screen's settings button moves to the top right

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 214. Big screen: the settings button moves from the bottom right to the top right, as on the player screen and every other page, in every layout (two columns and the small windows), keeping the 8-player rail fit and no page scroll.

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