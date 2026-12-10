# 154: One home for the bot system specs' room set-up

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 48. Behind the scenes: the system specs for bots each rebuild the same room set-up, against CLAUDE.md Testing, "never as a second copy": the host joining from their own browser is `host_joins` (`spec/system/bots/host_player_screen_spec.rb:12`), `host_screen_room` (`spec/system/bots/remove_bot_spec.rb:15`) and inline in `remove_bot_fit_spec.rb`, and opening the room as the big screen is `big_screen_room` (`remove_bot_spec.rb:7`), `host_big_screen` (`spec/system/keyboard_focus/big_screen_spec.rb:12`) and inline in `spec/system/bots/add_bot_spec.rb` and `spec/support/system/realtime_sync.rb`. Move each flow to one helper in `spec/support/system/`, use it from every file named, and check every other system spec for an inline copy. No behaviour change.

## Comments
