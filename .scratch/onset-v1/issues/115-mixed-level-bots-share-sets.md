# 115: Mixed-level bots share Sets

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: AI opponent
Model:
Effort:
Changelog: Bots of different levels now share the Sets by pace, instead of the fastest bot taking every one.

## Request

Mixed-level bots share Sets: a bot's own Set restarts only that bot's timer, while anything a person does (a Set, a wrong claim, a No Set deal) and the start or restart still restart every bot's timer (pending decision from review 20261202-190208, option 1)

The owner picked option 1 of the review's pending decision. Today every bot restarts its delay on any board change, and the levels' delays do not overlap (Hard 6 to 15 s, Medium 15 to 30 s, Easy 30 to 50 s), so the room's fastest bot takes every bot Set and slower bots stay at 0. Against people nothing should change: a quick table still keeps every bot waiting. When the people stall, the bots share Sets by pace. SPEC's AI opponent > How a bot plays rule changes with it.

## Spec references

- SPEC.md, AI opponent > How a bot plays (Its timer; When it runs out), changed by this triage
- SPEC.md, Shared: 12. Background Jobs (`BotMoveJob`), changed by this triage
- SPEC.md, Shared: 4. Data Model (`Player`, `bot_timer`): unchanged, a draw still raises the bot's count

## Scope

The rule today lives in two places, both changed here:

- `Game#raise_bot_timers` and its trigger `bot_timers_due_change?` (`app/models/game.rb`): every bot's `bot_timer` is raised, and a job enqueued, on a start, a restart, a board change or a claim cleared. Keep that for every cause but one. When the change is a bot's own Set (the claim cleared is a bot's, `claim_player_id_before_last_save` names a bot, and the board changed in the same update), raise and enqueue for that bot alone: the other bots keep their `bot_timer` and their queued jobs, which stay the latest. A person's Set, a person's wrong or expired claim, a No Set deal, the start and the restart still draw for every bot. A game that ends in the update still draws nothing
- `BotMoveJob#perform` (`app/jobs/bot_move_job.rb`): when it is the bot's latest draw, the room is playing and the claim running is another bot's, the bot draws a new delay for itself alone (raise its `bot_timer`, enqueue its next job with its level's delay, through `Player#enqueue_bot_move`), still logging the lost race as `try_claim!` does today. When the running claim is a person's it does nothing, as today: the claim's end draws for every bot. Nothing else in the job changes
- Touch no view, no `Claim`, no migration, no telemetry

## Acceptance criteria

- A Hard bot's Set raises the Hard bot's `bot_timer` and enqueues one new job for it; a Medium and an Easy bot in the same room keep their `bot_timer` and enqueue nothing new, so their earlier jobs still act when they run out
- A person's correct claim, a person's wrong claim, a person's expired claim and No Set dealing cards each raise every bot's `bot_timer`, one job each (unchanged)
- Starting the room and Play again raise every bot's count (unchanged); nothing is raised or enqueued when the Set ends the game
- A bot's timer that runs out while another bot's claim is running raises that bot's own `bot_timer` and enqueues one new job for it, and the other bots' counts are not touched; the lost race is still logged
- A bot's timer that runs out while a person's claim is running does nothing: no raise, no job
- With three bots of different levels and no person acting, after a Hard bot's Set the Medium and Easy bots' still-queued jobs run their Sets in turn (a spec runs the jobs in order and sees each bot's score rise)
- A bot's timer that ran out with no Set on the board still does nothing until the board changes, as today

## Verification

`bin/test-all && bundle exec standardrb`

Tests first, red before the code: update `spec/models/bot_timer_spec.rb` (the trigger groups: "a bot's own claim submitted by BotSubmitJob", "each draw trigger raises every bot's number"), `spec/jobs/bot_submit_job_spec.rb` ("every bot draws again" becomes "only that bot draws again, the others keep their draw") and `spec/jobs/bot_move_job_spec.rb` ("does nothing during a claim, and logs the lost race" splits by whose claim it is). Add the three-level spec above. Keep each spec file under 8 s.

## Out of scope

- Changing the levels' delay ranges, or any bot's pace against people (a bot never restarts only itself after a person's action)
- Option 3 of the review (every bot keeping its own pace whoever finds a Set)
- Any new setting, label or text: the rule shows only in who scores
- Cancelling queued jobs (a stale one is still told apart by `bot_timer`)

## Comments

Decided: the rule is the review's option 1 as the owner picked it, one rule in `Game` and `BotMoveJob`, because the owner chose it. Instead of: leaving it (option 2) or every bot on its own pace (option 3).

Decided: a bot whose timer runs out while another bot's claim runs draws a new delay at once for itself, because the claim's end no longer restarts it and it would otherwise sit idle until a person acts, which is the same flaw this ticket fixes for slower bots. Instead of: leaving it idle, or restarting every bot at the claim's end, which is today's rule.

Decided: a bot meeting a person's claim still does nothing, because that claim's end draws for every bot, so against people nothing changes. Instead of: redrawing at the timer too, which the claim's end would replace anyway.

Decided: no migration, because `bot_timer` already exists and only which bots it is raised for changes. Instead of: a new column.

Deferred: Behind the scenes: the bot's draw, `update_all("bot_timer = bot_timer + 1")` then enqueueing its move, is written in both `app/models/game.rb:354` and `app/jobs/bot_move_job.rb:32`, against this ticket's "one rule in `Game` and `BotMoveJob`". Give it one method on `Player` (or `Game`) that both call, so the raise and the enqueue cannot drift apart, check every other `bot_timer` write and every other `players.where.not(bot_level: nil)` (three in `game.rb`) for the same copy, and fix the stale header comment of `bot_move_job.rb`, which still describes the old restart rule. No behaviour change. Filed as 162.

Decided: the doubled bot draw is a Deferred follow-up from the deep review 20261202-205336, because it is a plain fix with no user-visible change. Instead of: a pending decision.
