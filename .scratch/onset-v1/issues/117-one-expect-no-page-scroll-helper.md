# 117: One shared expect_no_page_scroll system spec helper

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Page layout
Model:
Effort:
Changelog: Behind the scenes: the no-page-scroll check in the system specs now lives in one shared helper.

## Request

Deferred from 70. Behind the scenes: `spec/system/bots/host_player_screen_spec.rb` defines `expect_no_page_scroll`, a second copy of the helper in `spec/support/system/waiting_invite.rb` (same body), against CLAUDE.md Testing, "A helper two spec files use lives in `spec/support/`, never as a second copy". Move the helper to one module in `spec/support/system/` that both specs use (the page-scroll helpers beside `page_scroll` in `spec/support/system/window.rb` are the natural home), delete both copies, and check no other system spec defines it again. No behaviour change.

## Spec references

No spec change: tests only. The assertion it shares is what SPEC.md §8 Player screen (the "no page scroll" lines) already says; CLAUDE.md Testing sets the one-copy rule.

## Scope

Behind the scenes, `spec/` only. The flaw is the same four-line "no page scroll" assertion (`page_scroll` destructured, scroll height equals inner height, scroll width equals inner width) written out in 7 places, not only the 2 named defs. Move it to one helper and use it in all of them:

- Add `expect_no_page_scroll` to the `"resizable window"` shared context in `spec/support/system/window.rb`, beside `page_scroll`, with the body both copies have today.
- Delete the two defs: `spec/system/bots/host_player_screen_spec.rb` (def at line 22) and the `"waiting invite"` context in `spec/support/system/waiting_invite.rb` (def at line 27). Both contexts already include `"resizable window"`, so their callers (`spec/system/waiting_invite/eight_players_spec.rb`, `host_player_screen_spec.rb` line 125) need no change.
- Replace the inline copies with a call to the helper: `spec/system/bots/remove_bot_fit_spec.rb` (lines 22-24), `spec/support/system/game_over_standings.rb` (27-29), `spec/support/system/big_screen_theme.rb` (29-30), `spec/support/system/bots_play_fit.rb` (38-39). Each one's spec file or context already includes `"resizable window"` (directly or through `"player screen"`, `"big screen theme"`); confirm that for each before replacing.
- Leave alone: `spec/system/game_over_standings/list_spec.rb` (height only, then asserts the list scrolls inside itself: a different assertion), the `overflow` and `board_overflow` helpers (they check `main` and the board too), and the width-only checks in `landing_layout_spec.rb` and `byline_footer_fit_spec.rb`.
- Touch no app code, no view, no spec behaviour: each spec still asserts exactly what it did.

## Acceptance criteria

- `expect_no_page_scroll` is defined once in `spec/` (in `spec/support/system/window.rb`), and no other spec or support file defines a method of that name.
- No spec or support file still destructures `page_scroll` into the four values to compare height and width: the only callers of `page_scroll` are the helper itself and `list_spec.rb`.
- The 7 places named in Scope call the helper and pass as before; no assertion is weakened (height and width both still compared to the window).
- `bin/test-all` is green and no spec file goes over the 8 s limit it reports.

## Verification

`bin/test-all && bundle exec standardrb`. No test is written first: it is a refactor of test code, and the existing specs are the proof. Before running it, Grep `spec/` for `def expect_no_page_scroll` (one hit) and for `page_scroll` (the helper, its one use inside `expect_no_page_scroll`, and `list_spec.rb`).

## Out of scope

- Changing what any spec asserts, adding a check to a spec that had none, or tightening the 0-overflow helpers.
- Merging `overflow`, `board_overflow` or the width-only checks into the new helper.
- Any app, view, CSS or SPEC change.
- Other duplicated helpers (a different ticket: 119 covers the Set-Cookie parsing helper).

## Comments

Decided: scope covers every copy of the assertion (two defs and four inline copies), because the flaw is the duplicated check, not only the two named defs. Instead of: moving just the two defs.

Decided: the helper goes in the `"resizable window"` context in `window.rb`, because `page_scroll` lives there and every spec that asserts it already includes that context. Instead of: a new module.

Decided: Priority low, because it is a test-code tidy-up with no user-visible change. Instead of: normal.

Decided: Feature Page layout, because the helper asserts the no-page-scroll rule of the screens across the app. Instead of: AI opponent, the feature of the ticket it was deferred from.
