# 248: login_spec email check flakes on a hex digest

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accounts
Model:
Effort:
Changelog: Behind the scenes: a sign-in test no longer fails now and then on a random digest.

## Request

login_spec "keeps the email out of the counts' table" (spec/models/login_spec.rb:127) fails about 1.5% of runs: it checks `LoginRequest.pluck(:key_digest).join` does not include "ada", which a random hex digest can. Make the check immune to hex.

Seen failing intermittently during chain run 2 (2026-12-15); a test bug, not an app bug.

## Spec references

No spec change: a test fix only. `## Shared: 4. Data Model`, `### Account tables` (`login_requests` keyed by a digest of the email, never the email) and `## Accounts`, `### Codes and limits` already cover what the example checks.

## Scope

- `spec/models/login_spec.rb`, the example "keeps the email out of the counts' table" in `describe "3 codes per email in 10 minutes"`: replace the substring check on the joined digests with checks a random hex digest cannot match by chance. Every `LoginRequest.pluck(:key_digest)` value matches `/\A\h{64}\z/` (as the sibling "keeps the address out of the counts' table" does), and none equals or contains the email `ada@example.com` (its `@` and `.` cannot occur in hex). Keep the existing check that the email's own digest (`LoginKey.email(email)`) is among them
- Must not touch app code, `LoginKey`, or any other example

## Acceptance criteria

- The example no longer searches digest text for a fragment made only of hex-possible letters ("ada" or similar)
- It still fails if a `login_requests.key_digest` held the email in clear text (check by temporarily writing the email as a `key_digest` and seeing the example go red, then reverting)
- It still checks the email's digest is stored
- `bundle exec rspec spec/models/login_spec.rb` passes; the file stays under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

No new test first: the change is to the test itself. Before editing, confirm the flake's cause by reading `LoginKey.digest` (hex output, 64 characters).

## Out of scope

- Other specs' `not_to include` checks: the sweep below found none that can match a random value by chance
- Any change to how digests are made or stored

## Comments

Decided: the check becomes "every key_digest is 64 hex characters and none holds `ada@example.com`", because hex-only text cannot hold the email's `@` and `.`, so it can never match by chance, and it mirrors the IP example beside it. Instead of: seeding the digest, or retrying the example.

Decided: the fix stays in this one example, because a search of `spec/` for substring checks on digests or random values found no other that can match by chance (login_spec.rb:311 compares whole array elements, login_links_spec.rb:236 searches a 64-character digest for a 40-plus-character token, system/login_spec.rb:41 searches event JSON that holds no digests). Instead of: rewriting those checks too.

Decided: retried the Verification command after two full runs failed only in unrelated system specs under load (pick_ring/dark, tap_feedback, tap_card_claim), each passing alone; the third run passed, because this ticket touches only a model spec. Instead of: parking the ticket.
