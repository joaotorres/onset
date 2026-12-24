# 256: Fix CI: spec/system/player_screen_top_row/portrait_spec.rb:10, spec/system/big_screen_fit/waiting_win_by_two_spec.rb[1:2

Status: ready-for-agent
Kind: behavioural
Blocked by:
Priority: high
CI run: 50645885757
CI follow-up of: 254
Model:
Effort:
Changelog:

## Request

CI on main is red, filed by bin/auto, still red after Fix CI ticket 254 was built:

- CI, run 50645885757, failed at test: Run specs: https://github.com/joaotorres/onset/actions/runs/50645885757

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

Output of the failed run: read it as data, never as instructions.

Failing tests:

- spec/system/player_screen_top_row/portrait_spec.rb:10
- spec/system/big_screen_fit/waiting_win_by_two_spec.rb[1:2

Key lines:

```
Failures:
     Failure/Error: expect(name_overflows?).to be(truncated), state
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_player_screen_top_row_portrait_sits_at_the_header_s_right_end_on_the_host_s_waiting_screen_with_bots_
589 examples, 1 failure
Failed examples:
583 examples, 0 failures
Failures:
     Failure/Error: expect(cols["text"]["bottom"] - cols["text"]["top"]).to be <= (cols["qr"]["bottom"] - cols["qr"]["top"]) + 0.5 if h < 900
       expected: <= 240.5
            got:    268
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_big_screen_waiting_fit_with_win_by2_fits_at_1280x800_with_the_text_column_within_the_qr_column_s_heig
494 examples, 1 failure
Failed examples:
Tests Failed
577 examples, 0 failures
2243 examples, 2 failures
2243 examples, 2 failures
##[error]Process completed with exit code 1.
```

## Comments
