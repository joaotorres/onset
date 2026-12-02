# 89: Render and broadcast no player screen for a bot

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: bots no longer get player screen updates nobody receives.

## Request

Deferred from 68. Behind the scenes: render and broadcast no player screen for a bot. `Game#broadcast_lobby_state` and `Game#broadcast_game_state` (`app/models/game.rb`) render `players/controller_status` for every player and send it to `player:<id>`, and `Player#broadcast_controller_status` does on every update of a player (a score, a lockout) and from `UnlockBroadcastJob`; a bot has no screen (SPEC §17), so each of its renders goes to a stream nobody holds, up to 7 a broadcast in a room of bots, and once the bots play (ticket 69) every bot's score write adds its own. Skip bots in each per-player broadcast, with a spec that a bot's stream gets nothing and a person's still gets everything.

## Spec references

- SPEC.md, Shared: 7. Realtime: Action Cable + Turbo Streams > Streams (the `player:#{player.id}` bullet: a bot has no player screen, every per-player broadcast skips bots)
- SPEC.md, Shared: 17. Telemetry > Game state events come from one player screen ("a bot has no screen")
- SPEC.md, AI opponent (a bot is a player Onset plays itself)

## Scope

Every place that renders `players/controller_status` to a `player:<id>` stream (searched: `app/models/game.rb`, `app/models/player.rb`, `app/jobs/unlock_broadcast_job.rb`; no other `player:` stream is broadcast to):

- **`Player#broadcast_controller_status`** (`app/models/player.rb`): returns at once for a bot, so its `after_update_commit` (a restart's `update!(score: 0, locked_until: nil)`, a wrong or expired claim's `update!`) and `UnlockBroadcastJob` send nothing for a bot. It takes optional `game:` and `flash_claim:` locals, passed through to the partial
- **`Game#broadcast_lobby_state`** and **`Game#broadcast_game_state`** (`app/models/game.rb`): their per-player loops call `player.broadcast_controller_status(game: self, flash_claim: ...)` with the locals each passes today (`nil` in the lobby, the game's flash claim in play), so the bot guard lives in one method
- `UnlockBroadcastJob`: unchanged beyond what the guard gives it; its `game:` scoreboard broadcast still goes out
- Must not touch: the `game:<code>` broadcasts (the big screen and every person's screen still show bots everywhere a player is), the `#controller_status` partial, `stream_version` (a bot's `updated_at` still counts in every version), ticket 69's bot timers and jobs

## Acceptance criteria

- In a waiting room of one person and two bots, `game.broadcast_lobby_state` sends nothing to either bot's `player:<id>` stream and one `#controller_status` replace to the person's
- In a playing room of one person and one bot, `game.broadcast_game_state` sends nothing to the bot's stream and one `#controller_status` replace to the person's, with the flash claim it carries today
- `bot.update!(score: 3)` sends nothing to the bot's stream; `person.update!(score: 3)` still sends one replace to the person's
- `UnlockBroadcastJob.perform_now(bot)` sends nothing to the bot's stream and still sends the `game:<code>` scoreboard; for a person it sends both as today
- Adding a bot (`POST /games/:code/bots`) still sends the lobby update to every person's stream and the `game:<code>` regions, and nothing to any bot's stream
- The existing suite passes unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Tests first, with `capture_turbo_stream_broadcasts` as `spec/models/player_spec.rb` and `spec/models/game_spec.rb` already do:

- Model specs in `spec/models/bot_spec.rb` (the bot's own file, keeping `game_spec.rb` under 8 s): the lobby and game state broadcasts, a bot's and a person's `update!`
- `spec/jobs/unlock_broadcast_job_spec.rb`: a bot gets nothing, the scoreboard still goes out
- One example in `spec/requests/bots_spec.rb` for the add's broadcasts

## Out of scope

- Skipping bots in any `game:<code>` broadcast, or in the partial's version
- Batching or deduplicating the person's broadcasts (a restart still sends one per person's `update!` plus the room's)
- Any change to how bots play (ticket 69) or are removed (ticket 48)

## Comments

Decided: SPEC Shared: 7 Streams gains the rule that a bot's `player:` stream gets nothing, because tickets 69, 70 and 48 add more broadcasts around bots and the rule should outlive this ticket's code. Instead of: No spec change under §17's "a bot has no screen".

Decided: the bot guard lives once, in `Player#broadcast_controller_status`, which the two `Game` loops call with their locals, because the three render sites are one broadcast and a fourth added later then inherits the guard. Instead of: `players.reject(&:bot?)` in each `Game` loop plus a guard in `Player`.

Decided: Priority low and no Model or Security flag, because no user sees the change, it only drops renders to a stream nobody holds, and it touches no auth. Instead of: normal.

Decided: Feature AI opponent, the parent's (68). Instead of: Live sync.
