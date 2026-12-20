# 254: Fix CI: CI

Status: done
Kind: behavioural
Blocked by:
Priority: high
CI run: 50458816801
Model:
Effort:
Changelog: Behind the scenes: system specs wait for the browser window to reach its set size before measuring.

## Request

CI on main is red, filed by bin/auto:

- CI, run 50458816801, failed at test: Run specs: https://github.com/joaotorres/onset/actions/runs/50458816801

## Spec references

No spec change.

## Scope

What makes CI on main pass again: the failing tests, the code they test, or the workflow under .github/workflows. Nothing else.

## Acceptance criteria

- Before anything changes, the failure is reproduced the way CI runs it: the failing job's command, env and services, from its workflow under .github/workflows
- A flaky test has its cause fixed, never a retry
- The suite passes locally the way CI runs it

## Verification

The failing job's command, with the env and services its workflow sets.

## Out of scope

Retries, skipped or deleted tests, and loosened assertions.

## CI log

gh could not fetch the log: the build reads it with gh run view RUN --log-failed, or at the run's URL above.

## Comments
