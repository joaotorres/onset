# 108: The game ends once the deck is empty

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Game lifecycle
Model:
Effort:
Changelog: The game now ends as soon as the deck runs out, and the End game vote is gone.

## Request

Game ending: declare the game over once the deck is empty.

SPEC §2 Game end today ends a game when the deck is empty and no Set is left on the board, or early by an End game vote once the deck is empty. This request changes that rule.

## Spec references

- SPEC.md, Shared: 2. Game Rules > Round flow, item 6 **Game end** (the new rule and its history) and Edge cases (the deck running out ends the game; a bot never votes to play again)
- SPEC.md, Shared: 4. Data Model > `Game` (`end_game_voters` unused, kept)
- SPEC.md, Shared: 5. Routes (no `resource :end_game`, no End game rate limit, no `/end_game` row, the `404` list)
- SPEC.md, Shared: 6. Round State Machine (the diagram's `a deal empties the deck ──→ ended`, Key invariants: the room ends only in the transaction of the deal that empties the deck or of the quick win)
- SPEC.md, Shared: 7. Realtime > Actions answer 204 (End game gone from the list)
- SPEC.md, Shared: 10. Cards and visual system > Visual system (the orange meaning row retired)
- SPEC.md, Shared: 12. Background Jobs (`ExpireNoSetJob` ends the game when its deal empties the deck)
- SPEC.md, Shared: 17. Telemetry > Custom events (`end_reason` is `quick_win` or `deck_exhausted`)
- SPEC.md, 8. Big screen (Playing: the deck line has no Deck is empty pill)
- SPEC.md, 8. Player screen (Deck bullet, the pill slot, states 2 Idle and 6 Locked out: no End game vote, no Deck is empty pill)
- SPEC.md, AI opponent > Adding a bot and How a bot plays (no End game vote)

## Scope

The end rule, in the two places a deal happens:

- `Claim#resolve_correct!` (`app/models/claim.rb`): the game ends when the deck after this Set's replacements is empty, whatever is left on the board. The Set still scores its +1, the flash and `last_dealt` are set as today, and the quick win check stays as it is
- `Game#resolve_no_set!` (`app/models/game.rb`): the game ends when the deck after its deal is empty, whatever is left on the board
- Neither checks `Card.any_set_on?` for the end any more. A room already playing with an empty deck (from before the deploy) ends at its next correct Set or No Set resolution, which the two rules above give with no extra code

The End game vote goes, since no screen can ever play with an empty deck:

- `Game#vote_end_game!` and the `end_game_voters: []` line in `Game#restart!`; nothing reads or writes `end_game_voters` any more. No migration: the column stays
- `EndGamesController`, the `resource :end_game` route and its `end_game` rate limit
- `players/controller/_secondary_action.html.erb`: the `elsif game.deck.empty?` branch (the End game button and "Voted to end"), and the partial's comment
- The Deck is empty pills: the `game.deck.empty?` branch of the deck line in `players/controller/_board_strip.html.erb` and in the playing branch of `games/_board.html.erb`; the "N cards left in the deck" line stays as it is
- `TrackingHelper#end_reason`: no `vote` branch, so it returns `quick_win` or `deck_exhausted`
- The code comment on `Game#startable?` that says "vote to end"
- `docs/design-system.md`: drop the retired parts, the Big screen Deck is empty pill row, the orange meaning row, `orange-700` from the meaning fills list, the End game vote in the `_secondary_action` component entry and the Deck is empty pill in the deck line, with a changelog entry and a version bump that say they were removed by ticket 108 and add nothing
- The specs: delete `spec/requests/end_games_spec.rb`; take the End game cases out of `spec/requests/in_game_rate_limits_spec.rb`, `spec/requests/focusable_ids_spec.rb` (`end_game_button`) and `spec/helpers/tracking_helper_spec.rb` (the `vote` reason); rework any spec that plays with an empty deck (`spec/models/game_spec.rb`, `claim_spec.rb`, `bot_spec.rb`, `bot_timer_spec.rb`, `spec/jobs/bot_submit_job_spec.rb`, `spec/requests/games/*`, `spec/requests/players/no_set_refusal_spec.rb`, `spec/support/system/player_screen.rb`, `spec/system/player_screen/*/idle_spec.rb`, `spec/system/realtime_sync/game_over_spec.rb`, `spec/system/telemetry_spec.rb`, the theme specs) so it sets up the state the new rule can reach

Must not touch: the quick mode end, Play again and the ready vote, the game over screens, the No Set flow while the deck holds cards, the How to play page (it already says "The game ends when the deck runs out"), `ExpireNoSetJob` beyond what `resolve_no_set!` gives it, the `end_game_voters` column.

## Acceptance criteria

- A correct Set whose replacements take the deck's last cards ends the game (`status` `ended`), even when the new board holds a Set; the claimer's score rises by 1 first
- A No Set resolution (all active agreed, or the countdown ran out) whose deal takes the deck's last cards ends the game, even when the new board holds a Set
- A correct Set on a board of 15 or 18 with cards left in the deck deals nothing and the game goes on, as today
- A correct Set or No Set resolution that leaves cards in the deck never ends a standard game, whether or not the board holds a Set
- A room playing with an empty deck (set up directly) ends at its next correct Set, and at its next No Set resolution
- Quick mode still ends at 5 points, and when a deal empties the deck first
- `POST /games/:code/end_game` is no route (`404`), and no player screen renders `#end_game_button` or the text "Deck empty"
- Neither the big screen nor the player screen shows "Deck is empty"
- `game_finished`'s `end_reason` is `deck_exhausted` for a standard game that ended by the deck and `quick_win` for a quick win; `vote` is never sent
- Nothing in `app/` reads or writes `end_game_voters`
- `docs/design-system.md` names no Deck is empty pill, End game vote or orange meaning row

## Verification

`bin/test-all && bundle exec standardrb`

Write first, and show red: in `spec/models/claim_spec.rb`, a correct Set on a 12-card board with 3 cards left in the deck, the remaining board holding a Set, ends the game; in `spec/models/game_spec.rb`, `resolve_no_set!` with 3 cards left in the deck and a Set among the new 15 ends the game, and the legacy empty-deck room ends at its next correct Set; in a request spec, `POST /games/:code/end_game` answers `404`. Then remove the vote and update the other specs.

## Out of scope

- A migration dropping `end_game_voters`
- Ending a room already sitting with an empty deck at deploy time (a backfill)
- Any new end-of-game screen, announcement or "last cards" warning
- The board's 18-card cap when no Set is on it and the deck still holds cards
- Ticket 110's deck levels

## Comments

Decided: the game ends in the same update that deals the deck's last cards, from a correct Set or a No Set resolution, and the board left is not played out, because the request says the game is over once the deck is empty. Instead of: one more Set after the last deal, or playing out the board as before.

Decided: the End game vote is retired, its button, `POST /end_game` route, controller, rate limit and the `vote` telemetry reason, because with the game ending as the deck empties no screen ever plays with an empty deck, so the vote could never show. A player screen still showing the button from before the deploy gets a `404` on its tap, accepted as rare. Instead of: keeping the route answering `204` for stale pages.

Decided: no migration; `end_game_voters` stays on `games`, unused and documented so in SPEC §4, because dropping a column is a destructive migration whose rollback loses data. Instead of: a migration dropping `games.end_game_voters`.

Decided: a room left playing with an empty deck at deploy ends at its next correct Set or No Set resolution, which the new rule gives with no extra code, because rooms are short-lived and idle ones are deleted within 24 hours (§12). Instead of: a data backfill ending them at deploy.

Decided: the Deck is empty pills on the big screen and the player screen go, and the orange meaning row with them in SPEC §10 and in the design system, which the build updates with a changelog entry, because nothing can show them any more and removing a state invents nothing (Kind test, behavioural). Instead of: a design pass.

Decided: the How to play page is left as it is, because it already says "The game ends when the deck runs out, or when someone reaches 5 points in a quick game". Instead of: rewording it.

Decided: no `Blocked by: 107`, though both touch the deck line in `games/_board.html.erb`, because builds run one at a time on trunk and 108 only removes the empty-deck branch 107 must not touch. Instead of: blocking on 107.

Decided: Priority normal and Feature Game lifecycle, because it changes how every standard game ends but fixes nothing broken, and Game lifecycle already names the room's start, restart and end. Instead of: high, or a new feature name.
