# 48: The host can remove a bot from a waiting room

Status: needs-triage
Kind: visual
Blocked by: 68, 70, 90
Priority:
Model:
Effort:
Changelog:

## Request

Deferred from 47. The host can remove a bot from a waiting room, from the big screen and the host's player screen.

## Comments

Decided: Kind visual, because a remove control on a bot's row is a component the design system does not have yet. Instead of: behavioural.

Decided: SPEC AI opponent gains Removing a bot, with §5 Routes (`DELETE /games/:code/bots/:id`), §7 Screens ignore broadcasts older than what they show, §8 Big screen and Player screen Waiting, §17 Custom events and the Bot entry in GLOSSARY, because the removal touches each rule adding a bot does. Instead of: a line in Adding a bot.

Decided: the remove control sits on each bot's pill on the big screen and its row in the host's player screen roster, shown on every big screen and accepted from the `host_game` cookie only, as the add-bot control and Start game are, because removal is the add's mirror and the spec already draws the host line there. Instead of: a single "remove a bot" picker beside the add-bot control.

Decided: one tap removes the bot with no confirmation, because adding it back is one tap and nothing else is lost. Instead of: a confirm step.

Decided: the server deletes the bot's `Player` row and ignores, still `204`, any id that is not a bot of this room or a room that is not waiting, so a person can never be removed and a double tap changes nothing, because a waiting bot has no claims or timers to keep and the request is bots only; no migration. Instead of: soft-removing with `left_at`, or letting the host remove people too.

Decided: the removal also writes the game's `updated_at` in its transaction, because the stream version is the newest `updated_at` of the game and its players, and deleting the newest player would lower it below what screens show, so they would drop the removal's broadcasts. Instead of: relying on the player version alone.

Decided: a new bot takes the lowest free name of its level ("Easy bot" again before "Easy bot 3"), and the freed color goes back to first-free order, because names only need to stay unique and the lowest free one reads most naturally. Instead of: counting up past removed bots.

Decided: telemetry adds `bot_removed` with the removed bot's `level`, because CLAUDE.md asks for an event per new user-facing action. Instead of: no event.

Decided: Blocked by 47, because removing a bot needs bots built; the triage after the design entry replaces 47 with the child of its split that adds bots, since a split parent never reaches done. Instead of: no blocker until 47 splits.

Waiting for the design pass: docs/design-system.md has no changelog entry for this ticket (the latest, v6, is tickets 40 and 41). It is best drawn in the same brief as 47: the remove control on a bot's pill on the big screen's waiting state and on a bot's row in the host's player screen roster, in portrait, landscape and computer, both themes, with 8 players, the add-bot control and no page scroll; the remove control's focus and hover states; and the waiting states after a removal leaves one person ("Need at least 2 players", "Waiting for more players to join…").

Decided: SPEC AI opponent, Removing a bot's When bullet now says the server checks the room is waiting inside the game lock, as ticket 55 made starting do (§6 Key invariants), so a removal racing the last ready vote or Start game either lands first or is ignored, because a check outside the lock could delete a bot from a room that has just started, after its timer was drawn. Instead of: leaving the removal's waiting check unplaced.

Rechecked 2026-11-17: still waiting for the design pass. docs/design-system.md has no changelog entry for this ticket; its one entry since the first triage, ticket 53's records correction, designs nothing for bots, and no brief folder covers it yet. Blocker 47 is still needs-triage and unsplit, so `Blocked by: 47` stands. The spec changes since fit the removal: 55's Start game and Play again act only in their state (the start row now needs a person, and a removal never removes one, so it never leaves a room of bots alone), the race with the start is settled above, and 56's current claim does not reach a waiting room. Open tickets: 54 (parked) would put a unique index on a room's player colors; deleting the bot's row frees its color under that index too, so nothing changes here. 57 is glossary wording on claims and does not touch the Bot entry. 42 and 46 do not touch the waiting room's controls. The brief is as described above, drawn with 47's.

Decided: held for the next round, over the 6-board round: brief 20261119-42-46 takes 42 and 46 in number order, 47 alone runs past 6 boards and goes next, and this ticket's remove control sits on the bot pills and roster rows 47 draws first. Instead of: briefing it now, before the bots it removes are drawn.

Rechecked 2026-11-19, third time: still waiting for the design pass. docs/design-system.md has no changelog entry for this ticket; its v7 entries are tickets 42 (static error pages) and 46 (dark contrast), which design nothing for bots. Brief 20261119-42-46 has returned (its return.md and the v7 entry are in), so that hold is over and the brief step drops the `Design held:` line; this ticket's remove control still sits on the bot pills and roster rows 47 draws, so it goes in 47's round when the boards fit, or the round after it. Blocker 47 is still needs-triage and unsplit, so `Blocked by: 47` stands. The spec changes since, triage 42's error page numerals, triage 46's muted token and field borders and 57's glossary Current claim, do not touch the removal. Open tickets: 54, now answered (presets only, a unique index on a room's player colors), is freed by deleting the bot's row as noted above. 58 (§7 Hooks of the settings menu) and 59 (the player screen reads its claim once) touch no waiting room control. 60 (a rate limit on the gameplay POSTs) lists I'm ready, SET!, picks, Submit, No Set and End game; the host's remove-bot DELETE is not on its list, so nothing conflicts. The brief is as described above, drawn with or after 47's.

Decided: held for brief 20261120-47, over the 6-board round: 47 alone takes 10 boards, and this ticket's remove control sits on the bot pills and roster rows that brief draws, so it is briefed in the next round, from 47's boards. Instead of: briefing it with 47 in one oversized round.

Rechecked 2026-11-24, fourth time: still waiting for the design pass. docs/design-system.md has no changelog entry for this ticket: v8 (ticket 47) only leaves room for the remove control (Shared: Rules added in v8: after the ✓ on a bot's big screen pill, after the ✓ at a roster row's right end) and v9 is ticket 76's. Brief 20261120-47 has returned, so that hold is over; the brief step drops the `Design held:` line when it takes this ticket. Triage 47's split already moved the blocker to 68 (bots and the big screen add) and 70 (the host's player screen add), so `Blocked by: 68, 70` stands. The spec changes since fit the removal: 47's split (case-insensitive lowest free name, `bot_timer`, which a waiting bot's deleted row takes with it, `host_player_id` following the newest join), 61's unique index on `lower(name)` and 54's on color, both freed by deleting the row, 62's rate limit, which counts `DELETE /bots/:id` with the adds and is blocked by this ticket, 66's and 82's §5 answers, which already list removing a bot, 67's and 71's rail sizes, and 72's and 73's Fit, which keeps the remove control in full on a pill. Play again goes from ended straight to playing, so no removal reaches a bot that has played. Open tickets: 73 changes the same waiting pills and is best drawn with this ticket; the others (74, 76 to 87) touch no waiting room control. Missing from DESIGN: the remove control on a bot's pill on the big screen's waiting state and on a bot's row in the host's player screen roster, in portrait, landscape and computer, both themes, with 8 players, the add-bot control and no page scroll; its focus and hover states; and the waiting states after a removal leaves one person ("Need at least 2 players", "Waiting for more players to join…"). Next: `/design-brief 48 73`.

Decided: briefed with 73 in brief 20261124-48-73, six boards (big screen 1280×800 and 1280×720 with 8 long-name players, the one-person state after a removal at 1920×1080, and the host's player screen in portrait, landscape and computer), and the `Design held: 20261120-47` line dropped, because brief 20261120-47 has returned and 48 and 73 together fit the 6-board round exactly. Instead of: a round of 48 alone, with 73's pill layout drawn later around a remove control already placed.

Decided: one theme per board, alternating light and dark across the six, because a light screen changes colors only (DESIGN Shared: Rules added in v6), so a second theme of the same size would draw the same layout twice and take the round over 6 boards. Instead of: both themes at every size.

Decided: left every existing board alone: `l-big-waiting4`, `l-big-waiting1`, `d-big-waiting4` and `d-big-waiting1` are 1920×1080, which tickets 67, 71 and 72 left as built, and every `bot-*` board draws a screen not built yet (tickets 68 to 70), so the design tool still owns them; the new boards draw beside them. Instead of: redrawing the waiting boards from the code.

Decided: design entry v10 (docs/design-system.md, return in `.scratch/onset-v1/design/20261124-48-73/return.md`) changes one existing line, v8's "Room for ticket 48's remove control" bullet in Shared: Rules added in v8, which now points at the drawn Components > Remove control, because this ticket's request and brief asked for that room to be filled; it also notes that `bot-big-waiting8-light` draws the hero from before ticket 72, the new boards winning where they differ. The canvas holds exactly the six boards and the title note the return lists, so no difference to record. Instead of: leaving the v8 line as a placeholder.

Design proposes: after a removal, keyboard focus on the screen that removed the bot. The broadcast replaces the list, so a focused remove control would be lost and focus would fall to the page. When the removed bot's control had focus, focus goes to the remove control of the bot that takes its place in the list, else the previous bot's, else the first add-bot button (Easy). Only on the screen that removed it; other screens keep their focus.

Triage 88, 2026-11-30: SPEC Shared: 7 Hooks now says every button inside a hook root carries a stable `id` so it keeps the keyboard focus through a redraw (Keyboard focus survives a redraw), and ticket 88's id spec checks every hook root. Each remove control takes one, by its bot's id, unique on the page; "other screens keep their focus" above rests on it. Where the focus goes when the removed bot's own control had it stays this ticket's to settle, through the `Design proposes` line above.

Decided: not briefed in the 2026-12-02 round (104, 105, 109, 110), because its design pass is done (design entry v10 covers it, committed after the ticket) and the ticket waits for triage, not design; the next design round leaves it out. Instead of: drawing the remove control again.

Triage 90, 2026-11-30: blocked by 90, which puts the host check in one `ApplicationController#host?(game)` and the room's free colors in `Game#free_colors`. The removal's `403` uses `host?`, and the freed color comes back through `free_colors` with no code of its own.
