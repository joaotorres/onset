# 127: Game over and link look spec helpers in one home

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Game lifecycle
Model:
Effort:
Changelog: Behind the scenes: the game over and link look specs share one copy of their helpers, and the hover-rule check reads only the link's own classes.

## Request

Deferred from 126. The specs 126 added repeat code that already lives elsewhere in spec/, against the ticket's "not a second copy of a helper" and the Testing rule that a helper two spec files use lives in `spec/support/`: `list_scroll` in `spec/system/game_over_standings/fit_portrait_spec.rb` is the same script as the inline one in `spec/system/game_over_standings/list_spec.rb`, and `open_at`, `gap` and `expect_link_whole` (which repeats parts of `expect_link_under`) sit in the spec file instead of the "game over standings" shared context in `spec/support/system/game_over_standings.rb`; they move there and both files call them. In `spec/support/system/main_screen_link_look.rb`, `emulate(scheme, hover)` re-implements the CDP call of `emulate_color_scheme` (`spec/support/system/theme.rb`) with a `hover` argument that is always "hover" and that headless Chrome ignores, and both new spec files repeat the theme context's own `after { emulate("light", "hover") }`; it reuses `emulate_color_scheme` and the duplicate `after` goes. `hover_rule_media` matches its selector part anywhere in the stylesheets, so another element's hover rule (the join link's `hover:text-blue-300`) can satisfy it; it matches only the Back to the main screen link's own rules. Behaviour and assertions stay as they are.

## Spec references

No spec change: tests only, no user-visible change. The assertions the specs make are what SPEC.md §8 Player screen, state 8 Game over, and DESIGN v15 Components > Back to the main screen link already say; CLAUDE.md Testing sets the rule ("a helper two spec files use lives in `spec/support/`, in the shared context its callers include or a module included for their spec type, never as a second copy").

## Scope

Behind the scenes, `spec/` only. Touch no app code, view, CSS, SPEC or design-system file, and no spec's behaviour: each example still asserts exactly what it did. Four flaws, each searched for across `spec/`; the places named are all there are.

1. Game over helpers into the "game over standings" shared context (`spec/support/system/game_over_standings.rb`):
   - `list_scroll`, the `[scrollHeight, clientHeight, overflowY]` script of `[data-standings]`. It is defined in `spec/system/game_over_standings/fit_portrait_spec.rb` and written inline in `spec/system/game_over_standings/list_spec.rb` (line 12, the 375x560 example); both call the one helper
   - `open_at(height)`, `gap` and `expect_link_whole` leave `fit_portrait_spec.rb` for the shared context, which `fit_portrait_spec.rb` and `spec/system/main_screen_link_look/player_spec.rb` both include. `player_spec.rb` already defines its own `open_at(width, height, scheme)`, which would silently shadow a shared `open_at(height)` (or the shared one would shadow it): name the moved helper `open_portrait_at(height)`. `gap` reads the per-context `let(:block)`: pass the block selector as an argument (`gap_above(block)`) so the helper does not depend on a `let` only one spec file defines
   - `expect_link_whole` repeats parts of `expect_link_under` (the link's height, its bottom at most the window's inner height). Both live in the shared context and the repeated checks are written once, a small helper both call. `expect_link_under` stays where it is, in the `"game over standings fit"` shared examples, or moves beside the others: the build's choice. Its font-size, below-the-list and 44px-or-more checks stay in it, and `expect_link_whole`'s exact 44px height and its `expect_no_page_scroll` stay in it
2. `emulate(scheme, hover)` in `spec/support/system/main_screen_link_look.rb` is deleted. Its callers (`spec/system/main_screen_link_look/big_screen_spec.rb` lines 11, 16, 21, 30; `player_spec.rb` lines 11, 16, 21, 30) call `emulate_color_scheme(scheme)` of the `"theme"` context (`spec/support/system/theme.rb`), which the link look context already includes. The `hover` argument goes from `open_big_screen` and `open_at` too: headless Chrome ignores it (each spec's own comment says so), and the hover examples already use a real pointer (`point_at_link`) and the stylesheet walk
3. The `after { emulate("light", "hover") }` in both link look spec files goes: the `"theme"` context's own `after { emulate_color_scheme("light") }` does it
4. `hover_rule_media(selector_part)` matches its part anywhere in any rule's selector, so a hover rule written for another element (the join page's "Use this screen as the big screen instead" link, the landing page's "New to Set? How to play" link, both with `hover:text-blue-300`) can satisfy it while the Back to the main screen link carries no such class. It matches only the rules of the classes the link itself carries: the helper checks the part against the link's own class list (the spec fails when the link lacks the class) and walks only rules whose selector is that class's hover rule, `.` plus the escaped class plus `:hover`, not a substring (so `hover\:text-blue-300` no longer matches `lg\:hover\:text-blue-300`'s rule or the reverse). The examples' lists of class names and their `@media` assertions stay as they are
- Must not touch: any assertion's expected value, the examples' names and what they check, `spec/support/system/theme.rb`, `spec/support/system/window.rb`, `chrome_driver.rb`

## Acceptance criteria

- `list_scroll` is defined once in `spec/` (the "game over standings" shared context); `fit_portrait_spec.rb` and `list_spec.rb` call it, and no spec or support file still writes the `[scrollHeight, clientHeight, overflowY]` script of `[data-standings]` inline
- `gap_above`, `open_portrait_at` and `expect_link_whole` are defined once, in the shared context; `fit_portrait_spec.rb` defines none of them and `player_spec.rb`'s `open_at(width, height, scheme)` is untouched in meaning
- The repeated link checks of `expect_link_whole` and `expect_link_under` are written once
- `spec/` has no `def emulate` and no `emulate(` call; the link look specs use `emulate_color_scheme`, and neither link look spec file has an `after` that resets the color scheme
- `hover_rule_media` finds only rules of the link's own classes: with the `hover:text-blue-300` class removed from the Back to the main screen link in `app/views/games/_board.html.erb` the big screen "puts every hover rule of the link inside @media (hover: hover)" example fails, though another page's link keeps that class (show it once, then restore the view); the same for `lg:hover:text-blue-200` in `app/views/players/_controller_status.html.erb` and the player example
- Every example passes as before and asserts the same values; no spec file goes over the 8 s limit `bin/test-all` reports

## Verification

`bin/test-all && bundle exec standardrb`. No test is written first: it is a refactor of test code, and the existing examples are the proof. Before running it, Grep `spec/` for `def list_scroll`, `def gap`, `def open_portrait_at`, `def expect_link_whole` and `def emulate` (one hit each but the last, which has none), and for `emulate(` and `querySelector('[data-standings]')` (none outside the helper). Then the one bite check for `hover_rule_media` from the criteria: remove the class from the view, run `bundle exec rspec spec/system/main_screen_link_look`, see the example fail, restore the view (`git status` shows no `app/` change).

## Out of scope

- Changing what any example asserts, adding or dropping an example, or retuning a number
- App code, views, CSS, SPEC or design-system edits
- `list_spec.rb`'s second example (truncated names), its page-scroll check (height only) and `spec/support/system/play_area_fit.rb`'s "ended fit" context
- Other duplicated helpers elsewhere in `spec/`
- Making headless Chrome emulate `hover: none` (it does not apply it)

## Comments

Decided: scope covers every instance, the two files that write the list-scroll script, both link look specs' `emulate` and `after` and the loose match in the one `hover_rule_media`, because the flaw is the duplicated and loose test code, not the three files named. The same-flaw search found no other copy in `spec/`. Instead of: moving only the helpers named.

Decided: the moved helpers get unambiguous names (`open_portrait_at(height)`, `gap_above(block)`), because `player_spec.rb` already defines an `open_at` with another signature and `gap` read a `let` only one file defines. Instead of: moving them under their old names.

Decided: `hover_rule_media` is tightened by checking the link's own class list and matching the exact hover rule of that class, because a substring match let another element's `hover:text-blue-300` rule pass and `lg\:hover\:text-blue-300` contains `hover\:text-blue-300`. Instead of: scoping by stylesheet order or a selector that names the link's id (the hover rules are utility classes, not id rules).

Decided: `hover_rule_media` takes the class as the link writes it (`hover:text-blue-300`) and matches a rule whose selector starts with that exact class, then not a class character, and has `:hover`; the two light-theme entries became `light:hover:text-blue-800` and `light:lg:hover:text-blue-800`, because the link carries those classes, not the bare ones, and their rules are wrapped in the light variant's `:where(...)`, so an exact `.class:hover` match finds none. Instead of: keeping the bare names, which the link's class list check rejects.

Decided: `expect_link_in_window(height_matcher)` is the one helper both link checks call, because the height and bottom-in-window checks were the repeated part. Instead of: leaving two copies.

Note: bin/test-all still names fit_portrait_spec.rb, player_spec.rb and others over 8 s; they were over before this ticket (same examples, same count), so splitting them is not part of it.

Decided: Priority low, Feature "Game lifecycle" (the feature 126 belongs to), no Security, no Model line, because it is test-code housekeeping with no user-visible change. Instead of: normal.
