# 216: Player waiting room shows the hidden-scores eye once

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

The slashed eye icon at the top right of the player screen's waiting panel looks out of place: the same icon already sits beside "Scores are hidden until the game ends" under "You're in". Show it once.

From the user's screenshot of player-waiting on a wide window, same screen as 212 to 214.

## Comments

Design gap: the eye at the top right is the header's score on Waiting, which SPEC requires: §8 Player screen says "Waiting and game over keep a header with dot, name and score. In a Hide scores room the header's score is the placeholder on Waiting", and Hide scores, What hides and The placeholder, name "its header's score on Waiting" among the numbers each replaced by a placeholder mark in the same slot (the design system draws it as the eye-off mark). The eye beside "Scores are hidden until the game ends" is the design system's Hide scores line, the design pass's. So which of the two goes is a choice SPEC makes one way today.

**Which eye goes.** On Waiting every score is 0 in every room (Play again goes straight into play, never back to Waiting), so the header's score there tells nothing in any room.

**1.** The header's score slot goes on Waiting in a Hide scores room, dot and name staying, the eye beside "Scores are hidden until the game ends" staying as the one mark; SPEC's header and Hide scores lines change to say so (recommended: the request names the top-right eye as the one out of place, and the line under "You're in" already explains it)

**2.** The header keeps its placeholder and the line loses its eye, its words alone saying it; no SPEC change, the design pass alone

**3.** The header's score goes on Waiting in every room, a 0 that tells nothing, so a Hide scores room needs no placeholder there; the line keeps its eye
