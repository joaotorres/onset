# 122: SPEC §4 Game methods list names every method built

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 109. Behind the scenes: SPEC §4 Data Model, `Game` Methods lists `scores_visible?`, `deck_level` and `deck_count_visible?` but not `Game#scoreboard_players` (join order while scores are hidden, standings otherwise; the one list both scoreboards and the telemetry reporter flag read, 109) or `Game#broadcast_picks` (redraws the big screen's `#board` and every other player's `#controller_status` when the current claim's picks change, 104); add both to that list, and check the rest of the `Game` methods the range added against it.

## Comments
