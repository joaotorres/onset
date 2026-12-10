# 166: One home for the system specs' guest join flow

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 154. Behind the scenes: one home for the system specs' guest join flow, a second player visiting the join page, filling in a name, optionally picking a swatch and clicking Join, then waiting for "You're in". It is copied about 20 times under `spec/system/` and `spec/support/system/`, among them `realtime_sync.rb`'s `join`, the telemetry spec's `join`, and the phone joins in the add bot and host player screen specs. Move it to one helper in `spec/support/system/` beside ticket 154's room set-up helpers and use it everywhere. No behaviour change.

## Comments
