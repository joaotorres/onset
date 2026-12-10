# 163: One year-ahead cookie check in the system specs

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Themes
Model:
Effort:
Changelog: Behind the scenes: the login and display cookie specs read Set-Cookie attributes and expiry from one shared helper.

## Request

Deferred from 116. Behind the scenes: the system specs check that a cookie lands a year ahead three times over: `spec/system/settings_menu/display_preferences_year_spec.rb:10`, `spec/system/settings_menu/picking_spec.rb:24` and `spec/system/card_colors/picking_spec.rb:25`. Move the check to one helper in `spec/support/system/` (`display_preference_requests.rb` is the natural home), use it from all three, and check every other spec that reads a display cookie's expiry. Also, the request specs' `expect_year_long` (`display_preferences_spec.rb`) and `expect_renewed` (`display_cookie_renewal_spec.rb`) assert the same cookie attributes line for line: fold them into the Set-Cookie module the paragraph above asks for. No behaviour change.

## Spec references

No spec change: tests only. What the specs check stays as SPEC.md already states it: Shared: 10. Cards and visual system, Palette and Themes ("Stored per browser", a year long), 8. Settings menu ("The year"), and Accounts, Login ("Sessions last 1 year from last use", "The known-browser cookie"). The rule being met is CLAUDE.md, Testing: "A helper two spec files use lives in `spec/support/` ... never as a second copy".

## Scope

Behind the scenes, `spec/` only.

Both halves of the request are already built: ticket 120 (`d95f022`) put the system specs' check in one `expect_year_ahead(cookie)` in the `"theme"` context of `spec/support/system/theme.rb`, used by all three files the request names, and ticket 119 (`8bc00ed`) put the request specs' `expect_year_long` and `expect_renewed` into `expect_year_long_cookie` in `spec/support/requests/set_cookie.rb`. A search of `spec/` for `1.year.from_now`, `expires=`, `httpdate` and `split(/;` finds no other display cookie expiry check.

The same flaw still lives in two request specs for the login cookies: each writes out its own copy of the Set-Cookie attribute and expiry parsing the module already does.

- `spec/requests/sessions_spec.rb`: `session_cookie_attrs` (line 7) and `session_cookie_expiry` (lines 9 to 11) for `session_id`
- `spec/requests/known_browsers_spec.rb`: `cookie_attrs` (line 9) and `cookie_expiry` (lines 11 to 13) for `known_browser`, the same bodies with another name
- `spec/requests/display_preferences_spec.rb`, `expect_deleted` (lines 8 to 14): parses the line and its `expires=` part by hand again
- `spec/support/requests/set_cookie.rb`, `expect_year_long_cookie`: the parse the others copy

Do this:

- Add to the `SetCookie` module `cookie_attrs(name)` (the parts after `name=value` of `cookie_line(name)`, downcased) and `cookie_expiry(name)` (the `expires=` part of that line, read with `Time.httpdate`). `expect_year_long_cookie` uses both and keeps every check it makes today
- `sessions_spec.rb` and `known_browsers_spec.rb` lose their two local definitions and call `cookie_attrs("session_id")`, `cookie_expiry("session_id")`, `cookie_attrs("known_browser")` and `cookie_expiry("known_browser")`
- `expect_deleted` stays in `display_preferences_spec.rb` (one caller) but reads `cookie_expiry(name)` from the module instead of parsing the line itself; its `name=` and `path=/` checks stay
- Each example keeps its own `be_within(1.minute).of(1.year.from_now)` or `be <= Time.current`: what an example asserts does not move or change
- Touch no file in `app/`, no system spec and no support file outside `spec/support/requests/set_cookie.rb`

## Acceptance criteria

- `cookie_attrs` and `cookie_expiry` are defined once under `spec/`, in `spec/support/requests/set_cookie.rb`, and no spec defines `session_cookie_attrs`, `session_cookie_expiry` or a local `cookie_attrs` or `cookie_expiry`
- `Time.httpdate` and `start_with?("expires=")` appear under `spec/` only in `spec/support/requests/set_cookie.rb`
- `expect_year_ahead` is still defined once, in `spec/support/system/theme.rb`, and `be_within(1.day).of(1.year.from_now)` appears nowhere else under `spec/system/` or `spec/support/system/`
- Every example in `sessions_spec.rb`, `known_browsers_spec.rb`, `display_preferences_spec.rb` and `display_cookie_renewal_spec.rb` still passes and checks the same things: none added, dropped or loosened
- `bin/test-all` is green with no spec file over the 8 s limit

## Verification

`bin/test-all && bundle exec standardrb`. A refactor of test code, so no test is written first: before the change run `bundle exec rspec spec/requests/sessions_spec.rb spec/requests/known_browsers_spec.rb spec/requests/display_preferences_spec.rb spec/requests/display_cookie_renewal_spec.rb` and note the example count, then run it again after and expect the same count, all green. Before closing, search `spec/` for `httpdate`, `def cookie_expiry`, `def cookie_attrs`, `def session_cookie` and `def expect_year_ahead`, expecting one hit each in its support file and none for `def session_cookie`.

## Out of scope

- `cookie_deleted?` in `spec/requests/account_deletion_spec.rb`: a different check (a regex for the 1970 date or `max-age=0` across the session, known-browser and display cookies), not a copy of the parse
- Folding each example's year-ahead expectation into a new matcher, or the system and request helpers into one: the system specs read Selenium cookie objects with a 1-day tolerance, the request specs a header with a 1-minute one (tickets 119 and 120)
- Any change to `app/`, to the cookies the server sends, or to what an example asserts

## Comments

Decided: ready, scoped to the login cookie specs' copies of the Set-Cookie parse, because the request's two halves are built (120 for the system specs, 119 for the request specs) and loop-rules section 11 has a fix cover every place the same flaw lives, which is now `sessions_spec.rb`, `known_browsers_spec.rb` and `expect_deleted`. Instead of: wontfix as already built, leaving four copies of the parse.

Decided: `cookie_attrs(name)` and `cookie_expiry(name)` join the `SetCookie` module and the year-ahead expectation stays written in each example, because the copies are the parse, and each example's tolerance is what it asserts. Instead of: an `expect_year_ahead_cookie(name)` helper that also hides the tolerance.

Decided: `Security:` left empty, because the change only renames how two specs read the session and known-browser cookies, with no app code touched. Instead of: `Security: yes`.

Decided: Priority low, because it is a test-code tidy-up with no user-visible change. Instead of: normal.

Decided: Feature Themes, the feature of 116, which it was deferred from, as 119 and 120 have it. Instead of: Accounts.

Deferred (minor): `SetCookie` in `spec/support/requests/set_cookie.rb` gets a `cookie_pair(name)` for a Set-Cookie line's name=value part, used by `expect_year_long_cookie` and by `expect_deleted` in `spec/requests/display_preferences_spec.rb`, which also reads `path=/` through `cookie_attrs` instead of its own split. Filed as 181.
