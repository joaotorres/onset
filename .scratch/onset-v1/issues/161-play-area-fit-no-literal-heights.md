# 161: Play area fit helper reads the height steps from one place

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Page layout
Model:
Effort:
Changelog: Behind the scenes: the big screen fit specs read the height steps from the stylesheet and check the join link and QR rules in one place.

## Request

Deferred from 112. Behind the scenes: ticket 101's criterion is "No literal list of height steps under spec/", yet `spec/support/system/play_area_fit.rb:128` (`join_link_style_misfits`) hard-codes the 1010, 900 and 768 steps (`height >= 1010 ? 32 : ...`) that `HeightSteps` already reads from the stylesheet, and the 13.8px tile cap is asserted in two places in the same file (about lines 109 and 164). Read the steps from `HeightSteps`, assert the cap once, and check every other `spec/support/system/` file for a literal height-step list or a repeated cap. No behaviour change.

## Spec references

No spec change: SPEC.md, 8. Big screen (`/games/:code`), the Fit bullet already states every rule these helpers check (the QR never under 160px, the link on one line under its tile and no wider than it, its font at most the tile's width divided by 13.8, the pill cap at half the row under 1080px tall and a third from 1080px). SPEC.md, Shared: 10. Cards and visual system, Visual system (the height steps). Nothing a user sees changes.

## Scope

Specs only, under `spec/`. The steps live in `app/assets/tailwind/application.css` as `@custom-variant h-under-N` lines, read by `HeightSteps` (`spec/support/height_steps.rb`).

- **One lookup by name.** Add `HeightSteps.step(name)`: the N of a declared `h-under-N` variant, read from `HeightSteps.variants`, raising `KeyError` when the stylesheet declares no variant of that name, so a renamed or dropped step fails loudly instead of checking a stale threshold. Test it in `spec/assets/height_variants_spec.rb` (that file's literal `[1080, 1010, 1000, 900, 820, 800, 768]` stays: it is the reader's own test, as ticket 101 left it)
- **Every height-step threshold in `spec/support/system/play_area_fit.rb` read through it:**
  - `join_link_style_misfits`: the 24px font check from `h-under-1080`'s step up; the line-height table (32px, 28px under `h-under-1010`, 24px under `h-under-900`, 20px under `h-under-768`) built in Ruby from `HeightSteps.step` and handed to the script as JSON, with the pixel values kept as they are; the "under 768px tall" column check from `h-under-768`'s step
  - `expect_pills_capped`: the half-row and third-of-row cap switch from `h-under-1080`'s step
- **Each link and QR rule asserted once.** `waiting_misfits` and `expect_join_link_under_qr` both check the QR's 160px floor, the link on one line and the link's font against the tile's width over 13.8. Move those, with `expect_join_link_under_qr`'s link-under-the-tile and no-wider-than-the-tile checks, into one script helper (such as `join_link_misfits`), so 13.8 and 160 each appear once under `spec/`. `expect_join_link_under_qr` asserts that helper and `join_link_style_misfits` are empty; `expect_waiting_fits_at` adds the helper to the misfits it checks; `waiting_misfits` keeps only the board, band and inside-the-board checks
- **The search the request asked for**, done in triage: no other file under `spec/support/system/` has a height-step threshold or a fit cap asserted twice. `rail_fit.rb`'s "under 1000px tall" is a comment; the window sizes in `FIT_SIZES`, `PLAYING_SIZES` and `resize` calls are SPEC's named windows, not steps
- **When a check newly run in the sweeps fails** (the link-under-tile and no-wider-than-tile checks now run at every swept height): the rule is SPEC's, already decided, so fix the CSS or markup to meet it in this ticket when the fix changes nothing else a user sees; a fix that needs more becomes a `Deferred:` paragraph and the check stays, marked pending with its reason
- Must not touch: anything under `app/` or `config/` except as the bullet above allows, `HeightSteps.sweep`, the heights the sweeps visit, the pixel values every check expects, and the `pills` helper (ticket 153 extends its parts list)

## Acceptance criteria

- `HeightSteps.step("h-under-900")` returns 900 and `HeightSteps.step("h-under-901")` raises `KeyError`, both asserted in `spec/assets/height_variants_spec.rb`
- No number 1080, 1010, 1000, 900, 820, 800 or 768 is compared with a window height anywhere in `spec/support/`; each such threshold comes from `HeightSteps.step`
- `13.8` appears once in code under `spec/`, as does the QR's 160px floor
- At every waiting fit size and every height the waiting sweeps visit, the helpers check the same rules as before (QR floor, link one line, font cap, family, 24px from 1080px up, line height by step, the column under 768px, the pill cap) and also the link sitting under its tile and no wider than it
- Every big screen fit spec passes, and each changed spec file runs under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the two `HeightSteps.step` examples in `spec/assets/height_variants_spec.rb`, red until the method exists. Then move the thresholds and the link checks with `bundle exec rspec spec/system/big_screen_fit` green before and after. Show the line-height table still bites: briefly change the link's `h-under-900:leading-6` to `leading-5` in `app/views/games/_board.html.erb`, run a waiting sweep and see it red between 768 and 899px tall, then restore it before the Verification run.

## Out of scope

- Any change to what the big screen shows, or to the sizes and steps in the stylesheet or views
- Reading the expected line heights or sizes from the link's class list: the expectation would then come from the code it checks
- The inside-the-board and no-overflow checks written more than once (Deferred below)
- `FIT_SIZES.select { |_, h| h < 800 }` in `waiting_spec.rb` and `waiting_tall_spec.rb`: it splits the named windows across two files for time, not a height step
- The pill helper's parts list (153)

## Comments

Decided: no spec change, because SPEC §8 Big screen, Fit already states every rule the helpers check and nothing a user sees changes. Instead of: a SPEC note on the test helpers.

Decided: thresholds are looked up by variant name with `HeightSteps.step("h-under-N")`, raising on an unknown name, because the stylesheet names each step by its height (ticket 83), so a moved step is renamed and the lookup fails loudly. Instead of: indexing `HeightSteps.steps` by position, which silently shifts when a step is added, or parsing the link's class list, which reads the expectation from the code under test.

Decided: the scope covers the 1080 thresholds (the link's 24px font, the pill cap) and the QR's 160px floor and one-line check too, because they are the same flaw in the same file: a step written as a number, a rule asserted in both `waiting_misfits` and `expect_join_link_under_qr`. Instead of: only the 1010, 900 and 768 steps and the 13.8 cap the request names.

Decided: the one link helper holds the union of both copies' checks, so the sweeps gain the link-under-the-tile and no-wider-than-the-tile checks SPEC Fit states for every height, and a new failure follows Scope's sweep bullet. Instead of: keeping the two copies' differing check sets.

Decided: Priority low and Feature Page layout (112's), because this tidies test helpers with no change a user sees. Instead of: normal.

Decided: no `Blocked by:` on 153, though it edits the `pills` helper in the same file, because the two touch different methods. Instead of: serialising them.

Deferred: Behind the scenes: the inside-the-play-area check is written three times in `spec/support/system/play_area_fit.rb` (`expect_inside_board` in Ruby, and the loops in `waiting_misfits` and `ended_misfits` in JavaScript), and the no-page-overflow check twice (`card_misfits` there and `spec/support/system/window.rb`). Give each one script helper the others call. No behaviour change. Filed as 167.

Decided: the repeated inside-the-board and overflow checks are a Deferred follow-up, because they are a repeated rule rather than a height step or a cap, and folding them in doubles this ticket. Instead of: widening this ticket to them.

Triage 161, 2026-12-10: ready. Gate 5: no spec edit to check; open ticket 153 also edits `play_area_fit.rb` (the `pills` parts list) with no behaviour of its own, so no conflict.
