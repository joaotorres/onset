# 136: Session renews on page loads only

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 130. a logged-in browser renews its session on every GET, not only on each page it loads as SPEC Accounts, Login says: `resume_session` in `app/controllers/concerns/authentication.rb` checks `request.get?`, so the `/clock` fetches each page makes (and any other GET a page fetches behind the scenes) each write the `sessions` row and both cookies again. Renewal runs on page loads only, and a spec shows a background GET writes nothing.

## Comments

Closed 2026-12-14: merged into 226.
