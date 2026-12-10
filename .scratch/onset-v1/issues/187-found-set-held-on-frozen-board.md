# 187: A found Set stays on a frozen board for 5 seconds, bordered green, then the deal

Status: deployed
Kind: visual
Blocked by: 186
Priority: normal
Feature: Claiming a SET
Model: fable
Effort:
Changelog: After a correct Set the point counts at once and the three cards stay on the board, bordered green, for 5 seconds while nobody can call SET! or No Set; then they go and the board is dealt back up to 12.

## Request

Split from 185. After a correct Set the +1 counts at once and the three cards stay where they are on the board, bordered green on every screen, for 5 seconds (`Game::RESULT_TIME`) with the board frozen: no SET!, card tap or No Set from anyone. Then the deal replaces them (none on a 15 or 18-card board), and the game ends there when that deal empties the deck or the finder reached 5 in First to 5. Bots' timers draw at that deal.

## Spec references

- SPEC Shared: 2. Game Rules > Round flow (Correct Set, Game end); Edge cases (oversized board)
- SPEC Shared: 4. Data Model > `Game` (`flash_claim_id`, `found_set_showing?`, `try_claim!`, `call_no_set!`)
- SPEC Shared: 6. Round State Machine (the diagram), Key invariants (no claim or No Set call while a found Set shows; the room ends from the deal that ends the showing), Server-side timers
- SPEC Shared: 12. Background Jobs (`ClearClaimFlashJob`, `BotMoveJob`)
- SPEC 8. Big screen > Playing; 8. Player screen > Board, state 7 (the board read-only, SET! disabled with no ring, No Set disabled, a locked-out viewer's countdown kept)
- SPEC 11. Selection submission UX > The result on the board (Found Set, What broadcasts, Arrival outline)
- SPEC AI opponent > How a bot plays (Its timer, When it runs out)
- GLOSSARY: Found Set
- Design system v19: Shared: Rules added in v19 (the green border and the arrival outline told apart; while a found Set shows, every player screen), Components > Claim border
- Boards: `result-big-correct-light`, `result-p8-found-dark`

## Scope

- Correct resolution (`Claim#resolve_correct!`, through Submit, `ExpireClaimJob` and `BotSubmitJob` alike): mark the claim correct, +1 at once, clear the claim lock, set `flash_claim_id`, enqueue `ClearClaimFlashJob` after `Game::RESULT_TIME`. Nothing leaves the board, nothing is dealt, the room does not end here
- `Game#found_set_showing?`: `flash_claim` is correct and its cards are still on the board (so a claim resolved under the old code before a deploy, whose cards were already replaced, does not freeze the board)
- `ClearClaimFlashJob`, inside the game lock, when `flash_claim_id` still names the claim: for a correct claim whose cards are on the board, remove them, deal up to 12 (none on a 15 or 18-card board), add them to `discard`, set `last_dealt` and enqueue `ClearLastDealtJob`, clear the refusal (`CLEAR_REFUSAL`), and end the room when the deal empties the deck or the finder has `QUICK_WIN_SCORE` (stats written as they are now, at the update that ends the room); clear `flash_claim_id` in the same update. A wrong or expired claim: clear only, as built
- `try_claim!` and `call_no_set!` refuse while a found Set shows, checked inside the lock; such a SET! logs no `near_tie`
- Bots' timers: the correct claim's resolution draws nothing; the deal that ends the showing draws for every bot, except that when the finder is a bot it draws for that bot alone (today's `bot_set_found?` rule, moved to the deal); a wrong or expired resolution draws for every bot as built. `BotMoveJob` meeting a found Set showing draws a new delay at once for that bot alone
- The green claim border (186's found color) on the three cards on the big screen and every player screen, the claimer's own included, while the found Set shows, from `flash_claim`, also on a page opened mid-showing
- Every player screen while a found Set shows: the board read-only (no card tap starts a claim), SET! disabled with no ring (the 100px disc, `gray-800` with "SET!" in `gray-400` dark; `gray-200` with `gray-600` light), No Set disabled; a viewer locked out keeps the red ring and countdown on SET!. The found-set banner and the Correct panel stay as built here: 188 replaces them
- Update the specs that expect the deal, the arrival outline or game over in the update that judges a correct claim (realtime sync, bots, game end, quick mode, stats)
- Must not touch: the wrong and time's up flow (186), the Set found panel and the banner (188), the No Set resolution's own deal

## Acceptance criteria

- A correct Submit adds +1 to the finder's score on every scoreboard at once, while the three cards stay in their slots on the board and wear the green border on the big screen, the finder's screen and another player's
- For those 5 seconds a SET! (button or card tap) and a No Set call from any player are refused, a refused SET! logging no `near_tie`; SET! renders disabled with no ring and No Set disabled on every player screen, and a locked-out viewer keeps their lockout countdown
- After 5 seconds the three cards are replaced by three new ones with the arrival outline (3 s from the deal); on a 15-card board they leave with no replacements and the board is 12
- A correct Set whose deal empties the deck shows its 5 seconds, then the room ends (game over on every screen, game results written); in First to 5, the Set that reaches 5 does the same
- A correct claim's resolution enqueues no `BotMoveJob`; the deal that ends a person's found Set enqueues one per bot; the deal that ends a bot's found Set enqueues one for that bot alone; a bot whose timer runs out during the showing enqueues a new one for itself
- A big screen or player screen loaded mid-showing shows the three cards bordered green
- A room whose `flash_claim` is correct but whose cards are no longer on the board is not frozen, and its `ClearClaimFlashJob` deals nothing

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: model specs for correct resolution (score at once, board, deck and status unchanged), `found_set_showing?`, and `try_claim!` / `call_no_set!` refused while it holds; a new `spec/jobs/clear_claim_flash_job_spec.rb` for the deal, the 15-card board, the deck-emptying and First to 5 endings, and the stale claim; bot timer specs (`spec/models/bot_timer_spec.rb`, `spec/jobs/bot_move_job_spec.rb`) for the draws moved to the deal; a system spec for the green border on two screens with SET! and No Set disabled, then the deal.

## Out of scope

- The Set found panel in the status slot, removing the found-set banner, the Correct panel's cards and its fade (188)
- A new column for the showing: `flash_claim_id` carries it (185's Decided line)
- Changing the No Set flow or the lockout

## Comments

Deferred: After a found Set's 5 seconds, deal the new cards into the found Set's own slots on the board, so no other card moves, as SPEC §11 (The result on the board, Arrival outline: "on the same slots one after the other") and DESIGN v19 ("on one slot they follow each other, never together") say. `Game#deal_found_set!` builds the board as `remaining + drawn`, so the new cards go to the end and every card after the Set shifts along the column-flow grid on the big screen and every player screen, right after the board held still for 5 seconds. Put each drawn card at the index of a removed card; on a 15 or 18-card board, where no cards come, the remaining cards keep their order. Check every other place that rebuilds the board order (`resolve_no_set!` only appends, which moves nothing). Test: the other nine cards' board positions are unchanged after the deal, and the new cards sit where the Set's three were. Filed as 189.

Deferred (minor): Tidy what 187 and 188 left stale, and close three test gaps. The `RESULT_TIME` comment (`app/models/game.rb:7-8`) and `broadcast_picks`' comment (`game.rb:420-421`) still name the found-set banner; the `flash_claim:` local passed to `players/_controller_status` (`Player#broadcast_controller_status`, `Game` at `game.rb:416`, `controllers/show.html.erb:8`) is no longer read, so drop it there and in every caller; SPEC §10's `.found-set-flash` token line names only the big screen's Correct panel, where the player screen's Set found panel uses it too; GLOSSARY.md's Found Set entry says "before the deal replaces them", where on a 15 or 18-card board no cards replace them. Tests: `spec/system/pick_ring/miss_spec.rb:68`, titled "clears after 5 seconds", never checks the clear (check it, or retitle and check it elsewhere); nothing checks the arrival outline on the cards dealt at the end of a showing; nothing checks game over on the screens through the deal that ends the room (the job spec checks `ended` only). Filed as 190.
