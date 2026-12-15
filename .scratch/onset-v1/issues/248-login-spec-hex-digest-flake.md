# 248: login_spec email check flakes on a hex digest

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

login_spec "keeps the email out of the counts' table" (spec/models/login_spec.rb:127) fails about 1.5% of runs: it checks `LoginRequest.pluck(:key_digest).join` does not include "ada", which a random hex digest can. Make the check immune to hex.

Seen failing intermittently during chain run 2 (2026-12-15); a test bug, not an app bug.

## Comments
