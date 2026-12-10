# 163: One year-ahead cookie check in the system specs

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 116. Behind the scenes: the system specs check that a cookie lands a year ahead three times over: `spec/system/settings_menu/display_preferences_year_spec.rb:10`, `spec/system/settings_menu/picking_spec.rb:24` and `spec/system/card_colors/picking_spec.rb:25`. Move the check to one helper in `spec/support/system/` (`display_preference_requests.rb` is the natural home), use it from all three, and check every other spec that reads a display cookie's expiry. Also, the request specs' `expect_year_long` (`display_preferences_spec.rb`) and `expect_renewed` (`display_cookie_renewal_spec.rb`) assert the same cookie attributes line for line: fold them into the Set-Cookie module the paragraph above asks for. No behaviour change.

## Comments
