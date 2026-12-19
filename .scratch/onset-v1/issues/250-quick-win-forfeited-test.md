# 250: Test quick_win? with a forfeited third player

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Game options
Model:
Effort:
Changelog: Behind the scenes: tests pin that a forfeited player's frozen score counts in the Win by 2 lead.

## Request

Deferred from 242. Test `Game#quick_win?` with a forfeited third player, as acceptance criterion 3 asks ("false at 6-5 when a third player (a bot, or a forfeited player once 246 is built) has 5"): spec/models/win_by_two_spec.rb covers the bot only, and no spec combines a forfeit with Win by 2.

## Spec references

No spec change. The behaviour is specified and built; this ticket adds the tests that pin it:

- Win by 2 > The rule (the lead over every other player, "bots and forfeited players included, since a forfeiter's frozen score stays in the standings")
- Forfeit > What it does (a found Set's showing runs on, "the forfeiter's own point included") and After it (the frozen score stays in the standings: "a forfeiter who leads may still win")
- Shared: 4. Data Model, `Game` (`quick_win?(player)`)

## Scope

- `spec/models/win_by_two_spec.rb` only, three examples, each forfeit made by `Game#forfeit!` (a third player, `create_player(game, name: "Carol")`, added where the example needs one), never `forfeited_at` set by hand:
  1. In `#quick_win?`: at 6-0 with Carol forfeited at 5 it is false; with Carol's frozen score at 4 it is true (beside the bot example)
  2. In "ending at the deal that follows a correct Set": with Carol forfeited at 5, Alice's Set to 6 (Bob lower) keeps the room playing at the deal; her next Set to 7 ends it
  3. In the same group: a finder who forfeits during their own Set's showing, at 6 with both others at 4 or less, ends the room at that showing's deal (`ClearClaimFlashJob` after `forfeit!`), as the forfeiter's point counts and a forfeiter who leads may still win
- The `scores` helper's unused `**others` either sets the named players' scores, used by these examples, or goes
- Searched for every place a forfeit meets the First to 5 rule: `Game#quick_win?` (counts every row of `players`), its one caller `Game#deal_found_set!` (judges the finder, who may have forfeited during the showing), and `TrackingHelper#end_reason`, which ticket 249 rewrites to stop reading `quick_win?` and tests with a forfeit. `forfeit!` itself never checks `quick_win?` (a forfeit ends the room only by leaving fewer than two in play). So the gap is the first two, covered by the examples above
- If an example fails, the code breaks SPEC Win by 2: fix `Game#quick_win?` or `Game#deal_found_set!` so the rule holds as SPEC says, and nothing more
- Must not touch: `spec/models/forfeit_spec.rb` and the announcement and forfeit notice specs (ticket 251 moves their helpers), `spec/helpers/tracking_helper_spec.rb` and `TrackingHelper` (ticket 249), any rule of how a room ends, the schema

## Acceptance criteria

1. `Game#quick_win?` is false for a Win by 2 room's leader at 6 when a third player who forfeited has 5, and true when that forfeited player has 4 (the other at 0)
2. A Win by 2 room with a forfeited third player at 5 plays on after the deal of the Set that takes the finder to 6 (the other player lower), and ends at the deal of the finder's next Set, at 7
3. A finder who forfeits during their own correct Set's showing, reaching 6 with every other player at 4 or less, ends the Win by 2 room at that showing's deal
4. Every forfeit in these examples goes through `Game#forfeit!`; `spec/models/win_by_two_spec.rb` stays under 8 s in `bin/test-all`

## Verification

`bin/test-all && bundle exec standardrb`

Write first: the three examples in `spec/models/win_by_two_spec.rb`. They should pass on today's code; one that fails is a bug fixed under Scope.

## Out of scope

- Tests for `end_reason` with a forfeit (ticket 249)
- Moving `set_ids` or other spec helpers into `spec/support` (ticket 251)
- Any change to when a room ends or how a forfeiter ranks

## Comments

Decided: No spec change, because SPEC Win by 2 > The rule already counts forfeited players in the lead and Forfeit says the forfeiter's own showing point counts and a forfeiter who leads may still win; the request asks only for the missing tests. Instead of: restating the rule in SPEC.

Decided: the scope covers every place a forfeit meets the First to 5 rule, `quick_win?` itself and the found Set's deal that calls it, including a finder who forfeits during their own showing, because a fix covers the whole flaw (loop-rules section 11) and the deal is where the rule ends a room. `end_reason` is left to 249, which already tests it with a forfeit. Instead of: the one `quick_win?` unit example the request names.

Decided: Priority low and Feature Game options, because it is a follow-up from 242 that adds tests for built, working behaviour, and 242's feature is Game options. Instead of: normal.

Decided: the three examples passed on today's code, so red was shown by breaking the code for a run and restoring it (quick_win? skipping forfeited rows failed examples 1 and 2; deal_found_set! skipping a forfeited finder failed example 3), because a characterization test has no missing code to be red against. Instead of: no red run.

Decided: `scores` moved up to the file's top and its `**others` sets each named player's score by its let (`carol: 5`), and `find_set_as` split off `find_set(player)`, which yields during the showing, because the forfeit examples need Carol's score kept and a forfeit between the claim and the deal. Instead of: dropping `**others` and setting Carol's score inline.
