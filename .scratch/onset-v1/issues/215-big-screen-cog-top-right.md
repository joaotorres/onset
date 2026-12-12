# 215: Big screen's settings button moves to the top right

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

Deferred from 214. Big screen: the settings button moves from the bottom right to the top right, as on the player screen and every other page, in every layout (two columns and the small windows), keeping the 8-player rail fit and no page scroll.

## Comments

Design gap: SPEC places the button where the request moves it from. §8 Settings menu, Opening it, says "on the big screen it stays at the bottom right, under the rail, its 8-player fit and small-window layouts being built around that corner (ticket 214)", and §8 Big screen, Scoreboard, says "With 8 players every row shows in full and the rail ends above the settings button", waiting, playing and ended. The big screen's top right already holds the deck line while playing and the rail's room tile once play starts (§8 Big screen), and its small-window layouts (ticket 205) are still marked exploring on the canvas.

**Where the big screen's settings button goes.**

**1.** The top right in every layout, the two columns and the small windows alike, as on the player screen and every other page; the design pass places it against the rail's room tile and the deck line, and refits the 8-player rail and the small-window layouts, which keep no page scroll and the Fit rules; SPEC's Settings menu and Scoreboard lines change to say so (recommended: what the request asks, one place for the button on every screen)

**2.** The top right in the two-column layout only (1280×720 and up); small windows keep it where ticket 205 put it until their layouts leave exploring

**3.** Kept at the bottom right, as 214 decided; 215 closes as wontfix
