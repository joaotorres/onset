# 194: Add a bot player from the Start a game screen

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

Let's allow adding a bot player from the initial "Start a game" screen. On the screen where you previously added a bot player you could still remove it or change the level of the bot in case you added one from the start.

## Comments

Design gap: SPEC (8. Landing; AI opponent, Adding a bot, Removing a bot) lets the host add bots only from the big screen's Waiting state and the host's own player screen, and `POST /games` (§5) takes only `mode`, `hide_scores` and `deck_levels`. Nothing decides a bot on the landing, and no action changes a bot's level. Questions:
1. What does the landing form offer: one bot at most (a checkbox or a None/Easy/Medium/Hard choice), or a count per level? What is the default (no bot)? Where does it sit among the toggle, the two checkboxes and **Start a game**, and on phones?
2. It must stay no-JS like the rest of the form: which parameter(s) does `POST /games` take (e.g. `bot_level=easy`, or `bots[easy]=N`), and how are invalid values and counts over the 8-player cap handled (ignored, clamped, error on the landing)?
3. Are the bots created in the same request as the room, named and colored as Adding a bot says ("Easy bot", lowest free name, colors in preset order before the creator joins), so the creator's join page shows the bot's color as taken?
4. "Change the level of the bot": a new action on the big screen's waiting pill and the host's player screen roster? What control (a per-bot level picker, or tap to cycle Easy, Medium, Hard), its accessible names, its route (e.g. `PATCH /games/:code/bots/:id`, host only, waiting only, under the game lock as removal is), its rate limit, and does it apply to every bot or only those added from the landing? Or is the request satisfied by remove plus add at the new level, with no new control?
5. On a level change, does the bot's name follow the level ("Easy bot" becomes the lowest free "Hard bot" name) and does it keep its color?
6. Telemetry: does a bot added from the landing send `bot_added` with its level (and a `source` property), or ride `game_created` as a property? A new event for a level change (e.g. `bot_level_changed`, §17)?
