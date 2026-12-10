# 156: One preload helper for the rate limit specs

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 62. Behind the scenes: `spec/requests/bot_rate_limits_spec.rb:15` defines `preload(scope, name, by, n)`, a second copy of the one in `spec/requests/in_game_rate_limits_spec.rb:32`, against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy". Move it into the "rate limits" shared context (`spec/support/requests/rate_limits.rb`), delete both copies, and check no other request spec defines the same helper again, running ticket 101's check for `def` names defined in two spec files. No behaviour change.

## Comments
