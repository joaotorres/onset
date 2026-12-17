# 249: game_finished end_reason says what ended the room

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 242. game_finished's end_reason should say what ended the room, not read the final scores: in a Win by 2 room standing at 6-4 after a wrong claim (which ends nothing), a deck that then runs out at a No Set deal or another player's Set reports `quick_win` instead of `deck_exhausted` (app/helpers/tracking_helper.rb, end_reason). Report `quick_win` only when the deal after a found Set ended the room by `Game#quick_win?`, align SPEC §17's `quick_win` definition with SPEC Win by 2, and test every end path for real, not with a status set by hand: a quick win, a deck end with and without Win by 2, a forfeit end, and a deck end after a forfeit (spec/helpers/tracking_helper_spec.rb sets `ended` by hand today).

## Comments
