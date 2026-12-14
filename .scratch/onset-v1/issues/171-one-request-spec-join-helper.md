# 171: One request-spec join helper

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 166. One request-spec join helper in `spec/support/requests/players.rb`, as 166 gave the system specs: `join_as` in `spec/requests/players/claim_profile_spec.rb` (which also clashes by name with the system helper), `join` in `spec/requests/players/add_bot_row_spec.rb` and `spec/requests/in_game_rate_limits_spec.rb`, and `join_host` in `spec/requests/add_bot_buttons_spec.rb` all post the join form with small differences (session, return value, defaults); fold them into one helper with keyword options, and keep apart only those whose bodies cannot share it.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
