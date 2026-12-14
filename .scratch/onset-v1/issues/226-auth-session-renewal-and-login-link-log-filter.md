# 226: Auth session: renewal on page loads only, its specs, and the login-link log filter

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

One build for three held follow-ups on the logged-in session and the login link, combined by the owner's backlog triage on 2026-12-14. Each original ticket's `## Request` has the detail.

- 136: session renewal runs on page loads only, not every GET (the `/clock` fetches today rewrite the `sessions` row and both cookies); a spec shows a background GET writes nothing. See 136-session-renews-on-page-loads-only.md
- 146: HEAD and POST examples for session renewal in `spec/requests/sessions_spec.rb` and `spec/requests/known_browsers_spec.rb`; HEAD stays in the renewal condition so Brakeman's VerbConfusion check keeps passing. See 146-spec-head-and-post-session-renewal.md
- 141: `LoginLinkPathFilter::TOKEN_PATH` matches repeated slashes (`//login/link/TOKEN`, `/login/link//TOKEN`) so a token is never logged, with a spec; plus that ticket's spec tidy-ups (other paths, query string, one shared log-capture helper). See 141-login-link-log-filter-tighten.md

## Comments
