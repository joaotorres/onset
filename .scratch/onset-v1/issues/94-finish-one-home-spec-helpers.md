# 94: Finish the one-home rule for spec helpers

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 84. Behind the scenes: finish the one-home rule for spec helpers after the tickets that landed beside 84, 85 and 86. `spec/support/system/chrome_driver.rb` patches Capybara's Chrome 158 storage reset twice (`ChromeResetWithoutWildcardOrigin` from 8c1d4ab and `ChromeStorageResetForAnyOrigin` from 2f3f4bc): the second is prepended last, runs first and never passes the "*" origin on, so the first is dead code; keep one. `html_data` is defined in `spec/system/settings_menu/other_tab_spec.rb` and `spec/system/settings_menu/back_from_another_site_spec.rb`, beside `data_theme` in `spec/support/system/static_error_pages.rb`; `away_and_back` in `spec/system/settings_menu/back_from_another_site_spec.rb` and `spec/system/static_error_pages/back_from_another_site_spec.rb`; `on(session)` in `spec/system/bots/add_bot_spec.rb`, `spec/system/telemetry_spec.rb` and `spec/support/system/realtime_sync.rb`: one of each in spec support. Ticket 68's specs build players with literal preset colors where the color is not the point, against ticket 86's "every other build uses the helper": use `create_player` in `spec/requests/bots_spec.rb`, `spec/helpers/tracking_helper_spec.rb`, `spec/system/bots/add_bot_spec.rb`, `spec/system/bots/add_bot_look_spec.rb` and the `person` helper of `spec/models/bot_spec.rb`, keeping the literals where an example checks which color is taken. `spec/requests/in_game_rate_limits_spec.rb` has three join helpers (`join`, `join_to`, `join_to_game`), repeats `expect_silent` inline and sets up a host's room four times, as `host_room` in `spec/requests/bots_spec.rb` does again: one of each. `spec/support/system/locked_entry.rb` locks both players for 5 seconds and then loads the player screen at three sizes, so a slow run renders the last one unlocked and fails: lock for longer than the example can take. No assertion changes, no file outside `spec/`, no spec file over 8 s.

## Comments
