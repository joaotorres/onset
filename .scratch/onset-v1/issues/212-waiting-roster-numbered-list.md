# 212: Player waiting room lists players one under another, numbered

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
