# 101: One home for the system spec helpers written twice, and the rule written down

Status: deployed
Kind: behavioural
Blocked by: 100
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: each system spec helper has one home in spec/support, the big screen height sweeps read the stylesheet's steps, and CLAUDE.md says where a shared helper lives.

## Request

Split from 98, parts (2) and (5), the system half of its search for other helpers defined in two files, and its last step. Behind the scenes: `focused_label` and `focus(selector)` and the other helpers system specs define more than once each get one home in `spec/support/`; `SWEEP_HEIGHTS` reads the stylesheet's height steps instead of listing them by hand; and `CLAUDE.md`, Testing, says a helper two spec files use lives in `spec/support/`.

## Spec references

No spec change: specs, spec support and `CLAUDE.md` only, nothing a user would notice. The specs keep checking what these already decide:

- SPEC.md, Shared: 7 > Hooks that must survive any markup change (Keyboard focus survives a redraw)
- SPEC.md, 8. Big screen (Fit: every height between the named windows) and Shared: 10. Cards and visual system (the height steps)
- SPEC.md, 8. Settings menu and Shared: 10 > Themes
- `CLAUDE.md`, Testing (RSpec, specs in `spec/`, each file under 8 s)

## Scope

Only files under `spec/`, and one line in `CLAUDE.md`. Each item ends with one definition in `spec/support/`, used by every caller, the file-local copies deleted. A helper whose callers all include one shared context lives in it; otherwise in a module included for `type: :system`, as `SystemSessions` is.

1. **`focused_label` and `focus(selector)`**, the keyboard focus pair: one each, used by `spec/system/keyboard_focus/big_screen_spec.rb` and `player_screen_spec.rb` (`press_enter` stays in the big screen file, its only user). `spec/system/settings_menu/closing_spec.rb`'s `focused_label` reads only the `aria-label`, a different helper: it is renamed (`focused_aria_label`) so it does not shadow the shared one
2. **`resize` and `rect`**: `spec/system/landing_layout_spec.rb`, `content_width_spec.rb` and `byline_footer_fit_spec.rb` include the "resizable window" context and drop their copies. `byline_footer_fit_spec.rb`'s `rect` measures from the page's top, and the "claim submit" context's `rect` measures the first visible match: different helpers, renamed (`page_rect`, `visible_rect`) so neither shadows the shared one
3. **`setup_claim_state`**: one, in place of the "stimulus polish" context's and the copies in `spec/system/countdown_clock_spec.rb` and `spec/system/picks_across_redraw_spec.rb`: it starts a room through the UI, joins Alice, starts the game, opens a pending claim for her, visits her player screen and returns the claim. Each caller keeps its own wait after the call (the countdown display, the card-selection controller) and reads `.game` or `.player` from the claim
4. **`settings_button`**: one, in the "settings menu" context, which `closing_spec.rb`, "big screen theme" and "player screen theme" all include
5. **`color_scheme`**: one, in the "theme" context, used by `spec/system/settings_menu/device_theme_spec.rb` and the "static error pages" context (`html` and `:root` are the same element)
6. **`overflow`**: one, in the "resizable window" context, used by the "claim submit" and "player screen" contexts
7. **`tap(id)`**: one, used by the "claim submit" context and `picks_across_redraw_spec.rb`
8. **`expect_menu_offsets`**: one, in the "player screen theme" context, used by `portrait_menu_offsets_spec.rb` and `computer_menu_offsets_spec.rb`
9. **The height steps, read from the stylesheet.** One plain-Ruby reader in `spec/support/` of the `@custom-variant h-under-N (@media (max-height: M))` lines of `app/assets/tailwind/application.css`, loaded by `rails_helper` with the rest of support and required directly by `spec/assets/height_variants_spec.rb`, which loads only `spec_helper` and drops its own scan. `SWEEP_HEIGHTS` is built from it: for every step N, the heights N - 1 and N, together with 720 to 1080 in steps of 10, sorted and unique. Today that adds 999, the edge of the `h-under-1000` step the big screen uses and the hand list missed
10. **The rule.** One line in `CLAUDE.md`, Testing: a helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy

If a sweep fails at a height it never checked before (999), that is a layout flaw SPEC §8 Big screen Fit already rules out, not this refactor's to fix: set the ticket `ready-for-human` with the failing height and the misfits under Comments, and change no view.

Must not touch: what any example asserts beyond the added sweep heights, `app/`, `config/`, `SPEC.md`, and the helpers tickets 99 and 100 moved.

## Acceptance criteria

- `def focused_label`, `def focus(`, `def setup_claim_state`, `def settings_button`, `def color_scheme`, `def overflow`, `def tap(` and `def expect_menu_offsets` each appear exactly once under `spec/`, in `spec/support/`; `def resize` and `def rect` appear only in `spec/support/system/window.rb`
- No literal list of height steps under `spec/`: `SWEEP_HEIGHTS` and `height_variants_spec.rb` both read the steps through the one reader, and `SWEEP_HEIGHTS` includes 999 and 1000
- Across `spec/`, a method name defined (`def`) in two or more files is one of the different helpers kept apart on purpose: `join`, `card`, `entry`, `rows`, `pick`, `tile`, `state`, `agree_button`, `status_with`, `card_size`, `add_players`. The build checks this with a grep of `def` names under `spec/` and lists any other in its Comments with why it stays
- `CLAUDE.md`, Testing, has the one-home line
- No `expect` is removed or loosened; the sweeps gain heights, nothing else
- `git diff --stat` for the build shows only files under `spec/` and `CLAUDE.md`
- `bin/test-all` names no spec file over 8 s

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: one example in `spec/assets/height_variants_spec.rb` (or beside the reader) that the reader returns every step the stylesheet declares, 1080, 1010, 1000, 900, 820, 800 and 768 today, red until the reader exists. Before moving the system helpers, run `bundle exec rspec spec/system/keyboard_focus spec/system/landing_layout_spec.rb spec/system/content_width_spec.rb spec/system/byline_footer_fit_spec.rb spec/system/countdown_clock_spec.rb spec/system/picks_across_redraw_spec.rb spec/system/stimulus_polish spec/system/settings_menu spec/system/static_error_pages spec/system/claim_submit spec/system/player_screen_theme spec/system/big_screen_fit` and keep the example counts: the same counts must pass after.

## Out of scope

- Splitting any spec file already over 8 s before this build, unless this build makes it slower
- Renaming the different helpers kept apart (the list above)
- Fixing a big screen misfit the wider sweep finds (see Scope)
- Any change to `app/`, `config/` or `SPEC.md`

## Comments

Decided: the one `setup_claim_state` returns the claim and each caller keeps its own wait, because the three copies differ only in what they wait for and return (game, claim, player), all reachable from the claim. Instead of: three helpers, or an argument naming the wait.

Decided: `SWEEP_HEIGHTS` adds each step's own height and the one under it, read from the stylesheet, so it gains 999 today, because the hand list missed the `h-under-1000` step the big screen uses, the flaw the request names. Instead of: reading the stylesheet but keeping today's list.

Decided: a sweep that fails at a newly checked height parks the ticket instead of changing a view, because a view change is a fix a user would notice and outside a spec refactor. Instead of: fixing the layout here.

Decided: the rule goes in `CLAUDE.md`, Testing, as the request asks, in the last child, after every copy is gone. Instead of: a separate ticket.

Decided: `menu_open?` (identical in `big_screen_theme.rb` and `player_screen_theme/menu_spec.rb`) moved into the "settings menu" context, because it was a real second copy the def-name grep found. Instead of: listing it as kept apart.

Decided: `setup_claim_state` and `tap` live in a `ClaimState` module included for `type: :system` (`spec/support/system/claim_state.rb`), and the focus pair in a new "keyboard focus" context, because their callers share no one existing context. Callers keep their own waits as `start_countdown` and `open_claim`. Instead of: adding them to "resizable window".

Duplicate `def` names left, each a different helper: `redraw!` (claim submit takes no argument, picks_across_redraw takes the game), `cookie!` (request spec cookie jar vs browser cookie in the "theme" context), `version_of` (parses a response body by id vs an HTML string by regex). The numbered list's `join`, `card`, `entry`, `rows`, `pick`, `tile`, `state`, `agree_button`, `status_with`, `card_size`, `add_players` also remain.

Baseline and after: the listed system specs run 200 examples both times. `settings_menu/closing_spec.rb` "closes on a tap outside" failed in that combined run both before and after, and passes alone: a pre-existing flake of the combined run, not this change. 999 joined the sweeps and every sweep passed, so no view needed a fix. `bin/test-all` still names `rail_fit_1280_spec.rb`, `big_screen_fit/ended_spec.rb` and `player_screen_theme/portrait_spec.rb` over 8 s; none of them uses `SWEEP_HEIGHTS`, and they were over before.
