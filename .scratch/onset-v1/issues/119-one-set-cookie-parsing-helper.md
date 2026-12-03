# 119: One shared Set-Cookie parsing helper for request specs

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Themes
Model:
Effort:
Changelog: Behind the scenes: the two request specs that read Set-Cookie headers share one helper module.

## Request

Deferred from 116. Behind the scenes: `spec/requests/display_preferences_spec.rb` defines `set_cookie_lines` and `cookie_line(name)`, copies of `set_cookie_lines` and `renewed(name)` in `spec/requests/display_cookie_renewal_spec.rb` (same bodies), against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy". Move the Set-Cookie parsing to one module in `spec/support/` included for request specs, use it from both files, delete both copies, and check no other spec parses `Set-Cookie` the same way. No behaviour change.

## Spec references

No spec change: test-only. The behaviour the specs check stays as SPEC.md, 5. (POST /display_preferences) and 10. Themes and Palette ("Stored per browser") already state it. The rule being met is CLAUDE.md, Testing, on helpers two spec files use.

## Scope

Behind the scenes, `spec/` only. Search done: the only specs that read `response.headers["Set-Cookie"]` are `spec/requests/display_preferences_spec.rb` and `spec/requests/display_cookie_renewal_spec.rb`. Every other spec that mentions cookies reads them through the request jar (`cookies[...]`) or the browser driver (`spec/system/`, Selenium cookie objects), which is a different mechanism and not the flaw. The flaw is wider than the two line-lookup helpers: both files also repeat, line for line, the check that a cookie is year long (`line.split(/;\s*/)`, first part `name=value`, attributes `path=/` and `samesite=lax`, no `httponly`, `expires` within a minute of one year from now): `expect_year_long` in the first, `expect_renewed` in the second.

- Add one module `spec/support/requests/set_cookie.rb` (the shape of `spec/support/requests/host_room.rb`: a module plus `RSpec.configure { |config| config.include SetCookie, type: :request }`). It holds `set_cookie_lines`, `cookie_line(name)` (the first Set-Cookie line starting `name=`, else nil) and `expect_year_long_cookie(name, value)` (fails with "no Set-Cookie for <name>" when the line is missing, then the checks both copies make today).
- `display_preferences_spec.rb` and `display_cookie_renewal_spec.rb` use the module and lose their own `set_cookie_lines`, `cookie_line`, `renewed`, `expect_year_long` and `expect_renewed`. Call sites change to `cookie_line` and `expect_year_long_cookie`. `expect_deleted` has one caller and stays in `display_preferences_spec.rb`, reading `cookie_line` from the module.
- `display_cookie_renewal_spec.rb` has no `type:` and relies on its folder for the spec type: confirm the module reaches it (the folder inference does), and add no `type:` if it does.
- Touch no file in `app/`, no system spec, no other request spec.

## Acceptance criteria

- `set_cookie_lines`, `cookie_line` and the year-long check are defined once, in `spec/support/requests/set_cookie.rb`, included for request specs.
- Neither `display_preferences_spec.rb` nor `display_cookie_renewal_spec.rb` defines `set_cookie_lines`, `cookie_line`, `renewed`, `expect_year_long` or `expect_renewed`.
- No other file under `spec/` reads `response.headers["Set-Cookie"]`.
- Every example in the two files still passes and checks the same things: no example is added, dropped or loosened.
- `bin/test-all` is green with no spec file over the 8 s limit.

## Verification

`bin/test-all && bundle exec standardrb`. A refactor: first run `bundle exec rspec spec/requests/display_preferences_spec.rb spec/requests/display_cookie_renewal_spec.rb` and note the example count, then run it again after the change and expect the same count, all green. Before closing, Grep `spec/` for `Set-Cookie` and `def set_cookie_lines` and expect the module as the only definition.

## Out of scope

- The system specs' year-long checks on Selenium cookie objects (`display_preferences_year_spec.rb`, `picking_spec.rb`, `card_colors/picking_spec.rb`): a different mechanism.
- Any change to `app/`, to the cookies the server sends or to what an example asserts.
- Moving `expect_deleted` or the other local helpers of the two files into the module.

## Comments

Deferred: Behind the scenes: the three system specs that check a display cookie's year-long expiry (`spec/system/settings_menu/display_preferences_year_spec.rb`, `spec/system/settings_menu/picking_spec.rb`, `spec/system/card_colors/picking_spec.rb`) each repeat `expect(cookie[:expires].to_time).to be_within(1.day).of(1.year.from_now)`; if the repeat is worth a shared helper in `spec/support/system/`, make one. No behaviour change. Filed as 120.

Decided: the year-long assertion moves into the module with the line lookup, because it is the same copied code in the same two files and leaving it would keep a second copy. Instead of: moving only `set_cookie_lines` and `cookie_line`.

Decided: the system specs' year-long checks are left out and filed as a Deferred follow-up above, because they read browser cookie objects, not Set-Cookie headers, so they are not the flaw this ticket fixes. Instead of: folding them in.

Decided: Priority low, because it is a test tidy-up with no user-visible change. Instead of: normal.

Decided: Feature Themes, because the ticket it was deferred from (116) belongs to it and the specs check the display cookies. Instead of: leaving it blank.
