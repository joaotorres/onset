# 174: Tidy the waiting remove-controls fit spec

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 153. Tidy `spec/system/big_screen_fit/waiting_remove_controls_spec.rb`: drop the first example's inside-the-board and inside-a-pill checks that `expect_waiting_fits` already makes; write the truncated-pill example's box-inside-box check (and any other four-sided containment check in the file) through one shared helper in `spec/support/system/play_area_fit.rb` with the 0.5px slack; and have the add-bot tile fit example measure the add-bot group (`[role=group][aria-label='Add a bot']`), asserting it exists, not the `#room_tile` wrapper, which is an empty div that still passes without it.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
