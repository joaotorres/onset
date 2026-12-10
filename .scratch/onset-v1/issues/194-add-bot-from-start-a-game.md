# 194: Add a bot player from the Start a game screen

Status: split
Kind: visual
Blocked by:
Priority: normal
Feature: AI opponent
Model:
Security: yes
Effort:
Changelog:
Split: yes

## Request

Let's allow adding a bot player from the initial "Start a game" screen. On the screen where you previously added a bot player you could still remove it or change the level of the bot in case you added one from the start.

## Comments

Design gap: SPEC (8. Landing; AI opponent, Adding a bot, Removing a bot) lets the host add bots only from the big screen's Waiting state and the host's own player screen, and `POST /games` (§5) takes only `mode`, `hide_scores` and `deck_levels`. Nothing decides a bot on the landing, and no action changes a bot's level. Questions:
1. What does the landing form offer: one bot at most (a checkbox or a None/Easy/Medium/Hard choice), or a count per level? What is the default (no bot)? Where does it sit among the toggle, the two checkboxes and **Start a game**, and on phones?
2. It must stay no-JS like the rest of the form: which parameter(s) does `POST /games` take (e.g. `bot_level=easy`, or `bots[easy]=N`), and how are invalid values and counts over the 8-player cap handled (ignored, clamped, error on the landing)?
3. Are the bots created in the same request as the room, named and colored as Adding a bot says ("Easy bot", lowest free name, colors in preset order before the creator joins), so the creator's join page shows the bot's color as taken?
4. "Change the level of the bot": a new action on the big screen's waiting pill and the host's player screen roster? What control (a per-bot level picker, or tap to cycle Easy, Medium, Hard), its accessible names, its route (e.g. `PATCH /games/:code/bots/:id`, host only, waiting only, under the game lock as removal is), its rate limit, and does it apply to every bot or only those added from the landing? Or is the request satisfied by remove plus add at the new level, with no new control?
5. On a level change, does the bot's name follow the level ("Easy bot" becomes the lowest free "Hard bot" name) and does it keep its color?
6. Telemetry: does a bot added from the landing send `bot_added` with its level (and a `source` property), or ride `game_created` as a property? A new event for a level change (e.g. `bot_level_changed`, §17)?

Gap settled by triage, 2026-12-10, with the owner's answer 2: SPEC AI opponent, Adding a bot from the landing and Changing a bot's level (new), Adding a bot; 8. Landing (A bot); 8. Big screen (Waiting, Fit); 8. Player screen (Waiting); Shared: 4. Data Model (`Game` actions, `Player#shows_bot_controls?`); Shared: 5. Routes (bots `update`, `GET /`, `POST /games`, `PATCH /games/:code/bots/:id`, URL surface, host's bot controls rate limit); Shared: 7 (Actions answer 204); Shared: 17. Custom events (`game_created` `bot_level`, `bot_level_changed`); GLOSSARY Host, Bot, Level control.

Decided: a level control on each bot, beside its remove control on its big screen pill and host player screen roster row, host only, waiting only, the bot keeping its color and taking the lowest free name of its new level, on every bot however added, because the owner chose it (answer 2). Instead of: remove and add again at the new level, with no new control.

Decided: the landing offers one bot at most, No bot (default), Easy, Medium or Hard, submitting `bot_level`, because the request asks for "a bot player" and more bots are one tap each on the waiting screen. Instead of: a count per level on the landing.

Decided: `bot_level` other than `easy`, `medium` or `hard`, or none, adds no bot and is no error, because the form's other options read the same way (an unknown `mode` is Standard). Instead of: the landing back with an error.

Decided: the landing's bot is added in the `POST /games` request, after the room and before the creator joins, named and ready as an add-bot tap makes it, so the creator's join page shows its color taken. Instead of: storing a pending bot on the room and adding it when the creator joins, which needs a column and never happens for a creator who only opens the big screen.

Decided: the landing's bot takes the first free preset color that is not one of the creating User's preferred colors, because a logged-in creator joins straight in (ticket 193) and their own bot should not take their first preference. Instead of: the first preset color, as an add-bot tap takes.

Decided: the level control is one button cycling Easy, Medium, Hard, sending the level it moves to (`PATCH /games/:code/bots/:id` with `level`), ignored when the level is the bot's own, because the add-bot control has no picker either and a target level makes a stale second tap harmless. Instead of: a picker per bot, or a "next level" request a stale tap would apply twice.

Decided: a level change counts toward the host's bot controls rate limit (30 a minute, one count with add and remove), and the landing's bot toward room creation's alone. Instead of: a count of its own.

Decided: the level control's accessible name is "Change Easy bot to Medium", and its `id` is named for the bot's id, so the focus stays on it through the redraw. Instead of: a name with the current level only, or an id by name, which the change renames.

Decided: telemetry: `game_created` gains `bot_level` (`none`, `easy`, `medium`, `hard`) and the landing's bot sends no `bot_added`; a level change sends a new `bot_level_changed` with `from` and `to`. Instead of: a `bot_added` with a `source` property from the creator's join page.

Decided: ticket 196 remembers the landing's bot choice; this ticket only adds it, because 195 left the bot choice to a follow-up once this one settles the form. Instead of: folding the remembering in here.

Decided: design-brief 20261210-193-194 leaves bot-big-long720-dark, bot-big-long800-light, deck-big-waiting-light, bot-remove-p8-dark, bot-remove-l7-light, bot-remove-c7-dark, deck-waiting-p8-light, top-landing-p-light, top-landing-d-dark, deck-landing-d-light and deck-landing-p-dark as drawn: tickets 186 to 189 changed only the playing state and no ticket since 165 changed the landing or the waiting screens; the code is the truth for parts the brief does not touch. Instead of: redrawing them from the code first.

Decided: design-entry v20 changes the v13 and v14 landing phone order (A bot after the toggle), retires v18's "the phone landing is back to 660px of 667px" (now 748px, an 815px page that scrolls, Start a game on the first screen), adds the level control to v10's bot part order and `flex: none` set (Components > Remove control, Place), and narrows the host roster's part gap from 8px (portrait) and 7px (landscape) to 6px, because the Request asks to add a bot from Start a game and to change a bot's level while waiting. Instead of: keeping the phone landing within 667px or the old part order.

Design question: on the host's phone and computer rosters a bot's name truncates to one to three letters beside the level control (about 40px in portrait, 28px beside Medium, 40px to 55px on computer), so the host tells bots apart by color and level word. Two fixes, neither drawn, each changing an existing rule: put the bot mark inside the level control (about 20px back to the name), or drop the ✓ on bot rows, since a bot is always ready (about 17px back). Drawn as the rules stand (docs/design-system.md, Open questions).

Decided: the design question is settled by building the host's roster as v20 draws it, a bot's name truncating beside the level control and the host telling bots apart by color and level word, because both fixes change an older rule (v10's part order, or SPEC's ✓ on every ready player) and need a design pass of their own, and a small ticket undoes it. Instead of: holding this ticket for another design pass.

Deferred: Give a bot's name more room beside its level control on the host's player screen roster (portrait, landscape and computer), where it truncates to one to three letters, for example by putting the bot mark inside the level control or dropping the ✓ on bot rows. Filed as 199.

Decided: file the bot name room on the host's roster as its own request, because it changes older design rules the request did not ask about. Instead of: folding it into this ticket.

Decided: gate 2 passes on design-entry v20 (6b03ed6), newer than the request (67db4fb), covering the A bot choice and the level control; no Design proposes or conflicts, and the one Design question is settled above. Instead of: waiting for another design pass.

Decided: split into 197 (the landing's A bot choice, `POST /games` `bot_level`, the bot's color, `game_created` `bot_level`, the landing layout) and 198 (the level control: `PATCH /games/:code/bots/:id`, `Game#change_bot_level!`, the control on the big screen pill and the host's roster, `bot_level_changed`, fit and focus specs), independent of each other, published without waiting for approval, because the two halves touch separate screens and each carries its own layout and fit specs, more than one fresh session holds. Instead of: one ticket.

Decided: of the children, Security yes on 198 alone, for its new host-only action behind the `host_game` cookie; 197 only adds a bot in the request that already grants the cookie, so it changes nobody's access. Model empty on both, as visual tickets. Instead of: Security on both, or Model fable.

Decided: ticket 196 is now blocked by 195 and 197 instead of 194, because a `split` parent never counts as done. Instead of: leaving it blocked forever.

Split into 197, 198.
