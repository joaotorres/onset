# 100: One home for the request, model and job spec helpers written twice

Status: deployed
Kind: behavioural
Blocked by: 99
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: the request, model and job spec helpers written twice now live once in spec/support.

## Request

Split from 98, parts (3) and (4) and the request, model and job half of its search for other helpers defined in two files. Behind the scenes: the lowest-draw `Player.bot_random` double with its reset, running a bot's latest draw now, `sign_in_player` (and the `sign_in` that does the same in a playing room) and `status`, and the other helpers request, model and job specs define more than once, each get one home in `spec/support/`.

## Spec references

No spec change: specs and spec support only, nothing a user would notice. The specs keep checking what these already decide:

- SPEC.md, AI opponent > How a bot plays (Its timer, When it runs out) and Shared: 12. Background Jobs > `BotMoveJob`
- SPEC.md, 8. Join page and 8. Player screen (joining a room, the player screen's status area)
- `CLAUDE.md`, Testing (RSpec, specs in `spec/`, each file under 8 s)

## Scope

Only files under `spec/`. Each item ends with one definition in `spec/support/`, used by every caller, the file-local copies deleted. A module goes in `spec/support/` with `RSpec.configure { |config| config.include ..., type: ... }`, as `HostRoom` and `CreatePlayer` do; a helper only one shared context's files use may live in that context instead.

1. **The lowest-draw seam.** One `with_lowest_bot_draws { ... }` (or a name as plain): sets `Player.bot_random` to the double whose `rand` takes a range's minimum and 0 otherwise, yields, and resets it to `Random` in an `ensure`. Used by `spec/models/bot_timer_spec.rb` (its `lowest` let and the example's `ensure` go) and `spec/jobs/bot_move_job_spec.rb` ("chooses the Set through the seam")
2. **A bot's latest draw, run now.** One `run_bot_move(bot)` (or a name as plain): `BotMoveJob.perform_now(bot, bot.reload.bot_timer)`. Used by `spec/jobs/bot_submit_job_spec.rb`, `spec/requests/games/bot_mark_in_play_spec.rb` (its `bot_claims!` goes) and `spec/support/system/bots_play_fit.rb`, so it is included for job, request and system specs. `spec/jobs/bot_move_job_spec.rb` and `spec/models/bot_timer_spec.rb` keep calling the job with the number they test (`latest`, an older draw, 0)
3. **`sign_in_player(name: "Alice", color: "#E74C3C")`** for request specs: posts the join form in the example's own session and returns the player, setting a playing room back to waiting for the post and to playing after it, as `claims_spec`'s `sign_in` does. Used by the "games while playing" context (its own goes), `spec/requests/games/ready_spec.rb`, `ended_spec.rb`, `waiting_spec.rb`, and in place of `sign_in` in `spec/requests/claims_spec.rb`, `end_games_spec.rb` and `no_sets_spec.rb` (each `sign_in` goes, its calls renamed)
4. **`status`** for request specs: GETs the player screen and returns its `#controller_status` node. Used by the "games while playing" context, `waiting_spec.rb`, `spec/requests/bots_spec.rb` (its nested `status`) and `bot_mark_in_play_spec.rb` (whose `player_screen` is the same helper)
5. **`doc`** for request specs: the last response's body parsed with `Nokogiri::HTML`. Used by `settings_sources_spec.rb`, `card_colors_spec.rb`, `lobbies_spec.rb`, `themes_spec.rb`, and `bots_spec.rb`, whose `html` is the same helper
6. **`big_screen`** for request specs: GETs the room's big screen and returns `doc`. Used by `bots_spec.rb` and `bot_mark_in_play_spec.rb`. `spec/requests/focusable_ids_spec.rb`'s `big_screen` and `player_screen` collect focusable ids, a different helper: they are renamed (`big_screen_ids`, `player_screen_ids`) so no file shadows the shared name
7. **`show`**: GETs the player screen and expects `200`, in the "players" shared context all three include. Used by `spec/requests/players/controller_spec.rb`, `no_set_refusal_spec.rb` and `no_set_countdown_spec.rb`
8. **`version(stream)`**: the `data-version` number in a broadcast stream. Used by `spec/models/player_spec.rb` and `spec/models/game_spec.rb`. `spec/jobs/unlock_broadcast_job_spec.rb`'s `version(html)` reads a string and returns a string, a different helper: it is renamed so it does not shadow the shared one
9. **`micros(time)`**: used by `spec/models/player_spec.rb` and `spec/helpers/application_helper_spec.rb`
10. **`near_tie_lines { ... }`**: the logged `near_tie` lines while the block runs. Used by `spec/models/game_spec.rb` and `spec/requests/claims_spec.rb`

Must not touch: what any example asserts, `display_cookie_renewal_spec.rb`'s `join!` and the rate-limits spec's `join` (ticket 94 kept them apart), `spec/support/stale_claim.rb`'s `state` and `claims_spec`'s `state` (they read different records), inline `Nokogiri::HTML(response.body)` calls that are not a helper, and the helpers tickets 99 and 101 move.

## Acceptance criteria

- `def sign_in_player`, `def status`, `def doc`, `def big_screen`, `def show`, `def version`, `def micros` and `def near_tie_lines` each appear exactly once under `spec/`, in `spec/support/`
- `def sign_in(`, `def html`, `def bot_claims!`, `def lowest` and `let(:lowest)` appear nowhere under `spec/`, nor does `def player_screen` in `bot_mark_in_play_spec.rb`
- `Player.bot_random =` appears under `spec/` only inside the one seam helper
- `BotMoveJob.perform_now(` with `bot_timer` read from the bot appears only inside the one helper; `bot_move_job_spec.rb` and `bot_timer_spec.rb` still call the job with the numbers they test
- No `expect` is added, removed or loosened (the `200` check inside `show` stays one check)
- `git diff --stat` for the build shows only files under `spec/`
- `bin/test-all` names no spec file over 8 s

## Verification

`bin/test-all && bundle exec standardrb`

A refactor of specs, so no new example. Before changing anything, run `bundle exec rspec spec/models spec/jobs spec/helpers spec/requests` and keep the example count: the same count must pass after, along with `bundle exec rspec spec/system/bots` for `bots_play_fit.rb`.

## Out of scope

- The Set scan helpers (ticket 99) and the system spec helpers, `SWEEP_HEIGHTS` and the `CLAUDE.md` rule (ticket 101)
- Replacing inline `Nokogiri::HTML(response.body)` calls with `doc`
- One join helper for `join!`, `join` and `sign_in_player`
- Any change to `app/`, `config/` or `SPEC.md`

## Comments

Decided: `claims_spec`, `end_games_spec` and `no_sets_spec`'s `sign_in` folds into the one `sign_in_player`, which sets a playing room back to waiting for the post, because both join through the form in the example's own session and return the player, the playing room being the only difference. Instead of: two helpers.

Decided: `bots_spec`'s `html`, `bot_mark_in_play_spec`'s `player_screen` and `big_screen` count as copies of `doc`, `status` and `big_screen`, because each has the same body under another name. Instead of: matching by name only.

Decided: a file-local helper with a shared helper's name but a different job (`focusable_ids_spec`'s `big_screen` and `player_screen`, `unlock_broadcast_job_spec`'s `version`) is renamed, because a group's `def` silently replaces an included one and the shared name should mean one thing. Instead of: leaving the shadowing copies.

Decided: `bot_move_job_spec` and `bot_timer_spec` keep calling `BotMoveJob.perform_now` with their own numbers, because the draw number is what those examples test. Instead of: routing them through the latest-draw helper.

Decided: quick review 20261202-044359 defers the request-spec helpers 100 left written twice, because each has a plain fix under the one-home rule in `CLAUDE.md`, Testing. Instead of: a pending decision.

Deferred: Behind the scenes: finish one home for the player-screen request spec helpers. `spec/requests/players/no_set_refusal_spec.rb:13` and `spec/requests/players/no_set_countdown_spec.rb:11` each still define `let(:doc)`, a copy of `Screens#doc` (`spec/support/requests/screens.rb:5`), so drop both. Both files, and `spec/requests/players/controller_spec.rb:28`, define `let(:status)` reading `#controller_status` from the current response without a GET, which shadows the shared `Screens#status` (which GETs first) under the same name, against 100's own Decided line on shadowing names: give that reader one home in the "players" context (`spec/support/requests/players.rb`) under a name of its own and use it in all three. `agree_button` is defined in both no-Set files (`no_set_refusal_spec.rb:20`, `no_set_countdown_spec.rb:17`): one home in the same context. Search every request spec for any other `let`/`def` that repeats a `spec/support/` helper's body or shadows its name, and fold those in too. No example added, removed or weakened. Filed as 102.
