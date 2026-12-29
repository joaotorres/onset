# 254: Fix CI: CI

Status: deployed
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

Deferred (park): in `resize` (`spec/support/system/window.rb`), drop the 50 ms sleep or skip it on the first padding pass if the sweep specs (`big_screen_fit/waiting_sweep_*`, `ended_sweep`) run near the 8 s per-file limit, and reword the under-500px comment to say it pads until the height matches, the width staying at Chrome's 500px minimum. Parked in docs/tidy-backlog.md.

Deferred (batch spec-helpers): Give the system specs' viewport helper one name: drop `alias_method :emulate_viewport, :resize` from the "resizable window" context (`spec/support/system/window.rb`) and change the 25 `emulate_viewport(` calls (in `spec/support/system/big_screen_small.rb`, `play_area_fit.rb` and nine files under `spec/system/`, `account_links_layout_spec.rb` with 14 of them) to `resize(`, the name the other 208 calls use. Specs only, no behaviour changes. Also in: `spec/system/settings_menu/segment_space_spec.rb:72,80` writes the same `Emulation.setDeviceMetricsOverride` call out by hand, with an `after` (`:10`) that `restore_window` now makes for every example. Parked in docs/tidy-backlog.md.

Deferred (batch records): Remove the line dated 2026-12-24, "from 254", from `docs/tidy-backlog.md` (the one about the 50 ms sleep in `resize` and the under-500px comment in `spec/support/system/window.rb`): commit 02358fb replaced `resize` with one viewport emulation call, so there is no sleep or padding comment left to change. Parked in docs/tidy-backlog.md.
