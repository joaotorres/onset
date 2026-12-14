# 212: Player waiting room lists players one under another, numbered

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Waiting room
Model:
Effort:
Changelog: The waiting room on your phone lists players one under another, numbered, and scrolls the list when there are too many to fit.

## Request

The player screen's waiting room lists players one under another, numbered, so the count is plain at a glance.

From the user's screenshot of player-waiting on a wide window (about 1900 wide): Easy bot and Joao sit side by side on one row, with the bot's ready mark, level meter and remove control between them, so it reads as one line and the count is not obvious. Each player gets a row of their own, with a number before the name (1, 2, 3...), keeping the existing per-player parts (color dot, name, "you", bot mark, ready mark, level control, remove).

## Spec references

- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", state 1 Waiting: the roster paragraph ("The **roster** lists one player per row...") and the no-page-scroll paragraph ("With 8 players and the invite...")
- `docs/design-system.md` "## Shared: Rules added in v23", the first three bullets (the numbered row, the scroll box, what shows without scrolling) and the last (the `roster-wait-*` boards); "## Components" > "### players/controller/_roster", its v23 sentence; "## Screens" > "### Player screen, Waiting (tickets 10, 47, 48)", the "Waiting in one numbered column (v23...)" bullet
- The v23 changelog entry for ticket 212

## Scope

- `app/views/players/controller/_roster.html.erb`: the two-column grid becomes one column, one row per player, in every layout, on every player's screen. Rows in join order, bots included, ordered explicitly by player id (`game.players` has no order today). Each row starts with its number, 1 to n down the list, as text in a fixed column: right-aligned, `tabular-nums`, weight 500, dark `gray-400`, light `gray-600`; 14px in a 16px column in portrait, 13px in 14px in landscape, 16px in 18px on computer. Then the dot, name, "you", bot mark, ✓, and on the host's screen the level and remove controls, exactly as built today. Row heights (28px, 26px, 36px) and the gaps between rows (6px, 4px, 8px) unchanged; the per-row part gaps unchanged (v21 on the host's screen, as built elsewhere)
- The list is the scroll box: `flex: 0 1 auto; min-height: 0; overflow-y: auto`, with 4px top and bottom and 8px side padding offset by an equal negative margin so a focused control's outline is not clipped; no fade or other scroll cue. On computer the list is capped at 456px wide inside the roster panel. Keep the `data-roster` hook and the `li` per player
- `app/views/players/_controller_status.html.erb`, Waiting branch, only as far as the list needs to shrink: the surrounding flex columns must let the roster shrink so "You're in", the option lines, the add-bot row, the How to play link, I'm ready or the voted line and the invite stay on screen in portrait, landscape and computer
- Must not touch: the big screen's pills, the header, the invite, the add-bot control's buttons, the level control's look, the bot's ✓ (tickets 213, 214, 216, 217, 218 change those next), other players' row part gap (ticket 203)

## Acceptance criteria

- On every player's waiting screen the roster lists one player per row, in every layout, each row's first part its number, 1 to n in join order, bots included
- A player leaving or a bot removed renumbers the rest on every screen's next broadcast, so the last number equals the number of players
- Numbers take the v23 sizes, weight and secondary text colors in both themes, in a fixed column so names line up from 1 to 8
- With 8 players (3 of them bots, on the host's screen with its controls, and with both option lines) there is no page scroll at 375×667, 667×375 and 1024×640; where the rows do not fit, the roster scrolls inside itself and "You're in", the add-bot row, I'm ready (or the voted line) and the invite stay fully inside the viewport
- At 1280×800 all 8 rows show with no scroll inside the roster
- On computer the roster list is no wider than 456px
- A focused level or remove control's outline shows in full inside the scroll box
- Rooms of 2 to 4 players show every row with no scroll inside the roster, as the `roster-wait-p4-guest-light` board draws them

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- `spec/requests/games/waiting_spec.rb`: replace "the roster in two columns" with one column, numbered: the `li`s carry 1, 2, ... in join order, bots included; a bot removed renumbers (request spec on the next render)
- `spec/system/waiting_invite/eight_players_spec.rb`: at the three windows, beside no page scroll, the roster's `scrollHeight` exceeds its `clientHeight` where 8 rows do not fit, and I'm ready, "You're in" and the invite's Copy link lie inside the viewport; at 1280×800, no scroll inside the roster
- A host case with 3 bots and both option lines (the add-bot row on screen, every part inside the viewport) at 375×667, beside the existing `spec/system/bots/remove_bot_fit_spec.rb` fits, which must still pass
- Keep each spec file under 8 s: add a new file rather than growing one past it

## Out of scope

- Dropping the bot's ✓ or restyling the level control (ticket 217), the add-bot button sizes (218), the QR on screen (213), the header in a Hide scores room (216), the top row (214), other players' part gap (203)
- The big screen's pills and the game over standings
- A scroll fade, shadow or any other scroll cue
- Numbers anywhere but the player screen's waiting roster

## Comments

Design gap: SPEC §8 Player screen, state 1 Waiting, says "a two-column roster with "you" and ✓ marks", so it rules out one player per row, and says nothing about numbers. Its no-page-scroll rule holds with 8 players, the invite and the host's bot controls at 375×667 portrait, 667×375 landscape and 1024×640, and the design system's height budgets leave 4px, 5px and 2px spare there with two columns: 8 rows of one column need about four rows more.

**One player per row, and on small windows.** Where does the roster become one column, and what gives when 8 rows do not fit?

**1.** One player per row in every layout; where 8 rows do not fit the window, the roster scrolls inside itself and the page never does, as the game over standings already do (recommended: one rule for every window, with a precedent on the same screen)

**2.** One player per row only where the window has the height for 8 rows, the design pass naming the threshold; shorter windows keep two columns, numbered

**3.** One player per row everywhere, the rows and their controls shrinking on short windows so all 8 always show with no scroll

**What the number counts.** The number before each name.

**4.** Join order, 1 to n, bots included, in the order the roster lists them; a player leaving or a bot removed renumbers the rest, so the last number is always the count (recommended: the request's "count plain at a glance")

**5.** A number fixed at join, so a gap shows after someone leaves

Gap settled in SPEC §8 Player screen, state 1 Waiting, the roster paragraph and the no-page-scroll line; checked against the spec changes since deploy-20261212-1515 (none) and the open tickets' requests (203 keeps a part gap on other players' rows, 213 and 214 change the invite and the footer on the same screen: no conflict). Next: the design pass draws it.

Decided: one player per row in every layout, the rows scrolling inside the roster where 8 do not fit, "You're in", the add-bot control, the invite and I'm ready staying on screen, because it is what the request asks on every window and the game over standings on the same screen already scroll that way. Instead of: two columns kept on short windows, or rows shrinking so all 8 always show.

Decided: the number counts join order 1 to n, bots included, renumbering when a player leaves or a bot is removed, because the request wants the count plain at a glance and the last number then always is it. Instead of: a number fixed at join that leaves gaps.

Decided: brief 20261212-212-213-216-217-218 redraws no built board from the code first: the player Waiting boards `name-wait-p8-dark`, `name-wait-l7-light` and `name-wait-c7-dark` (ticket 199) match the build, since no ticket has changed the Waiting screen after 199, so the new boards start from them, and the code is the truth for the parts the brief does not touch (the footer, which 214 moves next round, and other players' row gaps). Instead of: redrawing the Waiting boards from the code before the brief.

Decided: design-entry v23 retires the v2 two-column roster (Components > players/controller/_roster) and the Waiting fit budgets' hold on the roster (Screens > Player screen, Waiting, v13, v14, v21) for one numbered row per player scrolling inside itself, as the request asked. Instead of: asking first, since the request and the brief asked for it.

Decided: `roster-wait-p4-guest-light` draws other players' rows with the built 4px part gap, and v23 takes no rule from it: other players' part gap stays as built, for ticket 203 (held) to set, because the brief kept those gaps out of this round. Instead of: writing the board's 4px as the rule, which would contradict 203's request.

Triage: design pass v23 (fed7881) covers this ticket, with no Design proposes, conflicts or questions left; the spec change is 53d282e, checked against the open tickets then. Ready.

Decided: the roster orders its rows by player id explicitly, the join order the scoreboard already uses in a Hide scores room, because `game.players` carries no order and the numbers must follow join order. Instead of: relying on the association's unspecified order.

Decided: the number is plain visible text at the start of each row, read by a screen reader with the row ("1, Joao, you"), because the count should be as plain heard as seen. Instead of: an `aria-hidden` number or list-marker numbering, which drops it for some screen readers or can't take the v23 column.

Decided: this build keeps the bot's ✓, the level control's look and the add-bot buttons as built, and tickets 217 and 218 change them, because each is its own request on the same screen and one build per ticket keeps them reviewable. Instead of: folding 217 and 218 into this build.

Decided: the roster's scroll box takes 12px of right padding (offset by -12px), not v23's 8px, plus 4px scroll-padding top and bottom, because the remove control's box overhangs the row by up to 8px (v10) and its 4px focus outline would otherwise be clipped; nothing visible moves, and DESIGN v23 now says so. Instead of: 8px, which clips 3-4px of the outline.
