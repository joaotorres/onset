# 183: bin/test-all stops when the CSS build fails

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Test tooling
Model:
Effort:
Changelog: Behind the scenes: bin/test-all and bin/screens stop with the failing step's output when the test database or CSS build fails.

## Request

Deferred from 168. `bin/test-all` stops with the build's error when `bin/rails tailwindcss:build` fails, instead of discarding its output and exit status (so a fresh worktree build runs the suite on a missing `tailwind.css` and its layout specs fail far from the cause); the parallel test database step beside it likewise stops on failure. Found in the review after this ticket; it comes from commit c505350 (worktree builds), which has no ticket of its own.

## Spec references

No spec change: developer tooling, nothing a user of the app sees. SPEC says nothing about the test scripts; `CLAUDE.md`, Testing, names `bin/test-all` as the suite runner and Verification command, and `bin/screens`' own header comment describes it.

## Scope

The same flaw lives in two scripts, each preparing a fresh checkout with the same two steps (found by a search of `bin/`, `config/ci.rb` and `.github/workflows/ci.yml`):

- `bin/test-all` line 19 (parallel test databases, `parallel:create[8] parallel:load_schema[8]`, stdout discarded, exit status ignored) and line 20 (`bin/rails tailwindcss:build >/dev/null 2>&1`, all output and exit status discarded)
- `bin/screens` line 15 (`db:prepare` for the test database, same pattern) and line 16 (the same tailwind line)

For each of the four steps: when it fails, the script stops before running rspec, prints the step's own output (stdout and stderr) followed by one line naming the step that failed and saying the suite (or the screenshots) did not run, and exits with the step's exit status. When it succeeds it stays quiet, as now: capture its output and show it only on failure. Keep `set -o pipefail`, the existing guards (`[ -f storage/test8.sqlite3 ]`, `[ -f storage/test.sqlite3 ]`) and everything after the preparation unchanged. Update each script's header comment where it says how the run ends (test-all: "Ends with the combined ... line" now holds only when the suite ran).

Do not touch `config/ci.rb` or `.github/workflows/ci.yml`: both already chain these steps with `&&` and stop on failure. Do not touch `bin/setup`, which uses `system!`.

## Acceptance criteria

1. With the tailwind build failing, `bin/test-all` (full and with spec paths) prints the build's error, names the failed step, runs no spec and exits non-zero
2. With the parallel database step failing, `bin/test-all` prints the step's output, names it, runs no spec and exits non-zero
3. `bin/screens` behaves the same for its `db:prepare` and tailwind steps
4. With both steps succeeding, both scripts print nothing from them, and `bin/test-all` still ends with the combined "N examples, M failures" line and its exit status as before

## Verification

`bin/test-all && bundle exec standardrb`

No spec covers a bash script; check the failure path by hand before committing: add `@import "does-not-exist";` as the first line of `app/assets/tailwind/application.css` with the Edit tool, run `bin/test-all spec/models/game_spec.rb` and confirm it prints the tailwind error and the step line, runs no example and exits non-zero, then remove the line with the Edit tool and confirm `git status` shows the CSS file unchanged. Also `bash -n bin/test-all` and `bash -n bin/screens`. Running `bin/screens` itself is not required (it takes minutes); its two steps are the same code as test-all's.

## Out of scope

- A half-made database set: when `parallel:create` succeeds and `load_schema` fails, `storage/test8.sqlite3` exists and the next run skips the step. The failure is now shown at once, and `bin/setup` rebuilds them; changing the guard is not asked for
- Any change to how the suite runs, the slow-file check or the runtime log
- A shared helper script for the two scripts' preparation: two short copies stay inline

## Comments

Decided: the fix covers `bin/screens` lines 15-16 as well as `bin/test-all` lines 19-20, because both carry the same discarded-output, ignored-status preparation steps (loop-rules section 11, a fix covers the whole flaw). Instead of: fixing `bin/test-all` alone.

Decided: a failed step prints its own captured output, then one line naming the step, and the script exits with the step's status; a passing step stays silent, because the request asks it to stop with the build's error and a quiet success keeps the suite's output as it is. Instead of: letting the step's output stream always.

Decided: `Priority: low`, because it is a follow-up of 168 affecting only developer tooling when a preparation step fails, a rare case. Instead of: normal.

Decided: `Feature: Test tooling`, a new name, because no open or recent ticket's feature covers the test scripts. Instead of: Screen audit, which names only `bin/screens`.

Deferred (high): `bin/test-all` fails on this Mac since 1dd66c4 made the local system specs run in Chrome for Testing: 2565 examples, 16 failures, every example of `spec/system/static_error_pages/back_from_another_site_spec.rb` (12) and `spec/system/settings_menu/back_from_another_site_spec.rb` (4). With the eight browsers of `parallel_rspec -n 8` running at once, Back from another site reloads the page instead of restoring it from the back-forward cache (`window.__sameWindow` is nil after Back). Either file alone passes, and so does their 450-example group alone; without a4061e1's two flags (`--process-per-site`, `--disable-site-isolation-trials` in `spec/support/system/chrome_driver.rb`) the same 16 fail; with `SE_FORCE_BROWSER_DOWNLOAD=false` (the everyday Chrome) the run is 2564 examples, 0 failures. Why Chrome for Testing differs under load is not known. Make `bin/test-all` green again on this Mac with its defaults, since it is every ticket's Verification command, keeping Chrome for Testing (jt-playbook `TOOLCHAIN.md`, The test browser checklist) and without loosening or skipping those two specs or retrying examples; if that Chrome cannot keep the back-forward cache with eight browsers at once, say so on the ticket instead of going back to the everyday Chrome. Filed as 272.

Deferred (park): In `bin/test-all` and `bin/screens`, write the "run a preparation step quietly, and on failure print its output, a line naming the step and exit with its status" block once per script as a shell function (e.g. `prep "the tailwind build" bin/rails tailwindcss:build`), called for the database, tailwind and Chrome for Testing steps, with the same messages and exit statuses as now. Parked in docs/tidy-backlog.md.
