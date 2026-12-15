# 226: Auth session: renewal on page loads only, its specs, and the login-link log filter

Status: deployed
Security review: done 2026-12-15
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accounts
Model: fable
Security: yes
Effort:
Changelog: Behind the scenes: a login is renewed only when a page is opened, and a login link's token stays out of the server log even when its address has doubled slashes.

## Request

One build for three held follow-ups on the logged-in session and the login link, combined by the owner's backlog triage on 2026-12-14. Each original ticket's `## Request` has the detail.

- 136: session renewal runs on page loads only, not every GET (the `/clock` fetches today rewrite the `sessions` row and both cookies); a spec shows a background GET writes nothing. See 136-session-renews-on-page-loads-only.md
- 146: HEAD and POST examples for session renewal in `spec/requests/sessions_spec.rb` and `spec/requests/known_browsers_spec.rb`; HEAD stays in the renewal condition so Brakeman's VerbConfusion check keeps passing. See 146-spec-head-and-post-session-renewal.md
- 141: `LoginLinkPathFilter::TOKEN_PATH` matches repeated slashes (`//login/link/TOKEN`, `/login/link//TOKEN`) so a token is never logged, with a spec; plus that ticket's spec tidy-ups (other paths, query string, one shared log-capture helper). See 141-login-link-log-filter-tighten.md

## Spec references

- Accounts, Login: "Sessions last 1 year from last use" (what a page load is, added by this ticket) and "The known-browser cookie"
- Shared: 17. Telemetry, Privacy: the Rails log lines read `/login/link/[FILTERED]` however many slashes the path repeats, and the known gap on jt-telemetry's `redact_paths`
- Shared: 6. Round State Machine, Server-side timers: the `/clock` fetches each page makes

## Scope

Renewal (the `Authentication` concern's `resume_session` / `renew_session`):

- A logged-in browser's session is still resumed on every request, but renewed (the `sessions` row touched, the session cookie and the known-browser cookie written with a fresh year) only on a page load: a GET or HEAD whose request format is HTML. Keep `request.get? || request.head?` in the condition, adding the HTML check, so Brakeman's VerbConfusion check stays quiet
- `GET /clock` (JSON) and every POST, PATCH and DELETE resume the session without writing the row or either cookie
- Update the concern's comments to say page load as the spec defines it

Log filter (`LoginLinkPathFilter`):

- `TOKEN_PATH` allows one or more slashes before `login`, between `login` and `link` and before the token, so `//login/link/TOKEN`, `/login/link//TOKEN` and `/login//link/TOKEN` all print as a filtered path in the "Started" line, with no token anywhere in the log. Keep the query string after the filtered path as it is today

Specs:

- One log-capture helper in `spec/support/` (broadcast the Rails logger to a `StringIO` logger for a block, with a level argument, stop broadcasting in an `ensure`, return the text), used by `spec/requests/login_link_logging_spec.rb` (its `capture`) and `spec/requests/login_codes_spec.rb` ("what the logs keep", at the `:info` level), replacing both copies
- Renewal examples beside the existing ones in `spec/requests/sessions_spec.rb` ("a page a logged-in browser loads") and `spec/requests/known_browsers_spec.rb` (the renewal example)

## Acceptance criteria

1. A GET of an HTML page by a logged-in browser, 30 days after login, renews the session cookie and the known-browser cookie for a year and touches the `sessions` row (as today)
2. A HEAD of an HTML page does the same, for both cookies and the row
3. A logged-in `GET /clock`, 30 days after login, leaves the `sessions` row's `updated_at` unchanged and sends no `Set-Cookie` for `session_id` or `known_browser`
4. A logged-in POST (one that keeps the session, such as `POST /display_preferences`), 30 days after login, leaves the row unchanged and sends no `Set-Cookie` for `session_id` or `known_browser`
5. A logged-in browser stays logged in across 3 and 4: its next page load still shows **Your stats** and **Log out**
6. GET and POST of `//login/link/TOKEN` and `/login/link//TOKEN`, for a live token, log a "Started" line holding `/login/link/[FILTERED]`, and the token appears nowhere in the captured log
7. The "other paths unchanged" example also checks a `/games/:code` path, which logs as is
8. The query string example asserts `other=1` is still in the "Started" line after the filtered path
9. One log-capture helper in `spec/support/`, used by both log specs; no copy of the broadcast and stop-broadcasting code is left in either file
10. `bin/brakeman -q --no-pager` reports no warning

## Verification

`bin/test-all && bundle exec standardrb && bin/brakeman -q --no-pager`

Write first: criteria 3 and 4 (fail today: the `/clock` GET renews), 2, and 6 (fails today for both mangled paths). In a request spec a path starting `//` parses as a host: send `//login/link/TOKEN` with the path set in the Rack env (`PATH_INFO`) so it reaches the app as a browser would send it.

## Out of scope

- jt-telemetry's `redact_paths` matching only single slashes (SPEC Privacy, Known gap): the gem's fix, not this repo's
- A redirect from a mangled login link path to its single-slash form
- Treating Turbo's hover prefetch apart from a page load
- The theme and card colors cookies' renewal, which the layout already limits to rendered pages
- `Player#seen!` on player screen requests

## Comments

Decided: a page load is a GET or HEAD whose request format is HTML, redirects included, and SPEC Accounts, Login now says so, because the only background GET is the `/clock` JSON fetch and every page visit asks for HTML. Instead of: renewing from the layout as the display cookies do, which would drop HEAD and redirects and the VerbConfusion-safe condition.

Decided: Turbo's hover prefetch, an HTML GET, renews like a page load, because the player is on the site and a prefetch shows the page it renews for. Instead of: skipping renewal on `Sec-Purpose: prefetch`, one more check for no gain.

Decided: one ticket, no split, because each part is a few lines of code with its specs. Instead of: three tickets as filed.

Decided: the same single-slash match in jt-telemetry's `Redactor` (`redact_paths`, for PostHog and Sentry) is recorded as a known gap in SPEC Privacy and left to that repo, because the gem is shared by every app and Onset cannot change it here; the owner sends it to jt-telemetry. Instead of: an Onset-side redirect of the mangled path, which still leaves the redirecting request's URL in a sampled Sentry trace.

Decided: Model fable and Security yes, because the build changes when the session row and login cookies are written and what the logs keep of a login token. Instead of: the default model.

Decided: "asks for an HTML page" is read as `request.format.html?`, which also holds for a GET with no `Accept` header or `Accept: */*` (curl, a HEAD probe), because Rails answers those with the HTML page and the one background GET, the `/clock` fetch, sends `Accept: application/json`; the renewal specs send that header as the page does. Instead of: matching the `Accept` header for `text/html` by hand, a second rule beside the one Rails renders by.

Auth note for the security review: `Authentication#page_load?` now gates `renew_session` (GET or HEAD and HTML format); resuming, expiry after a year unused and logout are unchanged. `LoginLinkPathFilter::TOKEN_PATH` is `\A/+login/+link/+[^/?]+`.
