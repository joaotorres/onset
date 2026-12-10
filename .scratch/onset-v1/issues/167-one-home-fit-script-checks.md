# 167: One script helper each for the inside-the-play-area and no-page-overflow checks

Status: deployed
Kind: behavioural
Blocked by: 161
Priority: low
Feature: Page layout
Model:
Effort:
Changelog: Behind the scenes: the inside-the-play-area and no-page-overflow spec checks each live in one script.

## Request

Deferred from 161. Behind the scenes: the inside-the-play-area check is written three times in `spec/support/system/play_area_fit.rb` (`expect_inside_board` in Ruby, and the loops in `waiting_misfits` and `ended_misfits` in JavaScript), and the no-page-overflow check twice (`card_misfits` there and `spec/support/system/window.rb`). Give each one script helper the others call. No behaviour change.

## Spec references

No spec change: specs only, no behaviour moves. The rules these checks assert stay as SPEC.md has them: 8. Big screen (`/games/:code`), the Fit bullet (everything inside the play area's own box, above the announcement band); Shared: 8. Views & UX (the pages these specs load). The rule for the move is CLAUDE.md, Testing ("a helper two spec files use lives in `spec/support/` ... never as a second copy").

## Scope

Specs only, under `spec/`. Build it on 161's `play_area_fit.rb`, after 161 has moved the link and QR checks out of `waiting_misfits`.

- **Inside the play area, one script.** In `spec/support/system/play_area_fit.rb`, one JavaScript function held in a Ruby constant (such as `INSIDE_BOARD_JS`, beside `FIT_SIZES`): given a list of selectors, it returns the misfits for the board ending under the band's top, a selector matching nothing (`no <selector>`), and each match's top or bottom more than 0.5px outside the board's, with the messages the JavaScript copies give today
  - `inside_board_misfits(selectors)` in the "play area fit" context evaluates it; `expect_inside_board(*selectors)` asserts that list is empty, its message naming what failed, instead of its own `rect` loop
  - `waiting_misfits` and `ended_misfits` keep their names (the sweeps and `ended_link_spec.rb` call them) and get their inside-the-board part from the same function, embedded in their script (`(#{INSIDE_BOARD_JS})(...)`) or by calling `inside_board_misfits`, whichever keeps the sweep to one script per window size
  - each selector list written once: the waiting list (`[data-qr-tile]`, `[data-join-here]`, `[data-hero-text] > p`, `#board li`, `#start_button`) and the ended list (`#board > p`, `#board h2`, `#board .w-56`, `#board form`, `#main_screen_link`) each become one constant that both the `expect_*_fits` helper and the sweep's misfits read
- **No page overflow, one script.** In `spec/support/system/window.rb`, one JavaScript function for the page's scroll numbers (`[document.documentElement.scrollHeight, innerHeight, scrollWidth, innerWidth]`, such as `PAGE_SCROLL_JS`) and one built on it for the overflow (such as `OVERFLOW_JS`: the page's height and width overflow and `main`'s, the three numbers `overflow` returns today)
  - `page_scroll` and `overflow` evaluate them; `card_misfits` embeds `OVERFLOW_JS` in its script instead of its own `d`, `m` and `over` lines, keeping its `overflow ${over}` misfit
  - a new `horizontal_scroll` in the "resizable window" context, from `page_scroll` (scroll width less inner width), replacing the inline copies of that measure: `landing_layout_spec.rb`'s own `horizontal_scroll` (removed, its three callers unchanged), `login_layout_spec.rb`'s last example and `claim_profile_spec.rb`'s long email example (each `eq(0)` as now)
  - `account_deletion_spec.rb`'s inline `scrollHeight <= innerHeight` reads `page_scroll` and keeps its `<=`
  - `byline_footer_fit_spec.rb`'s `scroll_height` reads `page_scroll`'s first number instead of its own script; its `inner_height` and `page_rect` stay for ticket 150
- Each check keeps its tolerance (0.5px for the board, exact zero for overflow), its threshold direction and the window sizes it runs at
- Before finishing, grep `spec/` for `scrollHeight`, `scrollWidth` and `board.top`: the only page-scroll scripts left are the two in `window.rb`, the only inside-the-board loop the one function. Element scroll checks (`board_overflow`, `list_scroll`, a pill's or name's `scrollWidth > clientWidth`) are another check and stay
- Must not touch: anything under `app/` or `config/`; `card_misfits`' card placement checks (left and right of the board, the rail, the band, the deck line, ratio, 240px, one size); `expect_no_page_scroll` beyond reading `page_scroll` as it does; `stats_layout_spec.rb`, which already calls `page_scroll`

## Acceptance criteria

- The inside-the-board loop (a selector list checked against `#board`'s top and bottom with 0.5px, plus the board above the band) is written once under `spec/`, and `expect_inside_board`, `waiting_misfits` and `ended_misfits` all use it
- Each fit selector list (waiting, ended) is written once
- `document.documentElement.scrollHeight` and `document.documentElement.scrollWidth` appear in one script under `spec/`, in `window.rb`; `overflow`, `page_scroll`, `card_misfits`, `horizontal_scroll` and the inline copies named in Scope all read it
- No spec file defines its own `horizontal_scroll`
- Every changed spec passes with the same examples as before (no example removed, renamed or marked pending), and each changed spec file runs under 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: none new, the existing specs are the check. Run `bundle exec rspec spec/system/big_screen_fit` and each other changed file before and after the move. Show the shared inside-the-board check still bites: briefly pass `inside_board_misfits` a selector outside the board (such as `#announcement`) in one example, see it red with the `outside` message, then restore it before the Verification run.

## Out of scope

- 161's link and QR helper, the height steps and the 13.8 cap (ticket 161)
- The layout measuring helpers `css`, `inner_height` and `page_rect` (ticket 150), the pill helper's parts list (ticket 153)
- Element scroll checks (`board_overflow`, `list_scroll`, the name and headline `scrollWidth > clientWidth` checks)
- New specs, new assertions, or a vertical check where a spec checks only the width
- Any change under `app/`

## Comments

Decided: no spec change, because SPEC §8 Big screen, Fit already states the inside-the-play-area rule and nothing a user sees changes. Instead of: a SPEC note on the test helpers.

Decided: Blocked by 161, because 161 rewrites `waiting_misfits` in the same file and leaves it the inside-the-board part this ticket shares. Instead of: building both at once and merging by hand.

Decided: the shared checks are JavaScript functions held in Ruby constants that the batched sweep scripts embed, because the sweeps run one script per window size to stay under 8 s and a Ruby helper alone would add a round trip each. Instead of: Ruby helpers the sweeps call per check.

Decided: the scope covers the waiting and ended selector lists, each written twice, and the inline page-scroll copies in `landing_layout_spec.rb`, `login_layout_spec.rb`, `claim_profile_spec.rb`, `account_deletion_spec.rb` and `byline_footer_fit_spec.rb`, because they are the same flaw: the same check scripted again. Instead of: only the five copies the request names.

Decided: a width-only `horizontal_scroll` in `window.rb` for the specs that check only sideways scroll, because `expect_no_page_scroll` would add a vertical check to pages meant to scroll down. Instead of: moving those specs to `expect_no_page_scroll`.

Decided: byline's `inner_height` and `page_rect` stay for held ticket 150, which moves the measuring helpers. Instead of: folding 150's moves in here.

Decided: Priority low and Feature Page layout (161's), because this tidies test helpers with no change a user sees. Instead of: normal.

Triage 167, 2026-12-10: ready. Gate 5: no spec edit to check; open ticket 161 edits the same file (Blocked by), 153 edits the `pills` helper only, held 150 owns the measuring helpers this leaves, and 166 touches `claim_profile_spec.rb`'s logged-in join, not its long email example; no conflict.
