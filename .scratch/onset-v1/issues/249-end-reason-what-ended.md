# 249: game_finished end_reason says what ended the room

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Game options
Model:
Effort:
Changelog: Behind the scenes: game analytics now record a First to 5 game whose deck runs out as ended by the deck, not as a quick win, whatever the scores.

## Request

Deferred from 242. game_finished's end_reason should say what ended the room, not read the final scores: in a Win by 2 room standing at 6-4 after a wrong claim (which ends nothing), a deck that then runs out at a No Set deal or another player's Set reports `quick_win` instead of `deck_exhausted` (app/helpers/tracking_helper.rb, end_reason). Report `quick_win` only when the deal after a found Set ended the room by `Game#quick_win?`, align SPEC §17's `quick_win` definition with SPEC Win by 2, and test every end path for real, not with a status set by hand: a quick win, a deck end with and without Win by 2, a forfeit end, and a deck end after a forfeit (spec/helpers/tracking_helper_spec.rb sets `ended` by hand today).

## Spec references

- Shared: 17. Telemetry, Custom events (`game_finished`, `end_reason`)
- Win by 2 (Telemetry bullet)
- Shared: 4. Data Model, `Game` (Questions, `quick_win?`)
- Forfeit (Telemetry bullet, unchanged: no column records why the room ended)

## Scope

- `TrackingHelper`'s `end_reason` (the `game_finished` props in `game_events_tag`): tell what ended the room from the ended room's state, in this order: `forfeit` when fewer than two players are in play or no person is (as today); else `quick_win` when the room is `quick` and its deck still holds cards; else `deck_exhausted`. It no longer reads `Game#winner` or `Game#quick_win?`. `is_tie` stays as it is
- The helper spec: every end_reason example ends the room through the game's own paths (`deal_found_set!` through a correct claim's showing ending, `resolve_no_set!`, `forfeit!`), never `update!(status: :ended)`. Shared helpers for driving a deal come from `spec/support` (`set_board.rb` and the like); a new one two files use goes there
- The telemetry system spec's `game_finished` step ends the room by a real deal that empties the deck (the deck set down to its last cards, then a No Set deal or a found Set's deal), not by setting the status, and still expects `deck_exhausted`
- Searched for the same flaw (reading final scores to say how a room ended): `GameResult.write_for`, the winner lines in the board and player screens and `AnnouncementsHelper` read the scores to say who won, which is right; only `end_reason` says what ended the room. Nothing else to change
- Must not touch: `Game#quick_win?`, `deal_found_set!`, `resolve_no_set!`, `forfeit!` or any rule of how a room ends; the schema

## Acceptance criteria

1. A First to 5 room (no Win by 2) whose finder reaches 5 at a found Set's deal, with cards left in the deck, reports `end_reason` `quick_win`, `is_tie` false
2. A Win by 2 room whose finder's Set takes them to 6-4 reports `quick_win` at that deal
3. A Win by 2 room at 6-5 where the runner-up's wrong claim makes it 6-4 (room still playing), then the deck runs out at a No Set deal, reports `deck_exhausted`; the same with the deck running out at the runner-up's found Set (6-5) reports `deck_exhausted`
4. A Standard room whose deck runs out (at a No Set deal and at a found Set's deal) reports `deck_exhausted`, a tie included (`is_tie` true)
5. A First to 5 room whose deck runs out at the deal after a found Set that also meets `Game#quick_win?` reports `deck_exhausted` (SPEC §17: a win at the very deal that empties the deck)
6. A two-player room ended by `forfeit!` reports `forfeit`, even when the remaining player has a winning score
7. A three-player room where one person forfeits and the room plays on, then the deck runs out, reports `deck_exhausted`
8. A tie at the deck's end in a First to 5 room (5-5) reports `deck_exhausted`, `is_tie` true
9. No end_reason example in the helper spec or the telemetry system spec sets the status to `ended` by hand

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the helper spec examples for criteria 3 and 5 (they fail today, reporting `quick_win`), then the rest.

## Out of scope

- A `games.end_reason` column or any migration
- Changing when a room ends, `Game#quick_win?`, or the winner shown on game over
- New telemetry properties or events

## Comments

Decided: tell `end_reason` from the ended room's state (forfeit as today; else a First to 5 room with cards left in its deck is `quick_win`; else `deck_exhausted`), because only a found Set's deal meeting `Game#quick_win?` ends a room before its deck runs out, a forfeit aside, and SPEC Forfeit already chose state over a column for why a room ended. Instead of: an additive `games.end_reason` column written by each ending transaction.

Decided for you: a First to 5 win at the very deal that empties the deck reports `deck_exhausted`, because the ended room's state cannot tell it from a lead that opened at a wrong claim before the deck ran out, both rare, and the request asks `quick_win` only when the quick-win rule ended the room. Instead of: a `games.end_reason` column so that case reports `quick_win`.

Decided: Priority normal, because it fixes a wrong value in built telemetry, in rare games only. Instead of: low.

Decided: the telemetry system spec's `game_finished` step ends the room by a real deal too, because the request asks every end path tested for real, and a status set by hand on a full deck is a room the game never reaches. Instead of: leaving it to set `ended` by hand.

Decided: the deck-end helpers (`leave_in_deck!`, `end_by_no_set_deal!`) live in `spec/support/deck_end.rb`, used by the helper spec and the telemetry system spec; the claim drivers (`find_set!`, `wrong_claim!`) stay in the helper spec, its only user. Instead of: a copy in each file.

Deferred (park): SPEC Win by 2's Telemetry bullet to say a game its rule ends reports `quick_win` only with cards left in its deck, a win at the deal that empties it reporting `deck_exhausted`, as §17 says. Parked in docs/tidy-backlog.md.

Deferred (park): a helper spec example for a First to 5 room that plays on after one person forfeits, then ends by a quick win with cards left, reporting `quick_win`. Parked in docs/tidy-backlog.md.
