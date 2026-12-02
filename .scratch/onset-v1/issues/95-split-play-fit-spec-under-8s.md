# 95: Split the bots play-fit spec into files under 8 s

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the bots play-fit check now runs as one spec file per screen size, each well under the 8 s limit.

## Request

Deferred from 94. Behind the scenes: split `spec/system/bots/play_fit_spec.rb`, over 8 s since ticket 69, into files under 8 s each (its three sizes are one example loop, so a shared context for the setup and a file per size or two).

## Spec references

No spec change: specs and spec support only, nothing a user would notice. The examples keep checking what these already decide:

- SPEC.md, 8. Player screen (`/games/:code/controller`): no page scroll with 8 players and 18 cards
- SPEC.md, AI opponent > How a bot plays (a bot claims, finds its Set, can win)
- `CLAUDE.md`, Testing (each spec file under 8 s; split a slow file)

## Scope

Only files under `spec/`, in the shape `spec/system/game_over_standings/` already uses (one support file, one spec file per size):

1. **`spec/support/system/bots_play_fit.rb`**, new, opening with a comment that it is shared by the bots play-fit files:
   - `RSpec.shared_context "bots in play"`: `include_context "player screen"`, the current file's `before` (five names, no cards, three bots added hard, medium, easy while waiting, then playing with 18 cards on the board) and its `hard_bot` let, unchanged
   - `RSpec.shared_examples "bots in play fit" do |width, height|`: the current example, its title and every step and `expect` unchanged, with a one-line comment that it is one file per size so each stays under the spec-file time limit
2. **Three spec files** in `spec/system/bots/`, each `include_context "bots in play"` and `include_examples "bots in play fit"` with one size, keeping the current file's leading comment (its SPEC and DESIGN references):
   - `play_fit_portrait_spec.rb`: 375, 667
   - `play_fit_landscape_spec.rb`: 667, 375
   - `play_fit_computer_spec.rb`: 1024, 640
3. **Delete** `spec/system/bots/play_fit_spec.rb`

Must not touch: anything outside `spec/`, what the example asserts or the order of its steps, the "player screen" shared context, the other bots specs.

## Acceptance criteria

- `spec/system/bots/play_fit_spec.rb` no longer exists; `play_fit_portrait_spec.rb`, `play_fit_landscape_spec.rb` and `play_fit_computer_spec.rb` do, each with one example
- `bundle exec rspec spec/system/bots/play_fit_portrait_spec.rb spec/system/bots/play_fit_landscape_spec.rb spec/system/bots/play_fit_computer_spec.rb` runs 3 examples, 0 failures, the same 3 titles the old file ran
- No `expect` is added, removed or loosened, and the setup is the old file's, moved, not changed
- `git diff --stat` for the build shows only files under `spec/`
- `bin/test-all` names no spec file over 8 s

## Verification

`bin/test-all && bundle exec standardrb`

A refactor of specs, so no new example. Before changing anything, run `bundle exec rspec spec/system/bots/play_fit_spec.rb --format documentation` and keep its 3 example titles: the three new files must pass the same 3 titles after.

## Out of scope

- Splitting any other spec file. In the last full run (`tmp/parallel_runtime_rspec.log`) none is over 8 s; the nearest are `player_screen_theme/portrait_spec.rb` 7.6 s and `big_screen_fit/ended_spec.rb` 7.3 s. One is split only when `bin/test-all` names it run after run
- Speeding up the example itself, or changing the "player screen" shared context
- Any change to `app/`, `config/` or `SPEC.md`

## Comments

Decided: split the file though the last two runtime logs time it at 6.3 s and 7.0 s, because ticket 94's runs had it at 8.3 s and 8.5 s, so it flaps around the limit, and the request asks for the split outright, unlike ticket 92's, which said to close it as met if fresh runs named nothing. Instead of: wontfix as already met.

Decided: one file per size, named portrait, landscape and computer, with a shared context for the setup and shared examples for the example, because `spec/system/game_over_standings/fit_*_spec.rb` already splits a size loop that way and each file then runs one example of about a third of the old time. Instead of: two files, one with two sizes, which leaves less headroom.

Decided: the fix covers only this file, because no other spec file is over 8 s in the last full run, and `bin/test-all` splits only a file its warning names run after run. Instead of: also splitting the files at 7 to 8 s.

Decided: no spec change, because only files under `spec/` change and no user would notice. Instead of: a SPEC note on spec files.

Decided: Priority low and Feature AI opponent, because the file is under 8 s in the last full run and its example checks the bots in play from ticket 69. Instead of: normal, or ticket 94's Themes.
