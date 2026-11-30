# 92: Realtime claim and game-over spec files under 8 s

Status: needs-triage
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
