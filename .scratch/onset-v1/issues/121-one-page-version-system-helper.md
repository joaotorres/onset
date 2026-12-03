# 121: One shared page_version helper for system specs

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 104. Behind the scenes: the system specs' `page_version(id)` helper (`find("##{id}")["data-version"].to_i`) is defined in both `spec/system/stale_broadcasts_spec.rb` and `spec/system/pick_ring/stale_picks_spec.rb`; move it to one home under `spec/support/system/` that both include, and check every other system spec for a copy of the same helper.

## Comments
