# 120: One shared year-long cookie expiry helper for system specs

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 119. Behind the scenes: the three system specs that check a display cookie's year-long expiry (`spec/system/settings_menu/display_preferences_year_spec.rb`, `spec/system/settings_menu/picking_spec.rb`, `spec/system/card_colors/picking_spec.rb`) each repeat `expect(cookie[:expires].to_time).to be_within(1.day).of(1.year.from_now)`; if the repeat is worth a shared helper in `spec/support/system/`, make one. No behaviour change.

## Comments
