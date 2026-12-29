# Main session's notes, for the resumed review

Not a reviewer's file: it has no `Ticket`/`Done:` lines. Written by the main
session when both reviewers stopped at the budget check, so the resumed one
need not find these again.

## Copy pass

Not run: nothing user-facing changed after the last `copy pass` commit
(d4f7e98). Only specs, `bin/test-all`, `config/environments/test.rb`, records
and `CHANGELOG.md` (deploy output) did.

## Test suite

`bin/test-all && bundle exec standardrb` at 4083c69, run once while the
reviewers read (neither ran a spec): **2565 examples, 16 failures**, so
standardrb did not run. Every failure is in two files, every example of each:

- `spec/system/static_error_pages/back_from_another_site_spec.rb`: 12 of 12,
  failing in `away_and_back` (`spec/support/system/theme.rb:149`)
- `spec/system/settings_menu/back_from_another_site_spec.rb`: 4 of 4, at
  `expect_same_window`: `window.__sameWindow` is not `true` after Back

Both are the specs that go to another site and come Back to the same page
(the back/forward cache). The other six processes had no failure. Not
diagnosed, and not run again alone. Whole files failing, in two processes,
reads as a cause rather than load; the commits after the last green build
that change how the spec browser runs are the first place to look: a4061e1
(one renderer process per browser), 1dd66c4 (Chrome for Testing), 02358fb
(viewport emulated instead of the window resized). That is a guess, not a
finding. It belongs to the "other" group.

### Second session (2026-12-29), still not diagnosed

- `bin/test-all` again at c379e93 (same code): the same **2565 examples, 16
  failures**, the same two files, every example that goes away and Back
  (`window.__sameWindow` is nil after Back: the page was reloaded, not restored
  from the back-forward cache). Steady, not load. standardrb still not run.
  The run also named four slow files (over 8 s in two runs):
  `big_screen_fit/waiting_option_lines_2_spec.rb`,
  `game_over_standings/fit_portrait_spec.rb`,
  `tap_feedback/pending_game_spec.rb`, `account_links_layout_spec.rb`
- `bundle exec rspec spec/system/settings_menu/back_from_another_site_spec.rb`
  alone: **5 examples, 0 failures**. So it depends on what ran before it in
  the same browser, not on the Chrome or the flags alone
- The two files fail in two different processes. Their process's file lists
  (`parallel_rspec spec -n 8 --runtime-log tmp/parallel_runtime_rspec.log
  --verbose-command`) share a `spec/system/browser_start/` file each
  (`no_retry_spec.rb`, `retry_spec.rb`), but
  `browser_start/retry_spec.rb` then the settings file passes (7 examples)
- Bisecting the settings file's process, the system specs before it in two
  halves, each followed by the settings file, **both pass**: (A)
  `account_deletion` to `caller_shades/layout_computer`, 55 examples; (B)
  `card_colors/picking` to `realtime_sync/claim`, 28 examples. So no single
  earlier file does it in that process. Not tried: both halves together (the
  count of pages or examples before it, such as the back-forward cache or the
  one renderer process of a4061e1 filling up), the non-browser specs before
  them, and `TEST_ENV_NUMBER` set as under `parallel_rspec`
- Next step for whoever resumes: run the settings file's whole process list
  in one `bundle exec rspec` (it should fail), then drop
  `--process-per-site` and `--disable-site-isolation-trials`
  (`spec/support/system/chrome_driver.rb:25-26`, a4061e1) and run it again.
  An env prefix (`SE_FORCE_BROWSER_DOWNLOAD=false ...`) is refused by the
  allow list here, so the everyday Chrome cannot be tried from this session

### Third session (2026-12-29), diagnosed to the commit

All at f3763af, the code of 4083c69. Probes were temporary edits to
`spec/support/system/chrome_driver.rb`, undone; the tree is clean of them.

- The dry run of the split (`parallel_rspec ... --verbose-command
  --test-options '--dry-run'`) put both files in one group of 52 files, 450
  examples. That group's system specs in one `bundle exec rspec`, ending with
  the settings file: 59 examples, 0 failures. The whole group alone through
  `parallel_rspec spec -n 8 --only-group 4 --group-by runtime`: **450
  examples, 0 failures**. So no earlier file does it: order is not the cause
- `bin/test-all` as it is, the same grouping: **2565 examples, 16 failures**,
  the same 16, all in that 450-example group. So it takes the eight browsers
  running at once
- `bin/test-all` without `--process-per-site` and
  `--disable-site-isolation-trials` (a4061e1): the same 16 failures. Not
  those flags
- `bin/test-all` with `SE_FORCE_BROWSER_DOWNLOAD` forced to `"false"` on
  line 4, the everyday Chrome, flags kept: **2564 examples, 0 failures** (one
  fewer: `test_browser_spec.rb` leaves its Chrome for Testing example out)
- So: 1dd66c4 (Chrome for Testing). With eight of them at once, Back from
  another site reloads the page instead of restoring it from the back-forward
  cache; one alone restores it. Why Chrome for Testing differs under load is
  not known (its version against the everyday Chrome's was not read: the
  command was refused)
- `bundle exec standardrb`: clean
- Follow-up for the report: `Deferred (high) on 183`, the closed ticket about
  `bin/test-all`, since no ticket holds 1dd66c4

## Leads the Standards reviewer saw in passing, not confirmed, not in its notes

- 263: the fade-probe helpers in `spec/system/tv_screen/arrival_spec.rb` and
  `band_clock_spec.rb` are near twins, and `flash!` is in three places
- 268: `choose_display_preference(:card_colors, ...)` is called three times in
  `app/controllers/tvs_controller.rb`
- other: `alias_method :emulate_viewport, :resize` in
  `spec/support/system/window.rb`, and the tidy-backlog line from 254 points at
  code that is gone
- Several of its smell lines say "counted in the range section", which is not
  written yet

## Where each reviewer is

After the third session (2026-12-29): the Standards reviewer stopped at the
budget check again (all models at 91%), so no report was written.

- Standards: `Done: other`. Left: **range only**, the section its ticket
  notes point at ("counted in the range section" under 191, 238/239/263,
  242/261, 246, 258, 260/264, 262). The 268 and `other` leads below are
  checked and in its notes. Two things it could not check from the repo:
  whether jt-playbook's TOOLCHAIN.md was updated for 1dd66c4 and a4061e1, and
  the code "from linkpass b0d9a7d" in `spec/support/system/browser_start.rb`
- Spec: `Done: 271`, then stopped at the same check. Left: **other and
  range**, neither started. `Security 267:` and `Security 268:` are written,
  both safe; no pending decision candidate; the five `Changelog:` lines of
  264 to 271 keep. Range leads still unchecked: SPEC §11, §4 `last_dealt`
  and Deck levels never name the TV screen; the GLOSSARY diff is read against
  SPEC for TV screen and Forfeit only (Host, Options control, Settings menu
  and the three game options are not)
- The suite is diagnosed (above): the resumed session need not run it again,
  only write the `Deferred (high) on 183` into the report

Earlier, kept for the record:

After the second session (2026-12-29), both stopped again at the budget check
(the week's pace, all models at 90%):

- Spec: `Done: 263`. Left: 264, 267, 268, 269, 271, other, range. No
  `Security 267:` or `Security 268:` line yet
- Standards: `Done: 267`. Left: 268, 269, 271, other, range. The two 263 leads
  above are confirmed and in its notes; the 268 lead and the two "other" leads
  are still unchecked. It also left a lead for 268, unchecked: 267's notes
  point at two notions of host, `Player#shows_bot_controls?`
  (`host_player_id`) drawing the Game options control and the `host_game`
  cookie answering it; whether 268 keeps them in step for a first joiner
  (worth the Spec reviewer's eye under `Security 268:` too)
