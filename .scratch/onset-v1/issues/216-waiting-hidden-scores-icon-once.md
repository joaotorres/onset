# 216: Player waiting room shows the hidden-scores eye once

Status: deployed
Kind: visual
Blocked by: 212
Priority: normal
Feature: Waiting room
Model:
Effort:
Changelog: In a room with hidden scores, the waiting screen shows the hidden-scores eye once, beside the line that explains it, not again next to your name.

## Request

The slashed eye icon at the top right of the player screen's waiting panel looks out of place: the same icon already sits beside "Scores are hidden until the game ends" under "You're in". Show it once.

From the user's screenshot of player-waiting on a wide window, same screen as 212 to 214.

## Spec references

- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", the opening paragraph ("In a Hide scores room the header on Waiting has no score slot, dot and name alone, in every layout...")
- `SPEC.md` "## Hide scores", the What hides and The placeholder bullets (the Waiting header's score goes, slot and all; every placeholder during play stays)
- `docs/design-system.md` "## Shared: Rules added in v23", the Waiting header bullet (ticket 216); "## Components" > "### players/controller/_header", its v23 sentence, and "### Hidden score", the retired "Waiting header" row; "## Screens" > "### Player screen, Waiting (tickets 10, 47, 48)", the Hide scores bullet's v23 note and the "Waiting in one numbered column" bullet
- The v23 changelog entry for ticket 216; boards `roster-wait-p8-dark`, `roster-wait-l7-light`, `roster-wait-c8-dark` (header with no score), `roster-wait-c8-tall-light` and `roster-wait-p4-guest-light` (header score 0)

## Scope

The player screen's Waiting header, in its two forms:

- The portrait header (the `players/controller/_header` partial, rendered on Waiting and Game over): in a room whose scores are hidden (`Game#scores_visible?` false, which on this partial means Waiting in a Hide scores room) the score group renders nothing, neither the "Score" label nor the hidden-score mark, and keeps no space: the header is the dot and the name, its height the name's line. With scores visible (any room on Game over, a room without Hide scores on Waiting) the label and the number render exactly as today
- The dot, name and score row at the top of the Waiting panel in landscape and computer (the Waiting branch of `players/_controller_status`): the same, the score span rendered only when `scores_visible?`, the name keeping `flex-1` and its ellipsis; a room without Hide scores keeps its 0 at 22px landscape, 28px computer
- The "Scores are hidden until the game ends" line under "You're in" keeps its eye-off mark, untouched
- Must not touch: the roster, its numbers and scroll box (212), the invite and QR (213), the top row and footer, and the score's move to after the name (214), the bot rows and level control (217), the add-bot buttons (218), the pressed and pending looks (219), every placeholder during play (the player scoreboard, the big screen's rail, the Set found and locked-out panels), the `players/hidden_score` partial itself, Game over

## Acceptance criteria

- In a Hide scores room, on Waiting, the player screen shows exactly one eye-off mark: the decorative one beside "Scores are hidden until the game ends", so no "Score hidden" image is left on the screen; the header (portrait) and the panel's top row (landscape and computer) show the dot and the name with no score, no "Score" label and no mark
- In a room without Hide scores, on Waiting, the header shows "Score" and 0 (portrait) and the top row its 0 (landscape and computer), as today
- On Game over, in a Hide scores room as in any other, the header shows the real score, as today
- The page source of a Hide scores Waiting screen carries no score number and no "Score hidden" mark in the header (SPEC Hide scores, Never in the page, still holds)
- The Waiting screen still has no page scroll in a Hide scores room with 8 players at 375×667, 667×375 and 1024×640
- In landscape and computer the name with no score after it still truncates with an ellipsis at 20 characters and never overflows the panel

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- `spec/requests/hide_scores_spec.rb`, "the player screen while waiting" (it now expects the header's mark: rewrite it): `#controller_status` carries exactly one `[data-hidden-score]`, inside the `[data-option-line]` Hide scores line, and no `[role=img][aria-label='Score hidden']`; the header has no "Score" text; the landscape and computer top row (the row with the dot and name before "You're in") has no `[data-score]` and no number
- A request case for a room without Hide scores: Waiting's header shows "Score" and 0, and the top row its 0
- The existing Game over cases in the same file (header shows the real score) must still pass
- Keep each spec file under 8 s: add a new file rather than growing one past it

## Out of scope

- Dropping the header's 0 in rooms without Hide scores, or the header's score anywhere on Game over
- Moving the score after the name, or "Room CODE" and the settings button into the header (ticket 214)
- Any change to the Hide scores line, its wording or its mark
- Placeholders during play and on the big screen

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

Triage: design pass v23 (fed7881) covers this ticket, its return with no Design proposes, conflicts or questions for it; v24 (8b379a9, the top row, ticket 214, which is blocked by this one) and v25 (7fc2a55) leave the Waiting header's Hide scores rule as it stands. The spec change is 199372a, checked against the open tickets then; the spec commits since (217, 219, 214) keep its lines. Searched for the same doubled mark: the portrait header partial and the landscape and computer panel's top row are the two places, both in scope; the big screen has no header score. Ready.

Decided: the "Score" label goes with the mark, the header keeping no space for either, because v23 says "no score slot and no space kept for one" and a label over nothing would read as a missing number. Instead of: keeping the label, or an empty slot holding the header's height.

Decided: blocked by 212, because both change the Waiting branch of the player screen's status partial (212 the roster's flex columns, this the panel's top row) and one at a time keeps a worktree build from colliding, as 213 does. Instead of: building in parallel with 212.

Decided: Priority normal, Feature "Waiting room" (212 and 213 on the same screen), Model empty (a small view change), no Security, because it is the user's own request about a screen they see, and it touches no auth or privacy (it shows less, never more). Instead of: low as polish.
