# 127: Game over and link look spec helpers in one home

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 126. The specs 126 added repeat code that already lives elsewhere in spec/, against the ticket's "not a second copy of a helper" and the Testing rule that a helper two spec files use lives in `spec/support/`: `list_scroll` in `spec/system/game_over_standings/fit_portrait_spec.rb` is the same script as the inline one in `spec/system/game_over_standings/list_spec.rb`, and `open_at`, `gap` and `expect_link_whole` (which repeats parts of `expect_link_under`) sit in the spec file instead of the "game over standings" shared context in `spec/support/system/game_over_standings.rb`; they move there and both files call them. In `spec/support/system/main_screen_link_look.rb`, `emulate(scheme, hover)` re-implements the CDP call of `emulate_color_scheme` (`spec/support/system/theme.rb`) with a `hover` argument that is always "hover" and that headless Chrome ignores, and both new spec files repeat the theme context's own `after { emulate("light", "hover") }`; it reuses `emulate_color_scheme` and the duplicate `after` goes. `hover_rule_media` matches its selector part anywhere in the stylesheets, so another element's hover rule (the join link's `hover:text-blue-300`) can satisfy it; it matches only the Back to the main screen link's own rules. Behaviour and assertions stay as they are.

## Comments
