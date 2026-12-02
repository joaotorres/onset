# 99: One home for the Set scan

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: one method lists the Sets among some cards, shared by the game-end check and the bot, and the specs share one helper for a Set's ids.

## Request

Split from 98, part (1). Behind the scenes: one `Card` method listing the Sets among some cards, used by `Card.any_set_on?` and `BotMoveJob`, and one spec helper for a Set's and a non-Set's ids on a game's board, in place of the 13 spec lines that walk `combination(3)` with `Card.valid_set?` themselves. The greedy Set-free board built twice (the cap set in the `Card` spec, the no-Set board in the `BotMoveJob` spec) gets one home too.

## Spec references

SPEC.md, Shared: 4. Data Model > Card (PORO, no DB): `Card.sets_among(cards)`, the one Set scan, and `any_set_on?` built on it (committed with this split). No behaviour changes: the headings that decide what the scan serves stay as they are:

- SPEC.md, Shared: 12. Background Jobs > `BotMoveJob` (a random Set on the board, or nothing when there is none)
- SPEC.md, AI opponent > How a bot plays (When it runs out)
- SPEC.md, Shared: 2. Game Rules (the game ends when the deck is empty and no Set is on the board)

## Scope

**App, two callers of one scan.**

- `Card.sets_among(cards)`: every Set among the given cards, each a trio of `Card`s, in the order `cards.combination(3)` walks them, as a lazy enumerator, exactly as SPEC.md's Card block reads
- `Card.any_set_on?(cards)` answers from `sets_among(cards).any?`, so it still stops at the first Set
- `BotMoveJob#perform` picks its Set as a sample of `Card.sets_among(game.board_cards)` (forced to an array) with `random: Player.bot_random`, doing nothing when there is none, exactly as today. The order of the list is what the seam's lowest draw picks from, so it must be the order `combination(3)` walks

**Specs, one home for a Set's and a non-Set's ids.**

- One module in `spec/support/`, included for every spec type that needs it (model, request, job, system): `set_ids(game)`, the ids of the first Set on the game's board in `combination(3)` order (from `Card.sets_among`), and `non_set_ids(game)`, the ids of the first trio on the board that is not a Set. Each reads `game.board_cards` as given: a caller that reloaded before (`bot_timer_spec`'s helpers, `bot_move_job_spec`'s) passes `game.reload`
- Every spec that finds a Set's or a non-Set's ids on a board itself uses them instead, its own helper gone: `spec/models/bot_timer_spec.rb` (`set_on_board`, `non_set_on_board`), `spec/models/claim_spec.rb` (`find_set_on_board`, `find_non_set_on_board`), `spec/requests/claims_spec.rb` (`valid_set_ids`, the inline `non_set_ids` local and the nested `non_set_ids`), `spec/requests/in_game_rate_limits_spec.rb` (`valid_set_ids`), `spec/support/system/claim_submit.rb` (`set_ids`, `non_set_ids`, whose callers in `spec/system/claim_submit/` pass the game), `spec/jobs/expire_claim_job_spec.rb` (`valid_set_ids`, `non_set_ids`). Every call site is renamed to the shared helper (Edit with `replace_all` per file), with no wrapper left behind
- `spec/jobs/bot_move_job_spec.rb`'s `sets_on_board` (every Set's ids) reads `Card.sets_among`
- One `set_free_ids` in the same module: the ids of the greedy Set-free cards, each card in id order taken when it makes no Set with two already taken (20 cards). The `Card` spec's "cap set" example and `BotMoveJob`'s "no Set on the board" example (its first 12) both use it

Must not touch: what any example asserts, `Card.valid_set?`, the claim's own checks of a picked trio (`Claim`'s `valid_set?` calls on submitted ids are a pick check, not the scan), the `any_set_on?` callers in `Game` and `Claim`, and anything ticket 100 or 101 moves.

## Acceptance criteria

- `Card.sets_among(Card.deck)` holds 1080 trios, each a valid Set, and its first is the cards 0, 1, 2
- `Card.sets_among` of the 20 greedy Set-free cards is empty, and `any_set_on?` is false for them and true for the full deck
- `Card.sets_among` of 12 cards lists its trios in `combination(3)` order (equal to selecting the valid trios of `cards.combination(3)` by hand in the spec)
- `combination(3)` appears in `app/` only inside `Card.sets_among`
- Under `spec/`, `combination(3)` appears only in `non_set_ids` and in the `Card` spec's own check of `sets_among`'s order; the greedy Set-free walk appears once, in `set_free_ids`
- `def set_on_board`, `def non_set_on_board`, `def valid_set_ids`, `def find_set_on_board` and `def find_non_set_on_board` appear nowhere under `spec/`; `def set_ids` and `def non_set_ids` appear once each, in `spec/support/`
- `BotMoveJob`'s "chooses the Set through the seam" example still passes unchanged: the lowest draw takes the first Set in `combination(3)` order
- No `expect` is removed or loosened; `git diff --stat` shows only `app/models/card.rb`, `app/jobs/bot_move_job.rb` and files under `spec/`

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: the `Card` spec examples for `sets_among` above (count and validity on the full deck, first trio, empty on the Set-free cards, `combination(3)` order on 12 cards), red until the method exists. Before moving the spec helpers, run `bundle exec rspec spec/models/bot_timer_spec.rb spec/models/claim_spec.rb spec/models/card_spec.rb spec/requests/claims_spec.rb spec/requests/in_game_rate_limits_spec.rb spec/jobs/bot_move_job_spec.rb spec/jobs/expire_claim_job_spec.rb spec/system/claim_submit` and keep the example counts: the same counts, plus the new `Card` examples, must pass after.

## Out of scope

- Mapping board ids to `Card`s once for `any_set_on?`'s callers in `Game` and `Claim`
- The other spec helpers ticket 98 lists (tickets 100 and 101) and the `CLAUDE.md` rule (101)
- Any change to what a bot picks, when it moves, or when a game ends

## Comments

Decided: `Card.sets_among` is lazy, because `any_set_on?` decides the game's end on every claim and should still stop at the first Set, and `BotMoveJob` forces the list only when it samples. Instead of: an array, which walks every trio for `any?`.

Decided: `set_ids(game)` and `non_set_ids(game)` read the game as given, because some callers reload first and others hold unsaved board changes in a model spec. Instead of: always reloading inside the helper.

Decided: the greedy Set-free cards get one home with the Set ids helpers, because the `Card` spec and the `BotMoveJob` spec build the same 20 cards twice, the same flaw. Instead of: leaving two inline walks.
