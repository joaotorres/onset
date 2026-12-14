# 182: One start_with helper for system specs

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 166. One start-with-players helper for the system specs: `join(names:, cards:)` in `spec/support/system/claim_submit.rb` and `start_with(names, cards:)` in `spec/support/system/player_screen.rb` have the same body (`join_as` the first name, create the other players, start the game, deal the board), a second copy against CLAUDE.md's Testing rule. Keep one, named `start_with`, beside `join_as` in `spec/support/system/host_room.rb`, and point both contexts' callers at it.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
