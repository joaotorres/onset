# 177: Split system spec files over 8 s

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 153. Split the system spec files `bin/test-all` names over 8 s by their describe groups, as CLAUDE.md's Testing rule asks: `spec/system/bots/host_player_screen_spec.rb` (9.8 to 10 s) and the others it names in a full run; `spec/system/big_screen_fit/waiting_remove_controls_spec.rb` sits at 7.8 s, split it too if a full run names it.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
