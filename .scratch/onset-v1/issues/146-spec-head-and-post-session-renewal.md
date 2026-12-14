# 146: Spec the HEAD and POST branches of session renewal

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 130. spec the HEAD branch of session renewal. Commit a27a85d made `resume_session` in `app/controllers/concerns/authentication.rb` renew on `request.get? || request.head?` (for Brakeman's VerbConfusion check), but every renewal spec (`spec/requests/sessions_spec.rb` "a page a logged-in browser loads", `spec/requests/known_browsers_spec.rb` around line 55) sends `get` only, and none checks that a POST renews nothing. Add a HEAD example and a POST example there, and keep HEAD in the condition when 136 narrows renewal to page loads, so the Brakeman CHECK keeps passing.

## Comments

Decided: filed as its own ticket beside 136, because 136 changes which requests renew while this only pins the current HEAD and POST behaviour in specs; triage of whichever runs second folds in the other's result. Instead of: merging into 136.

Closed 2026-12-14: merged into 226.
