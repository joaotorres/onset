# 120: One shared year-long cookie expiry helper for system specs

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Themes
Model:
Effort:
Changelog: Behind the scenes: the year-long display cookie check in system specs lives in one shared helper.

## Request

Deferred from 119. Behind the scenes: the three system specs that check a display cookie's year-long expiry (`spec/system/settings_menu/display_preferences_year_spec.rb`, `spec/system/settings_menu/picking_spec.rb`, `spec/system/card_colors/picking_spec.rb`) each repeat `expect(cookie[:expires].to_time).to be_within(1.day).of(1.year.from_now)`; if the repeat is worth a shared helper in `spec/support/system/`, make one. No behaviour change.

## Spec references

No spec change: tests only. The year-long cookie the specs check is what SPEC.md §8 Settings menu, "The year", already says; CLAUDE.md Testing sets the one-copy rule ("A helper two spec files use lives in `spec/support/`, in the shared context its callers include").

## Scope

Behind the scenes, `spec/` only. The flaw is the browser-side year-long expiry assertion, `expect(cookie[:expires].to_time).to be_within(1.day).of(1.year.from_now)`, written out in 3 places, one of them already wrapped in a local helper:

- Add `expect_year_ahead(cookie)` (the body `display_preferences_year_spec.rb` has today) to the `"theme"` shared context in `spec/support/system/theme.rb`, beside `cookie`, `theme_cookie` and `card_colors_cookie`, which return the cookie it takes.
- Delete the local `def expect_year_ahead` in `spec/system/settings_menu/display_preferences_year_spec.rb` (line 10); its two calls (lines 31 and 49) stay as they are.
- Replace the inline copies with `expect_year_ahead(cookie)`: `spec/system/settings_menu/picking_spec.rb` (line 24) and `spec/system/card_colors/picking_spec.rb` (line 25). All three files include `"settings menu"` or `"card colors"`, which include `"theme"`; confirm that for each before replacing.
- Leave alone: the two request specs' Set-Cookie year checks (`spec/requests/display_cookie_renewal_spec.rb`, `spec/requests/display_preferences_spec.rb`). They parse a response header with `Time.httpdate` and a 1-minute tolerance, a different assertion, and ticket 119 already moves them into its own request-spec module.
- Touch no app code, no view, no spec behaviour: each spec still asserts exactly what it did, with the same 1-day tolerance.

## Acceptance criteria

- `expect_year_ahead` is defined once in `spec/` (in `spec/support/system/theme.rb`), and no other spec or support file defines a method of that name.
- No system spec still writes `be_within(1.day).of(1.year.from_now)` itself: the only hit under `spec/system/` and `spec/support/system/` is inside the helper.
- The 3 places named in Scope call the helper and pass as before; the tolerance is unchanged.
- `bin/test-all` is green and no spec file goes over the 8 s limit it reports.

## Verification

`bin/test-all && bundle exec standardrb`. No test is written first: it is a refactor of test code, and the existing specs are the proof. Before running it, Grep `spec/` for `def expect_year_ahead` (one hit) and for `1.year.from_now` (the helper, plus the two request specs only).

## Out of scope

- Changing what any spec asserts, the 1-day tolerance, or adding the check to a spec that had none.
- The request specs' `Time.httpdate` Set-Cookie checks (ticket 119).
- Any app, view, CSS or SPEC change.

## Comments

Decided: the repeat is worth a shared helper, because the same assertion is written 3 times and one spec file already names it, so the helper exists and only needs a shared home (CLAUDE.md Testing, one copy). Instead of: leaving the 3 copies.

Decided: the helper goes in the `"theme"` context in `theme.rb`, beside the cookie readers it takes, because all three specs already include that context through `"settings menu"` or `"card colors"`. Instead of: a new module in `spec/support/system/`.

Decided: the request specs' year checks stay out, because they read a Set-Cookie header with a different tolerance and 119 owns them. Instead of: one helper for browser and header cookies.

Decided: Priority low, because it is a test-code tidy-up with no user-visible change. Instead of: normal.

Decided: Feature Themes, because the specs check the display cookies the theme and card color picks write, as 119 does. Instead of: leaving it blank.
