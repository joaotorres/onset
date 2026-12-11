# 198: Change a waiting bot's level with a level control

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: AI opponent
Model:
Security: yes
Effort:
Changelog: The host can change a waiting bot's level with one tap on the level control on its pill or roster row.

## Request

Split from 194: the level half. On the screen where you previously added a bot player you could still remove it or change the level of the bot in case you added one from the start.

## Spec references

- SPEC, AI opponent > Changing a bot's level (the whole section)
- SPEC, AI opponent > Adding a bot (names: `Player.bot_name`) and Removing a bot (the sibling control, its lock and its 204s)
- SPEC, Shared: 4. Data Model (`Game#change_bot_level!(id, level)` among the actions; `Player#shows_bot_controls?`)
- SPEC, §5 Routes (bots `update`; `PATCH /games/:code/bots/:id` row) and §5 Rate limits (the host's bot controls: one count across add, level change and remove)
- SPEC, §7 (Actions answer 204; Hooks, stable ids and focus)
- SPEC, 8. Big screen (Waiting; Fit: the level control always shows in full) and 8. Player screen (Waiting: the host's roster, no page scroll at 375×667, 667×375 and 1024×640)
- SPEC, §17 Custom events (`bot_level_changed`)
- GLOSSARY: Level control, Host, Bot
- DESIGN v20: Shared: Rules added in v20 (part order, 6px roster gap); Components > Level control, Remove control (Place), players/controller/_roster; Screens > Big screen (Level control on a bot's pill) and Player screen, Waiting (Level control on the host's roster); boards `lvl-big-720-dark`, `lvl-wait-p8-dark`, `lvl-wait-l7-light`

## Scope

- Routes: bots `only: [:create, :update, :destroy]`
- `Game#change_bot_level!(id, level)`: nil unless `level` is a String among `Player.bot_levels`; under `with_lock`, nil unless waiting, `id` names a bot of this room and `level` differs from its own; then sets `bot_level` and the name `Player.bot_name(level, the other players' names)`, keeping color, readiness and join order, so the bot's own row is written and the broadcasts go out as a join's do (§7: a version newer than anything shown). Name or unique-index races return nil as `add_bot!` does
- `BotsController#update`: the room by code, `403` unless `host?(game)`, then `change_bot_level!(params[:id], params[:level])`, `204` always. The existing `bots` rate limit already covers every action of the controller: keep it one count
- A partial `players/_level_control.html.erb`, beside `_remove_bot`: `button_to game_bot_path(game.code, bot), method: :patch` with `level` the next level (Easy to Medium to Hard to Easy), `id` `bot-level-<bot id>`, `aria-label` "Change Easy bot to Medium" (the bot's name, then the level a tap gives), the level word as its text, the look and the five sizes of DESIGN v20 Components > Level control, the caller passing its size set as the remove control's callers do
- A Stimulus controller sending `bot_level_changed` with `from` and `to` on the tap (as `remove_bot_controller.js` sends `bot_removed`)
- Place it between the ✓ and the remove control on a bot's waiting pill in `games/_board.html.erb` (every big screen) and on a bot's row in `players/controller/_roster.html.erb` (the host's player screen only, `shows_bot_controls?`), `flex: none`; the host roster's part gap becomes 6px on every row (portrait and landscape); only the name truncates
- Fit specs: the big screen at 1280×720 with 8 long names and 3 bots keeps the play area inside its box, each bot's dot, ✓, bot mark, level control and remove control whole; the host's player screen with 8 players and 3 bots has no page scroll at 375×667, 667×375 and 1024×640. Extend the existing remove control fit spec or add a sibling file, keeping each under 8 s
- Must not touch: the add-bot control, the landing (ticket 197), other players' rosters, the playing state

## Acceptance criteria

- The host `PATCH /games/:code/bots/:id` with `level=hard` on "Easy bot" makes it "Hard bot" at `hard`, same color, still ready, same place in the roster; with a "Hard bot" already in the room it becomes "Hard bot 2"
- Each answers `204` and changes nothing: `level` equal to the bot's own, `level` not one of the three, an id of a person, an id of another room's bot, a room playing or ended
- A browser without the room's `host_game` cookie gets `403` and the bot is unchanged
- The level change counts with add and remove: after 30 bot controls in a minute the next level change leaves the bot's level as it was
- On the big screen's waiting state each bot's pill reads dot, name, bot mark, ✓, level control, remove control; a person's pill has neither control
- On the host's player screen each bot's roster row carries the level control; another player's screen shows the bot with no control
- The control reads the bot's level; its accessible name is "Change Easy bot to Medium" for an Easy bot, "Change Medium bot to Hard" for a Medium bot, "Change Hard bot to Easy" for a Hard bot; its `id` is `bot-level-<bot id>`
- Pressing it changes every screen by broadcast; with the keyboard, three presses of Enter step Easy, Medium, Hard, Easy, the focus staying on the control
- The tap sends `bot_level_changed` with `from` and `to`
- Once the game starts the level controls are gone
- 1280×720, 8 long names with 3 bots: the play area fits and every bot's controls show whole; 375×667, 667×375 and 1024×640 host screens with 8 players and 3 bots: no page scroll
- Every spec file stays under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Write first: model specs for `Game#change_bot_level!` (rename to the lowest free name, color and order kept, each ignored case, the lock against a start); request specs for `PATCH /games/:code/bots/:id` (host and not host, each ignored case, the shared rate limit) in `spec/requests/bots_spec.rb` or a sibling; system specs for the control on the big screen and the host's player screen (the broadcast, the accessible name, the Enter focus loop) and the fit at the named windows.

## Out of scope

- A level picker, or a level choice on the add-bot control
- The level control on other players' screens or during play
- Giving a bot's name more room on the host's roster (the Deferred paragraph on ticket 194)
- The landing's A bot choice (ticket 197)

## Comments

Decided: at triage 199, this ticket still builds the host's roster as briefed, the DESIGN v20 word control and 6px part gap, though DESIGN v21 marks those host rows retired; ticket 199, blocked by this one, then swaps in the v21 level meter, 4px and 8px gaps and -4px remove margin. Because this brief is settled and reviewed for security. Instead of: building the v21 meter here.

Decided: a room with a bot, on a window 1080px tall or more but under 1440px wide, takes the 820px to 1009px waiting pills (half-row cap, 24px text, 44px pills, 12px gaps, 36px level and remove controls), written into SPEC §8 Big screen, Fit and DESIGN Screens > Big screen, because a third of a 1280px row (about 237px) cannot hold a bot's dot, mark, ✓, level control and remove control at the 1080 sizes even with no name. Instead of: shrinking only the controls, which still left no room for the name.

Decided: on the 24px-name pill the level control is 36px tall, 18px text, 11px side padding, radius 9, because DESIGN v20 draws only the 44px and 28px controls and this sits between them like the remove control's 36px step. Instead of: the 28px small-pill control on a 24px pill.

Decided: `Game#change_bot_level!` renames and relevels under the game lock and broadcasts the lobby after it, as `remove_bot!` does, because a stale request must lose to a start. Instead of: a Player callback broadcasting inside the lock.

Security note: `PATCH /games/:game_code/bots/:id` answers 403 to anyone but the room's host (the host cookie), finds the bot only among this room's bots, ignores a person, a level outside easy, medium and hard, and any game not waiting, and shares the `bots` rate limit (30 a minute) with adding and removing.

Deferred (minor): Give the Waiting roster rows on other players' screens (not the host's) back their pre-v20 part gap, 8px in portrait and 7px in landscape (`gap-2 landscape:max-lg:gap-[7px]`, 10px on computer as now), since DESIGN v20 and v21 change the part gap on the host's own roster only and this build tightened every player's to 6px, which ticket 199 kept; and move the `pill(name)` and `row(name)` spec helpers, now copied in both `spec/requests/bot_level_spec.rb` and `spec/requests/bot_removal_spec.rb`, into one shared context under `spec/support/` (CLAUDE.md, Testing). From quick review 20261210-183841. Filed as 203.
