# 92: Realtime claim and game-over spec files under 8 s

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 75. Behind the scenes: bring `spec/system/realtime_sync/claim_spec.rb` and `spec/system/realtime_sync/game_over_spec.rb` under CLAUDE.md's 8 s limit. `bin/test-all` named both at 8.0 to 9.4 s in the Verification runs of tickets 84 and 86 (their last Decided lines), after ticket 75 closed on runs of 7.5 and 7.9 s. Each is a single example, so there is no group to split: take two fresh full runs first, and if either still names a file, find where its time goes (likely the "realtime sync" shared context's phones joining through the form in `spec/support/system/realtime_sync.rb`) and cut setup the example does not assert, such as creating the players in the database, without changing what it checks. Two full runs in a row naming no file over 8 s is the proof; close it as already met if the first two fresh runs name neither.

## Comments

Already met, by the request's own rule. Triage took two fresh full `bin/test-all` runs back to back at HEAD 2ff4149, both green (934 examples, 0 failures): `realtime_sync/claim_spec.rb` 3.6 s then 8.8 s, `realtime_sync/game_over_spec.rb` 5.0 s then 8.3 s. The slow-file warning names a file only when it is over 8 s in two full runs in a row, and it named neither. The first run's warning named `big_screen_fit/ended_spec.rb` (11.2 s after 12.1 s in the run before); the second timed it at 7.9 s and named nothing.

Decided: wontfix as already met, because the request says to close it so when the first two fresh runs name neither file, and `bin/test-all`'s rule is to split only a file its warning names run after run. Instead of: cutting the shared context's join-through-the-form setup for headroom, though the second run put both files just over 8 s again; if the warning names one, it is filed then.

Decided: `big_screen_fit/ended_spec.rb` is not folded in, because the warning named it once and the next run timed it under 8 s, which is the flapping `bin/test-all` says not to split for. Instead of: splitting it in this ticket on one warning.
