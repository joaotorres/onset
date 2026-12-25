# 265: TV screen spec cleanups

Status: held
Batch: tv-specs
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 262, 263, 264 (batch tv-specs).

- Keep one copy of two TV spec helpers: `rgb_of` in `spec/system/tv_screen/board_look_spec.rb` does what `ThemeHelpers.rgb` does, and `css` in `spec/support/system/tv_screen.rb` (from 260) what `style` in `spec/support/system/theme.rb` does. Also check in `spec/requests/tv_playing_spec.rb` that `/tv/:code/state` draws the Color-blind board when its cookie is there, not the page alone.
- Split `spec/system/tv_screen/band_fit/results_spec.rb`, which takes 8.4 to 8.8 s on its own, so each file stays under CLAUDE.md's 8 s.
- Move `vote_line`, written the same in `spec/requests/tv_ended_spec.rb` and `spec/requests/tv_waiting_spec.rb`, to `spec/support/`; add a bot to a room in the ended vote line's spec, so "waiting for n more" is shown to count people only; and add a HEAD request and a request with no user agent to the redirect's spec in `spec/requests/tvs_spec.rb`.

## Comments
