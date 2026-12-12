# 212: Player waiting room lists players one under another, numbered

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

The player screen's waiting room lists players one under another, numbered, so the count is plain at a glance.

From the user's screenshot of player-waiting on a wide window (about 1900 wide): Easy bot and Joao sit side by side on one row, with the bot's ready mark, level meter and remove control between them, so it reads as one line and the count is not obvious. Each player gets a row of their own, with a number before the name (1, 2, 3...), keeping the existing per-player parts (color dot, name, "you", bot mark, ready mark, level control, remove).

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
