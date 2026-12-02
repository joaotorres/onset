# 96: A bot never calls SET! sooner than its level's delay after a board change

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: AI opponent
Model: fable
Effort:
Changelog: A bot no longer calls SET! sooner than its level's delay after the game starts or restarts, the board changes or a claim ends.

## Request

Deferred from 69. A bot never calls SET! on a board sooner than its level's delay. Today `Game#draw_bot_timers` (`app/models/game.rb:31`, `:339`) raises each bot's `bot_timer` only after the change commits, and after `broadcast_game_state` has rendered every region and player screen (after_commit callbacks run in the order defined, `load_defaults 8.1`). A `BotMoveJob` that was waiting on the game's lock during the change, or comes due in that window, still holds the latest number and claims a Set on the board just dealt or restarted, against SPEC AI opponent > How a bot plays, "each new draw replaces the bot's earlier one, which then does nothing when it runs out". Raise every bot's `bot_timer` inside the same transaction as the change (start, restart, a board change, a claim resolving), so a rollback undoes it and an old job then finds a stale number, and only enqueue the new `BotMoveJob`s after commit. Check every draw trigger and `Player#draw_bot_timer!`'s other callers the same way, with an example where an old job runs between the commit and the enqueue.

## Spec references

No spec change: the spec already says what the code breaks.

- AI opponent > How a bot plays (Its timer: "each new draw replaces the bot's earlier one, which then does nothing when it runs out")
- Shared: 12. Background Jobs (`BotMoveJob`: acts only while its number still equals `bot_timer`, read inside the game lock)
- Shared: 4. Data Model > `Player` (`bot_timer`: raised by each draw, written without callbacks)
- Shared: 6. Round State Machine (transitions run inside a transaction with the game lock; Server-side timers: jobs re-check state inside a transaction)

## Scope

Today the bots' draw happens wholly after the change commits: the room's after-commit work first broadcasts the game state to every screen, then raises each bot's `bot_timer` and enqueues its `BotMoveJob`. Between that commit and the raise, a `BotMoveJob` from the earlier draw (one that waited on the game lock during the change, or came due in that window) still finds its number current and calls SET! on the board just dealt, restarted or freed, sooner than its level's delay.

Split the draw in two:

- **The raise** of every bot's `bot_timer` happens inside the transaction of the change that triggers a draw, on every trigger the code has today: the room starting (the host's Start game and the ready vote), restarting (the big screen's Play again and the ready vote), the board changing (a correct claim, No Set dealing cards) and a claim resolving (correct, wrong, expired; by Submit, `ExpireClaimJob` or a bot's `BotSubmitJob`). Only while the room is playing after the change, as now. Still written without callbacks (no broadcast). A rollback undoes it
- **The enqueue** of each bot's new `BotMoveJob`, carrying the number the raise left, happens only after that transaction commits, and never when it rolls back. One job per bot per committed change, even when the transaction updates the game several times (a claim resolving and the board changing in one submit)

Touches the `Game` draw callbacks and `Player#draw_bot_timer!` (its only caller is the game's draw; split or replace it as the two halves need). `BotMoveJob`'s own check stays as it is: once the raise is in the transaction, its number comparison under the lock is enough.

## Acceptance criteria

- On each draw trigger listed in Scope, every bot's `bot_timer` is already raised when the change's transaction commits, before any of the room's after-commit work (the broadcasts) runs
- A `BotMoveJob` carrying a bot's previous number, performed right after the change commits and before the new jobs are enqueued (for instance from inside the room's broadcast), does nothing: no claim is taken and the board is untouched. One example for a board change (a correct claim) and one for a start or restart. Shown failing on today's code
- Each trigger still enqueues exactly one `BotMoveJob` per bot, carrying the bot's new number, with a delay within its level's range
- A change that rolls back raises no bot's `bot_timer` and enqueues no `BotMoveJob`
- A transaction that updates the game more than once (a correct Submit that removes a Set and releases the claim) still enqueues one job per bot, carrying the latest number
- No draw on a claim being taken, a No Set call or its refusal, or once the room ends; a person's `bot_timer` stays 0. The existing examples in the bot timer spec keep passing unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Write first, in the bot timer model spec: the stale-job examples (an old `BotMoveJob` run between the commit and the enqueue, for a correct claim and for a start), the rollback example extended to assert `bot_timer` is unchanged, and the one-job-per-bot example for a correct Submit. Show the stale-job examples fail before changing the code.

## Out of scope

- Cancelling queued jobs, or any change to `BotMoveJob`'s or `BotSubmitJob`'s own checks
- The bots' delays, the triggers themselves, or how a bot picks its Set
- The other timed jobs (`ExpireClaimJob`, `ExpireNoSetJob`, `ClearLastDealtJob`, `ClearClaimFlashJob`, `UnblockNoSetJob`, `UnlockBroadcastJob`): each checks state written inside the change's own transaction, so none has this flaw
- Any change to the broadcasts or their order

## Comments

Decided: no spec change, AI opponent > How a bot plays and §12 `BotMoveJob` already require an earlier draw to do nothing once a new one is made, because this only brings the code in line with them. Instead of: adding a transaction rule to §12.

Decided: the fix covers only the bot draw, because a search of every timed job found `bot_timer` is the one stale-check value written after commit; the others check claim, No Set, `last_dealt` and `flash_claim_id` state written inside the change's transaction. Instead of: reworking the other jobs too.

Decided: the raise happens only while the room is playing after the change, as the draw does now, because an old job already does nothing once the room is not playing. Instead of: raising on every status change, the end included.

Decided: a process that dies between the commit and the enqueue leaves the bots raised with no job, idle until the next draw trigger, because that is the same outcome as a crash after commit today and the next board change recovers it. Instead of: enqueuing inside the transaction, which a rollback of the game change would not undo in the separate queue database.

Decided: Model: fable, because this is a race over the game lock and transaction boundaries that every bot move depends on, where a wrong answer passes review easily. Instead of: the mode's default build model.

Decided: each bot's new number is read back inside the change's transaction, under the game lock, and kept for the enqueue, because a read after commit could pick up a number a later change already raised and enqueued, leaving two live jobs for one draw. Instead of: reading `bot_timer` again after commit.

Decided: a transaction that changes the game twice raises `bot_timer` once per change and enqueues one job per bot on the last number, because the criteria ask for one job on the latest number and only its being latest matters to `BotMoveJob`. Instead of: tracking whether the transaction already raised, to raise once.

Decided: `Player#draw_bot_timer!` is replaced by `Game#raise_bot_timers` (one `update_all` over the room's bots) and `Player#enqueue_bot_move(number)`, because the raise belongs to the game's change and the delay to the bot's level. Instead of: keeping a per-bot raise called in a loop.

Decided: the order-dependent failure the Verification run hit in `spec/system/keyboard_focus/big_screen_spec.rb` (it read a 403 an earlier example left in the browser's log) was fixed in a commit of its own with no trailer, because it is a test fix outside this ticket and no path it covers changes the game. Instead of: folding it into this ticket's commit, or rerunning until green.
