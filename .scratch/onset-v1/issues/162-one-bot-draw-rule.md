# 162: One home for the bot's draw

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: a bot's timer is raised in one place, which the game and the bot's own move both use.

## Request

Deferred from 115. Behind the scenes: the bot's draw, `update_all("bot_timer = bot_timer + 1")` then enqueueing its move, is written in both `app/models/game.rb:354` and `app/jobs/bot_move_job.rb:32`, against this ticket's "one rule in `Game` and `BotMoveJob`". Give it one method on `Player` (or `Game`) that both call, so the raise and the enqueue cannot drift apart, check every other `bot_timer` write and every other `players.where.not(bot_level: nil)` (three in `game.rb`) for the same copy, and fix the stale header comment of `bot_move_job.rb`, which still describes the old restart rule. No behaviour change.

## Spec references

- SPEC.md, Shared: 4. Data Model, `Player` **Methods**: adds the scope `Player.bots` and the class method `Player.raise_bot_timers`, committed with this triage
- No behaviour change: SPEC.md, AI opponent > How a bot plays (Its timer; When it runs out), Shared: 4. Data Model (`bot_timer`) and Shared: 12. Background Jobs (`BotMoveJob`) stay as they read

## Scope

- **`Player.bots`**: a scope for the players with a `bot_level`. Every `players.where.not(bot_level: nil)` in `Game` becomes `players.bots`: the bot lookup in `remove_bot!`, the bots a draw raises, and the bot check in the bot's-own-Set test
- **`Player.raise_bot_timers`**: called on a relation of players, it raises `bot_timer` by one for the bots in it (it applies `bots` itself, so a person's count stays 0), in one `update_all` with no callbacks, then reads them back and returns `[bot, number]` pairs, each bot with its new `bot_timer`. The one place `bot_timer` is written
- **`Game`'s draw** (the `after_update` callback on the draw triggers): keeps its trigger, its playing check and its narrowing to the bot whose own Set it was, and gets its pairs from `Player.raise_bot_timers` instead of its own `update_all` and read-back. The enqueue stays after commit, as ticket 96 placed it
- **`BotMoveJob`'s redraw** on meeting another bot's claim: raises through `Player.raise_bot_timers` on that one bot and enqueues each pair with `Player#enqueue_bot_move(number)`, under the game lock as today, instead of its own `update_all` and `reload`
- **Comments**: `BotMoveJob`'s header states today's rule (SPEC AI opponent > How a bot plays, When it runs out): acts only for the bot's latest draw while the room plays and no claim runs; meeting another bot's claim it draws a new delay for itself, meeting a person's it does nothing, since that claim's end draws for every bot. `Player#enqueue_bot_move`'s comment names `Player.raise_bot_timers` as the raise half
- **The search the request asked for**, done in triage: the only `bot_timer` writes under `app/` are the two above; no spec under `spec/` writes it (they read it). The three `where.not(bot_level: nil)` are all in `Game`. `Player.claim_for`'s `bot_level: nil` selects people, not bots, and stays. In-memory `bot?` checks on loaded players are not this copy and stay
- Must not touch: when a draw happens or for which bots, the delays, the after-commit enqueue, any view, migration or telemetry

## Acceptance criteria

- `update_all` with `bot_timer` appears once under `app/`, in `Player.raise_bot_timers`; `where.not(bot_level: nil)` appears once, in the `Player.bots` scope
- `Player.raise_bot_timers` on a relation holding a bot and a person raises the bot's `bot_timer` by one, leaves the person's at 0, and returns only the bot with its new number (a model spec)
- `BotMoveJob`'s header comment and `redraw_after_bot_claim` match SPEC's When it runs out, with no line saying every claim end restarts every bot
- Every existing bot spec passes unchanged: `spec/models/bot_timer_spec.rb`, `spec/models/bot_spec.rb`, `spec/jobs/bot_move_job_spec.rb`, `spec/jobs/bot_submit_job_spec.rb`, `spec/requests/claim_picks_spec.rb`, each under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the `Player.raise_bot_timers` example (bot and person in one room, called on `game.players`), red until the method exists. Run the bot specs listed above green before and after the move, unchanged.

## Out of scope

- Any change to when bots draw, which bots draw, or the job's checks
- Moving the job's enqueue after commit, or the game's into its transaction
- A `people` scope for `Player.claim_for` or the in-memory `bot?` filters
- Renaming `Game`'s private draw callbacks

## Comments

Decided: the raise lives in a `Player` class method returning `[bot, number]` pairs, and the enqueue stays `Player#enqueue_bot_move(number)`, because `Game` must raise inside the update's transaction and enqueue after commit (ticket 96) while the job does both under its lock, so one method doing both would move one caller's enqueue and change behaviour. Instead of: one `Player#draw!` that raises and enqueues, or a method on `Game`.

Decided: `Player.raise_bot_timers` filters to bots itself, because SPEC 4 says `bot_timer` is always 0 for a person and the filter in one place keeps a caller from raising one. Instead of: trusting each caller's relation.

Decided: SPEC.md 4. Data Model's `Player` methods list names the new scope and class method, because that list names every public one. Instead of: no spec change.

Decided: Priority low, Feature AI opponent (115's), no `Model: fable`, because it moves one statement and a read-back behind unchanged specs with nothing a user sees. Instead of: normal.

Triage 162, 2026-12-10: ready. Gate 5: the only spec edit not yet deployed on the same line is 157's `shows_bot_controls?` rename in the `Player` methods list, a different method, so no conflict; 157 also edits `app/models/player.rb` (`host?`), a different method, so no `Blocked by:`.
