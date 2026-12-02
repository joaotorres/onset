# 114: Player lockout claim memoized per render

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 111. Behind the scenes: `Player#lockout_claim` is not memoized, and the player screen's status panel and locked SET! countdown each call it, so one render looks the claim up twice, where 111's scope said to read it once. Memoize it per render (and keep `Player#lockout_reason` and `Player#lockout_seconds` on that one lookup).

## Comments
