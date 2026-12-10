# 189: Deal a found Set's replacements into its own slots

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Claiming a SET
Model:
Effort:
Changelog: After a Set is found, the new cards land in that Set's own spots, so the rest of the board stays put.

## Request

Deferred from 187. After a found Set's 5 seconds, deal the new cards into the found Set's own slots on the board, so no other card moves, as SPEC §11 (The result on the board, Arrival outline: "on the same slots one after the other") and DESIGN v19 ("on one slot they follow each other, never together") say. `Game#deal_found_set!` builds the board as `remaining + drawn`, so the new cards go to the end and every card after the Set shifts along the column-flow grid on the big screen and every player screen, right after the board held still for 5 seconds. Put each drawn card at the index of a removed card; on a 15 or 18-card board, where no cards come, the remaining cards keep their order. Check every other place that rebuilds the board order (`resolve_no_set!` only appends, which moves nothing). Test: the other nine cards' board positions are unchanged after the deal, and the new cards sit where the Set's three were.

## Spec references

- SPEC Shared: 2. Game Rules > Round flow (Correct Set: each new card into a removed card's slot, in board order)
- SPEC Shared: 2. Game Rules > Edge cases (the oversized board: the other cards keep their order; a slot with no new card closes up)
- SPEC Shared: 4. Data Model > `Game` (`board`: the order every screen lays the cards out)
- SPEC 11. Selection submission UX > The result on the board (Found Set: the deal replaces them in their own slots)
- Design system v19: Shared: Rules added in v19 (the green border and the arrival outline on one slot follow each other)

## Scope

- The deal that ends a found Set's showing (`Game#deal_found_set!`, called by `ClearClaimFlashJob`): build the new `board` by walking the current board in order, keeping each card that stays where it is and putting the next drawn card in place of each removed card. When fewer cards are drawn than removed (a 15 or 18-card board draws none), the removed slots left without a card close up, the other cards keeping their order. Everything else that deal does (deck, discard, `last_dealt`, `ClearLastDealtJob`, the refusal, `flash_claim_id`, the room's end) stays as built
- The other places that write `board` were checked at triage: `start!` and `restart!` deal a fresh board, and `resolve_no_set!` appends, which moves no card. The views (`games/_board`, `players/controller/_board_strip`) render `board_cards` in board order with no sort. None changes
- Must not touch: the No Set deal, the views, the arrival outline, the found Set's showing and its borders

## Acceptance criteria

- After a found Set's deal on a 12-card board, the nine cards that stayed are at the same `board` indices as before, and the three new cards sit at the indices the Set's three held, the first drawn card at the lowest of those indices
- A Set whose cards are not adjacent (for example at indices 1, 6 and 11) is replaced at exactly those indices
- On a 15-card board the deal leaves the other 12 in their order, and on an 18-card board the other 15 in theirs
- A deal that empties the deck places its cards the same way and still ends the room
- `last_dealt` still names the drawn cards, and the No Set deal still appends its cards to the end

## Verification

`bin/test-all && bundle exec standardrb`

Tests first, in `spec/jobs/clear_claim_flash_job_spec.rb` (the deal's existing home): a Set at non-adjacent indices on a 12-card board, asserting the whole new `board` array (kept cards at their indices, drawn cards in the Set's slots, in draw order); a 15-card board asserting the remaining 12 in their original order.

## Out of scope

- Animating the cards into their slots, or any change to the arrival outline or the green border
- Reordering after a No Set deal, or changing where its cards go
- The stale docs and test gaps 190 covers

## Comments

Decided: each drawn card takes a removed card's slot in board order (the first drawn card the lowest index), and a removed slot with no drawn card closes up, because that keeps every other card still, as SPEC §11 and DESIGN v19 already describe, and matches the oversized-board rule the request gives. Instead of: leaving the slot empty on a 15 or 18-card board, which the grid has no way to show.

Decided: no spec question asked; SPEC Round flow, Edge cases, `Game` `board` and The result on the board now say where the new cards go, because §11 and DESIGN v19 already implied it ("on the same slots"). Instead of: no spec change.

Decided: Priority high, because the built deal moves every card after the found Set on every screen right after the board held still, against SPEC §11 and DESIGN v19, and players lose their place on each Set. Instead of: normal, as a follow-up.

Deferred (minor): Close the test gaps 189's deal left and fix its comment: add an 18-card board example to `spec/jobs/clear_claim_flash_job_spec.rb` asserting the other 15 keep their order after a found Set (189's criteria name it; only the 15-card case is tested), add an assertion to the `#resolve_no_set!` specs in `spec/models/game_spec.rb` that the drawn cards land at the end of `board` (189's last criterion; today only sizes, deck and `last_dealt` are checked), and reword the comment above the board rebuild in `Game#deal_found_set!` so it does not say "No other card moves" where, on a 15 or 18-card board, cards after a closed-up slot do shift. Filed as 192.
