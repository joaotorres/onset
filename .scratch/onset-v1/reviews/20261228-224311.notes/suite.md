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

- Spec: `Done: 260`. Left: 261, 262, 263, 264, 267, 268, 269, 271, other,
  range. No `Security 267:` or `Security 268:` line yet
- Standards: `Done: 262`. Left: 263, 264, 267, 268, 269, 271, other, range
