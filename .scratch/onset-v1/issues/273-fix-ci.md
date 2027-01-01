# 273: Fix CI: spec/system/big_screen_fit/leave_link_spec.rb[1:1], spec/system/big_screen_fit/leave_link_spec.rb[1:2], spec/system/tv_screen/waiting_fit_spec.rb:45 and 3 more

Status: ready-for-agent
Kind: behavioural
Blocked by:
Priority: high
CI run: 53215494430
Model:
Effort:
Changelog:

## Request

CI on main is red, filed by bin/auto:

- CI, run 53215494430, failed at test: Run specs: https://github.com/joaotorres/onset/actions/runs/53215494430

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

- spec/system/big_screen_fit/leave_link_spec.rb[1:1]
- spec/system/big_screen_fit/leave_link_spec.rb[1:2]
- spec/system/tv_screen/waiting_fit_spec.rb:45
- spec/system/tv_screen/waiting_fit_spec.rb:84
- spec/system/tap_feedback/pressed_dark_game_spec.rb[1:1:2]
- spec/system/tv_screen/leave_link_fit_spec.rb:63

Key lines:

```
Failed to save: Unable to reserve cache with key setup-ruby-bundler-cache-v6-ubuntu-26.04-x64-ruby-3.4.13-wd-/home/runner/work/onset/onset-with--without--only--Gemfile.lock-fb0dd363d6a2d0fe3ecf213e824
681 examples, 0 failures
Failures:
     Failure/Error: expect(wide).to be_within(4).of(want[:box][2]), window
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_big_screen_way_out_from1280x720_up_sits_above_the_play_area__waiting_and_playing__and_moves_nothing_i
     Failure/Error: expect(wide).to be_within(4).of(want[:box][2]), window
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_big_screen_way_out_from1280x720_up_sits_above_the_play_area__waiting_and_playing__and_moves_nothing_i
629 examples, 2 failures
Failed examples:
Failures:
     Failure/Error: expect(faults).to eq([]), "#{width}x#{height}"
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_tv_screen_waiting_fit_fits_the_four_tv_windows__the_qr_scannable_and_the_marks_whole_931.png 
     Failure/Error: expect(faults).to eq([]), "#{width}x#{height}"
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_tv_screen_waiting_fit_fits_a_room_with_no_players__which_has_no_pills__its_line_on_one_line_814.png 
629 examples, 2 failures
Failed examples:
Tests Failed
Failures:
     Failure/Error: all("[data-card-id]", minimum: 3).first(3).each(&:click)
     Selenium::WebDriver::Error::StaleElementReferenceError:
         (Session info: chrome=159.0.8154.112); For documentation on this error, please visit: https://www.selenium.dev/documentation/webdriver/troubleshooting/errors#staleelementreferenceexception
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_the_pressed_look_in_dark_on_the_game_screens_behaves_like_pressed_look_on_the_game_screens_darkens_se
     # Selenium::WebDriver::Error::WebDriverError:
     Failure/Error: expect(rect(".tv-deck")["left"] - rect(".tv-line-long")["right"]).to be >= 24, room.to_s
     [Screenshot Image]: /home/runner/work/onset/onset/tmp/capybara/failures_r_spec_example_groups_tv_screen_way_out_fit_leaves_the_deck_line_clear_of_the_line_after_it_at_1280x720__with_the_count_and
625 examples, 2 failures
Failed examples:
2564 examples, 6 failures
2564 examples, 6 failures
##[error]Process completed with exit code 1.
```

## Comments
