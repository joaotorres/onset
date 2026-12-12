# 216: Player waiting room shows the hidden-scores eye once

Status: needs-triage
Kind: visual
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

Answered by the owner: 1.

Gap settled in SPEC §8 Player screen (the header paragraph) and Hide scores (What hides, The placeholder); checked against the spec changes since deploy-20261212-1515 (212's roster, 213's on-screen QR, 214's top row and 215's big screen settings button: none touches the Waiting header's score) and the open tickets' requests (212 to 215, 217 and 218: none touches the header or the hidden-score mark). Searched for the same doubled mark elsewhere: the Waiting header has two forms in the code, the portrait header and the dot, name and score row at the top of the landscape and computer panel, and the SPEC line covers both ("in every layout"); the big screen has no header score, and its waiting rail's row placeholders carry the "Scores hidden" note as their legend, a scoreboard the request does not name. Next: the design pass drops the header's score slot on the Hide scores Waiting boards, portrait, landscape and computer.

Decided: in a Hide scores room the player screen's header on Waiting has no score slot, dot and name alone in every layout, the "Scores are hidden until the game ends" line keeping its eye as the one mark, while a room without Hide scores keeps the header's 0 and every placeholder during play stays, because the owner chose option 1. Instead of: dropping the line's eye, or the header's score in every room.

Decided: design-entry v23 retires the v13 hidden-score mark in the Waiting header (Components > players/controller/_header, Hidden score's "Waiting header" row, Screens > Player screen, Waiting): in a Hide scores room the header is the dot and the name, no slot, in every layout. Instead of: asking first, since the owner's answer asked for it.
