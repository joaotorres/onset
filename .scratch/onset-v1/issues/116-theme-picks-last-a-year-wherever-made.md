# 116: A theme or Color-blind pick lasts a year wherever it was made

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Themes
Model:
Effort:
Changelog: A theme or Color-blind pick now lasts a year wherever you made it, even on a screen that never reloads.

## Request

A theme or Color-blind pick lasts a year wherever it was made: after a pick the settings menu sends one small background request and the server sends the cookie back with a fresh year; SPEC §8 Settings menu's "no request to the server" becomes "does not wait for the server" (pending decision from review 20261202-190208, option 4)

The owner picked option 4 of the review's pending decision. Safari keeps a cookie the page writes for 7 days only, and ticket 78's renewal happens only on a page load, so a pick made on an open player screen or big screen lapses unless some Onset page loads within a week. The pick must still show at once and still work with no connection; only the year waits on the request.

## Spec references

- Shared: 10. Cards and visual system > Themes, "Stored per browser"; > Palette, "Stored per browser"
- 8. Settings menu: "Picking" and "The year"
- Shared: 5. Routes: the `POST /display_preferences` route, its table row and the "Display preferences" rate limit
- Shared: 17. Telemetry > Privacy

## Scope

- A new `DisplayPreferencesController#create` for `POST /display_preferences` (route in `config/routes.rb`, §5). It reads `theme` (`device`, `light`, `dark`) and `card_colors` (`classic`, `colorblind`) from the JSON body. For each key holding an accepted value it writes that cookie: `light` or `dark` and `colorblind` with path `/`, a year, SameSite Lax, not HttpOnly; `device` and `classic` delete it (path `/`). A key that is missing or holds anything else leaves its cookie alone. Answers `204`, stores nothing, needs no room or player. Keeps Rails' CSRF protection (a bad token is the usual `422`) and the app's noindex header
- The accepted values and the cookie attributes have one source each: `ThemesHelper::THEMES` and a shared list for the card colors, and the attribute hash `RenewsDisplayCookies` writes today, extracted so the new controller and the renewal use the same, never a second copy
- `rate_limit to: 120, within: 1.minute, by: IP (the default), name: "display_preferences", with: :refuse_over_limit` on it
- `app/javascript/controllers/settings_controller.js`: after `pick` and `pickCardColors` change the page and write the cookies, call one `syncToServer()`. It does one request at a time, `fetch("/display_preferences", {method: "POST", keepalive: true, credentials: "same-origin"})` with the `X-CSRF-Token` header from the `csrf-token` meta (as `card_selection_controller.js` does), `Content-Type: application/json` and a body of both picks as `<html>` shows them (`this.theme`, `this.cardColors`). A pick made while one is out sets a dirty flag, and one more request goes when the first returns, carrying the picks as they are then. Any failure (a rejected fetch, a response that is not ok) writes both cookies again from the page's picks with the existing `store` rule, and sends nothing more. The request never blocks or delays the pick: the page and cookies change first, and no error reaches the screen or the console as an uncaught rejection. The event is still the pick's own (`theme_changed`, `card_colors_changed`); the request has none
- Update the comment atop `settings_controller.js` ("Picking never reaches the server") and the one atop `RenewsDisplayCookies`
- Must not touch: the layout's page renewal (every page still renews), `ThemesHelper`'s reading rule, the static error pages, the menu's markup, the radio and arrow-key behaviour, the events and their properties, `jt-telemetry` settings

## Acceptance criteria

- `POST /display_preferences` with `{theme: "light", card_colors: "colorblind"}` and a valid CSRF token answers `204` with a `Set-Cookie` for each of `theme=light` and `card_colors=colorblind`: path `/`, expiring a year from now (within a minute), SameSite Lax, no HttpOnly
- `{theme: "dark", card_colors: "classic"}` sets `theme=dark` and deletes `card_colors` (an expired `card_colors=` with path `/`); `{theme: "device"}` alone deletes `theme` and sends nothing for `card_colors`
- A missing key, or a value that is not accepted (`"purple"`, `""`, a number, an array), sends no `Set-Cookie` for that cookie, and the answer is still `204`
- A request with no room, player or session cookie is answered the same: `204`, no `403` or `404`
- A POST without a valid CSRF token answers `422` and sends no `Set-Cookie`
- The 121st request in a minute from one IP answers `429` with no body and no `Set-Cookie`; the first 120 are answered as above (rate limits spec context)
- The response has `X-Robots-Tag: noindex` and renders no layout; the pages' own renewal (`spec/requests/display_cookie_renewal_spec.rb`) stays green, `204` and `/clock` still send neither cookie through it
- System spec (the settings menu's folder): on a player screen, picking Dark sends exactly one `POST /display_preferences` carrying the two picks, after the page already shows Dark, and the `theme` cookie the browser holds afterwards expires about a year ahead. The same for picking Color-blind on the big screen
- A pick made while a request is out sends a second request with the later picks when the first returns, never two at once; two quick picks leave both cookies equal to the last pick (hold the first response in the test to prove it)
- With the request failing (a `422`, a `429` or a network error), the page still changes at once and both cookies equal the picks the page shows afterwards, with no error on the page; arrowing through the radios still sends one `theme_changed` per step
- A pick made with no connection still applies and sets the cookie; no `theme_changed` or `card_colors_changed` is sent twice or lost because of the request
- Every existing example in `spec/system/settings_menu`, `spec/system/card_colors` and the theme request specs stays green

## Verification

`bin/test-all && bundle exec standardrb`

Write first, and show they fail before the change: `spec/requests/display_preferences_spec.rb` (the request criteria above, the 429 one under the `"rate limits"` shared context in `spec/support/requests/rate_limits.rb`, since the test cache store never counts) and system examples in `spec/system/settings_menu/` for the request, the in-flight ordering and the failure fallback (one file for the server-sent year, one for the ordering and failures, each under 8 s; stub the route with a held or failing response in the browser, such as a Capybara request intercept the repo's system specs already use, else a `page.execute_script` wrapper around `window.fetch` that holds or rejects for `/display_preferences`). The criteria that only check the existing renewal pass before and after and guard the change.

## Out of scope

- Retrying a failed request, a queue that survives a closed tab, or any other durability beyond the page's own cookies
- A `jtTrack` event for the request, or any change to `theme_changed` and `card_colors_changed`
- Storing a pick on the server, per player or per game, or reading it from anywhere but the cookies
- Changing which pages renew the cookies, or the static error pages (they have no menu)
- A visual change: the menu shows nothing about the request
- Changing the cookies' names, lifetime, attributes or accepted values

## Comments

Decided: the request carries both picks in a JSON body and the server writes them, instead of renewing whatever cookies the request arrived with, because a response that landed after a later pick would then put the older cookie back in the browser (arrowing from Match device to Dark picks Light on the way); with the picks in the body the last request is always the last pick. Instead of: a bodiless request that renews the arriving cookies.

Decided: one request at a time with a dirty flag, as card picks already do, and a failed request writes the cookies again from the page's picks, because a failure after a stale answer would leave an older pick in the cookie. Instead of: debouncing only, or a fire-and-forget request.

Decided: no retry and no event for the request, because the next page load renews the pick anyway and the pick's own event already counts it. Instead of: a retry queue and a `display_preferences_synced` event.

Decided: the route is `POST /display_preferences`, rate limited at 120 a minute per IP and open to any browser, because the landing and How to play have no player cookie, and the limit leaves room for a table sharing one Wi-Fi address while only a script nears it. Instead of: a per-player key, or no limit.

Decided: Rails' CSRF protection stays on, because the page's token is always at hand and a cross-site POST that changes someone's theme is worth refusing for the cost of one header. Instead of: skipping forgery protection for this route.

Decided: no migration and no schema change, because nothing is stored on the server. Instead of: a preferences table.

Decided: Priority normal, Feature Themes (ticket 78's), Model and Security left empty, because it closes the narrow gap ticket 78 left (a pick made on a screen that loads no page, then no Onset page for a week, on Safari), and the cookies are display preferences with no identity (§17 Privacy), as 78 decided. Instead of: high, Model: fable or Security: yes.

Decided: no conflict with any open ticket, because none of the open tickets touches the settings menu, the display cookies or the routes this adds. Instead of: a blocker.

Deferred: Behind the scenes: `spec/requests/display_preferences_spec.rb` defines `set_cookie_lines` and `cookie_line(name)`, copies of `set_cookie_lines` and `renewed(name)` in `spec/requests/display_cookie_renewal_spec.rb` (same bodies), against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy". Move the Set-Cookie parsing to one module in `spec/support/` included for request specs, use it from both files, delete both copies, and check no other spec parses `Set-Cookie` the same way. No behaviour change. Filed as 119.

Decided: the duplicate helpers are a Deferred follow-up from the quick review 20261202-204819, because it is a plain fix with no user-visible change. Instead of: a pending decision.

Deferred: Behind the scenes: the system specs check that a cookie lands a year ahead three times over: `spec/system/settings_menu/display_preferences_year_spec.rb:10`, `spec/system/settings_menu/picking_spec.rb:24` and `spec/system/card_colors/picking_spec.rb:25`. Move the check to one helper in `spec/support/system/` (`display_preference_requests.rb` is the natural home), use it from all three, and check every other spec that reads a display cookie's expiry. Also, the request specs' `expect_year_long` (`display_preferences_spec.rb`) and `expect_renewed` (`display_cookie_renewal_spec.rb`) assert the same cookie attributes line for line: fold them into the Set-Cookie module the paragraph above asks for. No behaviour change. Filed as 163.

Decided: the repeated year-ahead check is a Deferred follow-up from the deep review 20261202-205336, because it is a plain fix with no user-visible change. Instead of: a pending decision.

Deferred: Behind the scenes: `docs/design-system.md` says in about line 396 that the settings controller only "writes the cookies", and about line 193 lacks the year-renewal and background-request sentences that SPEC.md carries (about lines 430 and 500, tickets 78 and 116). Bring both lines level with SPEC and search the design system for any other sentence about the settings controller or the display cookies that predates 116, with a changelog entry. Records only. Filed as 164.

Decided: the stale design-system lines are a Deferred follow-up from the deep review 20261202-205336, because SPEC is right and only the design system lags. Instead of: a pending decision.
