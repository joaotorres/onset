# 48: The host can remove a bot from a waiting room

Status: deployed
Kind: visual
Blocked by: 68, 70, 90
Priority: normal
Feature: AI opponent
Model:
Security: yes
Effort:
Changelog: The host can remove a bot from a waiting room with an x on its pill or row, and the keyboard focus moves on to the next bot.

## Request

Deferred from 47. The host can remove a bot from a waiting room, from the big screen and the host's player screen.

## Spec references

- SPEC.md, AI opponent > Removing a bot (all bullets: Who and where, When, At once no confirmation, What follows, Keyboard focus, Telemetry); Adding a bot > Name and color (the lowest free name again after a removal)
- SPEC.md, Shared: 5. Routes (`DELETE /games/:code/bots/:id`, the `403` line, Rate limits > The host's bot controls: ticket 62's, not built here)
- SPEC.md, Shared: 6. Round State Machine > Key invariants (the action acts only from `waiting`, inside the lock)
- SPEC.md, Shared: 7. Realtime > Actions answer 204, Screens ignore broadcasts older than what they show (the removal also writes the game's `updated_at`), Hooks that must survive any markup change > Keyboard focus survives a redraw
- SPEC.md, 8. Big screen (Waiting, Fit), 8. Player screen (1. Waiting, the host's own screen)
- SPEC.md, Shared: 17. Telemetry > Custom events (`bot_removed`)
- GLOSSARY.md: Bot, Host
- docs/design-system.md v10: Components > Remove control; Shared: Rules added in v10 and v8; Screens > Big screen (Waiting pills, Waiting after a removal), Player screen, Waiting (Remove control on the host's roster, Host alone)
- Boards (canvas in docs/design-handoff.md, rows "Bots: big screen waiting, remove control and long-name pills" and "Bots: player screen waiting (host), remove control"): bot-big-long800-light, bot-big-long720-dark, bot-big-one-light, bot-remove-p8-dark, bot-remove-l7-light, bot-remove-c7-dark

## Scope

- **Route and action**: `DELETE /games/:code/bots/:id` in `BotsController`, beside `create`. `403` without the room's `host_game` cookie (through `ApplicationController#host?(game)`, ticket 90, never a second cookie check). Otherwise `204` always. Inside the game lock, only when the room is waiting and `:id` is a bot of this room, it deletes that `Player` row and writes the game's `updated_at` in the same transaction; any other id (a person, another room's player, an id already gone) and any room that is not waiting changes nothing, still `204`. No migration
- **Broadcasts**: the removal broadcasts what a join does (the waiting `#board`, `#start_button`, `#room_tile`, and `#controller_status` for every player screen), with a version newer than anything shown, so the bot leaves every roster, pill and count at once. The freed color is the first free one again through `Game#free_colors` (ticket 90), the freed name is the lowest free one for the next add, and a disabled add-bot control comes back at once
- **The remove control** (DESIGN v10, Components > Remove control): an icon-only "x" `<button>` inside a form that sends `DELETE`, last on each bot's pill on the big screen's waiting `#board` and last on each bot's row in the host's own waiting roster (`players/controller/_roster`, rendered from `host_player_id`, as 70's add-bot row is). Never on a person, never outside waiting. Shown on every big screen, accepted from the host only. `aria-label="Remove <the bot's name>"`. Sizes, margins and the hover (`@media (hover: hover)`), focus and never-red-or-green rules as DESIGN v10 gives them at each pill size and in portrait, landscape and computer. The name is the only part that gives (truncates), the control stays in full
- **Stable id**: each remove control carries an `id` named for its bot, `remove_bot_<player id>`, unique on the page and the same on every render (SPEC §7, Hooks: Keyboard focus survives a redraw); ticket 88's id spec covers every hook root, so it must pass with the controls on screen
- **Focus after a removal**: a small Stimulus controller, beside `add_bot_controller.js`, as SPEC Removing a bot > Keyboard focus says: when the pressed remove control had the focus, the screen that sent the removal puts the focus, after the redraw, on the control of the bot now in the removed bot's place, else the previous bot's, else `add_bot_easy` when enabled. Other screens and other controls keep their focus through their ids. A removal the server ignores moves nothing
- **Telemetry**: the tap sends `bot_removed` with `level` (`easy`, `medium` or `hard`), through the same controller, on the tap and before the page redraws. Add the event to nothing else
- **Waiting states after a removal**: with one person left the big screen reads "Need at least 2 players" (Start game disabled) and the host's player screen "Waiting for more players to join…", the add-bot control enabled, no remove control; "n of m ready" and the player count drop with the bot. A removal never starts the game
- Must not touch: the add route and the bot rules (68), the host's add-bot row and `host_player_id` (70), the rate limit on the bots routes (62), the bots' play, timers and jobs (69), the join page, any change to a person's pill or row

## Acceptance criteria

- With the `host_game` cookie, `DELETE /games/:code/bots/:id` for a bot of a waiting room answers `204` and the `Player` row is gone; the room's player count drops by one
- Without the cookie (or with another room's) the removal answers `403` and removes nothing
- Ignored, still `204`, with nothing changed: the room is playing or ended; `:id` is a person; `:id` is a player of another room; `:id` is already gone (a second tap)
- A removal racing the start inside the lock either lands first (the bot never plays) or is ignored (the bot plays): a spec calls the removal after the last ready vote has started the room and sees the bot kept
- The removal writes the game's `updated_at`: the version a screen holds after the removal is newer than the one it held before, even when the removed bot was the newest player, so the screen applies the removal's broadcasts
- After removing "Easy bot" of "Easy bot", "Easy bot 2", the next Easy add is "Easy bot" again; the freed color is the first free one for the next add; a full room's disabled add-bot control is enabled again by the removal
- A removal never starts the room: in a room of two people and a bot where one person has voted, removing the bot leaves "1 of 2 ready" and the room waiting; a removal that leaves one person reads "Need at least 2 players" on the big screen and "Waiting for more players to join…" on the player screen
- Every big screen's waiting pills show a remove control on each bot and none on a person, hidden once play starts; the host's player screen roster shows one on each bot, a non-host player screen shows none; each is named "Remove <bot name>" and carries the id `remove_bot_<player id>`
- A tap on a remove control on the big screen or the host's player screen removes the bot's pill or row on every screen without a reload, and sends `bot_removed` with the bot's level
- Keyboard: pressing Enter on a bot's remove control with the focus on it moves the focus, on that screen, to the control of the bot that took its place, else the previous bot's, else the Easy button; with the removed bot the last of several, the previous bot's control; other screens keep their focus
- At 8 players with 3 bots there is no page scroll at 375×667, 667×375 and 1024×640 on the host's player screen with the add-bot control and the remove controls; on the big screen at 1280×800 and 1280×720 with 8 long-name players the pills, the remove controls and the add-bot control sit inside the play area, each remove control at least 24×24 CSS px
- In both themes the control takes DESIGN v10's values (spot checks: transparent at rest in secondary text, the raised fill and primary glyph on hover where the device hovers, the focus outline on keyboard focus, never red or green)

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Request specs for `DELETE /games/:code/bots/:id`: removed, `403`, each ignored case (playing, ended, a person, another room's player, already gone), the removal after the room has started, the game's `updated_at` written and the version newer than before
- Model specs: the next add's name and color after a removal (lowest free name, first free color), a full room accepting an add again
- Request or view specs: the remove control on a bot's pill and roster row only, absent on a person, in play and for a non-host player screen; its `aria-label` and `id`; the existing id spec (ticket 88) passing with the controls rendered
- A system spec on the big screen: tap a bot's remove control, the pill goes on that screen and on a second screen, and the count and "Need at least 2 players" follow; a system spec on the host's player screen for the roster, and for the focus moves (next, previous, then Easy)
- A telemetry spec: `bot_removed` with the level from the tap

## Out of scope

- Removing a person, a kick, or a confirmation step
- Soft removal (`left_at`) or any migration
- The rate limit on adding and removing (62)
- Removing a bot once play has started, or a bot's play (69)
- A level picker, an undo, or any change to the add-bot control
- Moving the focus on a screen that did not send the removal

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

Triage 48, 2026-12-02: ready. Gate 2 passes: design entry v10 (commit 40bac86, after the ticket was filed) covers the remove control, the one-person state and the host roster. Gate 5: the spec changes since the last recheck (88, 90, 97, 111, 113) and the open tickets (62, 70, 90, 104, 105, 109, 110, 115, 116) do not touch the removal; 62 is blocked by this ticket and its rate limit already lists the DELETE route; 115 and 109/110 change play, not the waiting room. Blockers: 68 is deployed, 70 and 90 stay.

Decided: the `Design proposes` focus line is accepted and now in SPEC AI opponent > Removing a bot > Keyboard focus (the bot now in the removed one's place, else the previous bot's, else Easy, only on the screen that sent the removal, none on a tap that held no focus, none for an ignored removal), because a keyboard user would otherwise lose their place in the list to the page on every removal and the add-bot control's own rule already keeps focus through a redraw. Instead of: leaving the focus to fall to the page, or always sending it to the Easy button.

Decided: each remove control takes the id `remove_bot_<player id>`, because SPEC §7 gives every button inside a hook root a stable id named for what it does and the focus move and other screens' focus rest on it. Instead of: an id by list position, which changes when a bot above is removed.

Decided: Priority normal, Feature AI opponent, Security yes (the removal is a host-only permission check), Model left empty, because the check reuses `host?` from ticket 90 and the rest mirrors the add, so a wrong answer is easy to spot in review. Instead of: Model fable.

Decided: after a removal the focus moves only when the keyboard had focused the remove control (`:focus-visible`), not after a mouse click, the owner's pick on review 20261202-204819's pending decision (option 1), because the move exists for keyboard users and a mouse user sees no ring. Instead of: moving the focus after a mouse click too.
Deferred: Behind the scenes: three of this ticket's criteria have no spec. (1) "on the big screen at 1280×800 and 1280×720 with 8 long-name players the pills, the remove controls and the add-bot control sit inside the play area, each remove control at least 24×24": `spec/system/bots/remove_bot_fit_spec.rb` covers only the host's player screen, and the big screen fit specs (`waiting_long_names_spec.rb`, `waiting_pills_spec.rb`) never look at `[id^=remove_bot_]`, so "the remove control always shows in full" (SPEC §8 Fit) is unasserted on a truncated pill. (2) "in both themes the control takes DESIGN v10's values": no spec reads the remove control's colors, as the add control and the host row have look specs. (3) `app/javascript/controllers/remove_bot_controller.js` has no test for its 3-second lapse, its "the user moved the focus" branch or its "target disabled" branch. Write the specs, one per criterion, on the big screen and the host's player screen, in both themes, and check the add-bot control's specs for any other criterion of the same kind with no assertion. No behaviour change. Filed as 153.

Decided: the missing remove-control specs are a Deferred follow-up from the deep review 20261202-205336, because the criteria are plain and the specs change nothing a user sees. Instead of: a pending decision.

Deferred: Behind the scenes: the system specs for bots each rebuild the same room set-up, against CLAUDE.md Testing, "never as a second copy": the host joining from their own browser is `host_joins` (`spec/system/bots/host_player_screen_spec.rb:12`), `host_screen_room` (`spec/system/bots/remove_bot_spec.rb:15`) and inline in `remove_bot_fit_spec.rb`, and opening the room as the big screen is `big_screen_room` (`remove_bot_spec.rb:7`), `host_big_screen` (`spec/system/keyboard_focus/big_screen_spec.rb:12`) and inline in `spec/system/bots/add_bot_spec.rb` and `spec/support/system/realtime_sync.rb`. Move each flow to one helper in `spec/support/system/`, use it from every file named, and check every other system spec for an inline copy. No behaviour change. Filed as 154.

Decided: the bot room helper copies are a Deferred follow-up from the deep review 20261202-205336, because it is a plain fix with no user-visible change. Instead of: a pending decision.

Deferred: Behind the scenes: SPEC.md uses "remove control" as a defined term (SPEC AI opponent > Removing a bot, and the Fit and Keyboard focus bullets), but GLOSSARY.md has an Add-bot control entry (about line 59) and none for the Remove control. Add the entry, in the words of the Add-bot control's, and check SPEC.md for any other term it uses as defined that GLOSSARY.md lacks from tickets 48, 62 and 70. Records only. Filed as 155.

Decided: the missing glossary entry is a Deferred follow-up from the deep review 20261202-205336, because SPEC already defines the term and only the glossary lacks it. Instead of: a pending decision.
