# 96: A bot never calls SET! sooner than its level's delay after a board change

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 69. A bot never calls SET! on a board sooner than its level's delay. Today `Game#draw_bot_timers` (`app/models/game.rb:31`, `:339`) raises each bot's `bot_timer` only after the change commits, and after `broadcast_game_state` has rendered every region and player screen (after_commit callbacks run in the order defined, `load_defaults 8.1`). A `BotMoveJob` that was waiting on the game's lock during the change, or comes due in that window, still holds the latest number and claims a Set on the board just dealt or restarted, against SPEC AI opponent > How a bot plays, "each new draw replaces the bot's earlier one, which then does nothing when it runs out". Raise every bot's `bot_timer` inside the same transaction as the change (start, restart, a board change, a claim resolving), so a rollback undoes it and an old job then finds a stale number, and only enqueue the new `BotMoveJob`s after commit. Check every draw trigger and `Player#draw_bot_timer!`'s other callers the same way, with an example where an old job runs between the commit and the enqueue.

## Comments
