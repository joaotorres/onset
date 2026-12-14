# 176: One bounded tab_to helper for system specs

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 153. One `tab_to` helper in `spec/support/system/keyboard_focus.rb` for the "press Tab until X has focus" loops in `spec/system/bots/remove_bot_look_spec.rb` (`focus_by_keyboard`), `spec/system/bots/host_player_screen_spec.rb` and `spec/system/bots/add_bot_look_spec.rb`, failing after a bounded number of presses instead of looping until the suite timeout when a control never takes focus.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
