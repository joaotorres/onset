# 162: One home for the bot's draw

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 115. Behind the scenes: the bot's draw, `update_all("bot_timer = bot_timer + 1")` then enqueueing its move, is written in both `app/models/game.rb:354` and `app/jobs/bot_move_job.rb:32`, against this ticket's "one rule in `Game` and `BotMoveJob`". Give it one method on `Player` (or `Game`) that both call, so the raise and the enqueue cannot drift apart, check every other `bot_timer` write and every other `players.where.not(bot_level: nil)` (three in `game.rb`) for the same copy, and fix the stale header comment of `bot_move_job.rb`, which still describes the old restart rule. No behaviour change.

## Comments
