# 251: Spec helpers into spec/support

Status: held
Batch: spec-helpers
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 238, 245, 246 (batch spec-helpers).

- Move the live-region spec helpers into one shared context in spec/support that their callers include: `region`, `region_text`, `expect_region`, `connected`, `watch_region` and `writes`, now copied in spec/system/announcements_spec.rb, spec/system/announcements_start_end_spec.rb and spec/system/forfeit/forfeit_notice_spec.rb, and `sentences` and `player_sentence`, copied word for word in spec/requests/announcements_spec.rb and spec/requests/announcements_start_end_spec.rb (CLAUDE.md, Testing: a helper two spec files use lives in spec/support, never as a second copy).
- Move `later(seconds, &)`, the `travel_to(Time.current + seconds, with_usec: true)` helper defined twice in spec/models/forfeit_notice_spec.rb and spec/requests/forfeit_notice_spec.rb, into spec/support, and use it wherever a spec copies it (CLAUDE.md, Testing: never a second copy).
- Drop the zero-argument `set_ids` in spec/models/forfeit_spec.rb, which shadows spec/support/set_board.rb's `set_ids(game)` with another signature, and call the support helper (with `game.reload` where the spec needs fresh cards) (CLAUDE.md, Testing: never a second copy).

## Comments
