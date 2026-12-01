# 98: One home for the Set scan and the spec helpers still written twice

Status: split
Kind: behavioural
Blocked by:
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog:
Split: yes

## Request

Deferred from 94. Behind the scenes: one home for the Set scan and for the spec helpers still written more than once after 94, and the rule written down. (1) The Set scan: `Card.any_set_on?` (`app/models/card.rb:22`) and `BotMoveJob` (`app/jobs/bot_move_job.rb:14`) each walk `combination(3)` with `Card.valid_set?`, and 13 spec lines do it again to find a Set's or a non-Set's ids (`spec/models/bot_timer_spec.rb:26,28`, `spec/models/claim_spec.rb:14,18`, `spec/requests/in_game_rate_limits_spec.rb:37`, `spec/requests/claims_spec.rb:20,42,198`, `spec/support/system/claim_submit.rb:44,46`, `spec/jobs/bot_move_job_spec.rb:16`, `spec/jobs/expire_claim_job_spec.rb:10,40`): one `Card` method listing the Sets among some cards, used by both app callers, and one spec helper for a Set's and a non-Set's ids on a game's board. (2) `focused_label` and `focus(selector)`, the same in `spec/system/keyboard_focus/big_screen_spec.rb:10,14` and `player_screen_spec.rb:9,11`. (3) The lowest-draw `Player.bot_random` double with its reset, in `spec/models/bot_timer_spec.rb:8` and `spec/jobs/bot_move_job_spec.rb:29`, and `BotMoveJob.perform_now(bot, bot.reload.bot_timer)` in `spec/jobs/bot_submit_job_spec.rb:12`, `spec/requests/games/bot_mark_in_play_spec.rb:30` and `spec/support/system/bots_play_fit.rb:20`. (4) `sign_in_player` and `status`, in `spec/support/requests/games_playing.rb:5,16` and again in `spec/requests/games/ready_spec.rb:7`, `ended_spec.rb:7`, `waiting_spec.rb:7,12` and `spec/requests/bots_spec.rb:253`. (5) `SWEEP_HEIGHTS` (`spec/support/system/play_area_fit.rb:40`) lists the stylesheet's height steps by hand, which `spec/assets/height_variants_spec.rb` already reads from the CSS, so a moved step leaves the sweep off its edge. Search `spec/` for any other helper defined in two files and give each one home too. Then add one line to `CLAUDE.md`, Testing: a helper two spec files use lives in `spec/support/`, so later builds stop writing second copies.

## Comments

Decided: SPEC.md, Shared: 4 > Card shows `Card.sets_among(cards)`, lazy, in `combination(3)` order, with `any_set_on?` built on it, because the spec's Card block is code and would drift from the one Set scan otherwise. Instead of: "No spec change" and a stale block.

Decided: split into three, the Set scan (99), the request, model and job spec helpers (100), then the system spec helpers, `SWEEP_HEIGHTS` and the `CLAUDE.md` rule (101), chained 99, 100, 101, because the search for helpers defined twice found about 20 more copies than the request listed, about 50 files in all, more than one session holds, and the three share spec files. Instead of: one ticket.

Decided: the search for other helpers defined in two files counts same-body copies under another name (`html` for `doc`, `player_screen` for `status`, `sign_in` for `sign_in_player`) and renames a same-named helper with a different job, because a group's `def` silently replaces an included one. Instead of: matching by name only.

Decided: Priority low, because nothing is broken for a user and the open bot tickets matter more. Instead of: normal as 94 had, whose flaky lock is fixed.

Decided: Feature Claiming a SET, because the one app change is the Set scan the claims, a bot's move and the game's end read. Instead of: Themes, 94's, which none of this touches.

Decided: no `Blocked by:` edge to 90, 70, 62 or 48, because none moves these helpers; 101's check of `def` names catches a copy any of them adds before it is built. Instead of: waiting for the bot tickets.

Split into 99, 100, 101.
