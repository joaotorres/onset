# 179: Use the shared game_result and focused_id helpers

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 156. Use the shared helpers where their bodies are still inlined: `game_result` in `spec/requests/account_deletion_spec.rb` and `spec/system/stats_layout_spec.rb` (include `GameResults` for system specs too, with keyword options for the extra columns the stats spec sets), and `focused_id` in `spec/system/settings_menu/closing_spec.rb`. Grep `spec/` for any other inline `GameResult.create!` or `document.activeElement.id` read of the same shape.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
