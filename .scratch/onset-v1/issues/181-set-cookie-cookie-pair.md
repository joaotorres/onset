# 181: SetCookie cookie_pair helper

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 163. `SetCookie` in `spec/support/requests/set_cookie.rb` gets a `cookie_pair(name)` for a Set-Cookie line's name=value part, used by `expect_year_long_cookie` and by `expect_deleted` in `spec/requests/display_preferences_spec.rb`, which also reads `path=/` through `cookie_attrs` instead of its own split.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
