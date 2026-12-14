# 183: bin/test-all stops when the CSS build fails

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 168. `bin/test-all` stops with the build's error when `bin/rails tailwindcss:build` fails, instead of discarding its output and exit status (so a fresh worktree build runs the suite on a missing `tailwind.css` and its layout specs fail far from the cause); the parallel test database step beside it likewise stops on failure. Found in the review after this ticket; it comes from commit c505350 (worktree builds), which has no ticket of its own.

## Comments
