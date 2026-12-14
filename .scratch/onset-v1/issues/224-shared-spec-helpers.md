# 224: Share the copied style and row spec helpers

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 213. Two system specs redefine a helper instead of sharing it, against CLAUDE.md Testing ("never as a second copy"): `spec/system/waiting_invite/qr_on_screen_spec.rb:34` copies `style(selector, property)` from the "theme" shared context (`spec/support/system/theme.rb:69`), so it should include that context; and `spec/system/bots/host_player_screen_spec.rb:9` and `spec/system/bots/host_player_screen_fit_spec.rb:9` (split for 218) both define `row`, the add-bot group's selector, which should move into a shared context in `spec/support/system/`.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
