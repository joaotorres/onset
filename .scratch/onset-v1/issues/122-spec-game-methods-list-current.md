# 122: SPEC §4 Game methods list names every method built

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Game options
Model:
Effort:
Changelog: Behind the scenes: the spec's lists of the Game and Player methods now name every public method the code has, and no longer name three that never existed.

## Request

Deferred from 109. Behind the scenes: SPEC §4 Data Model, `Game` Methods lists `scores_visible?`, `deck_level` and `deck_count_visible?` but not `Game#scoreboard_players` (join order while scores are hidden, standings otherwise; the one list both scoreboards and the telemetry reporter flag read, 109) or `Game#broadcast_picks` (redraws the big screen's `#board` and every other player's `#controller_status` when the current claim's picks change, 104); add both to that list, and check the rest of the `Game` methods the range added against it.

## Spec references

Edited by this triage, to match the code:

- SPEC.md, Shared: 4. Data Model > `Game`, Methods
- SPEC.md, Shared: 4. Data Model > `Player`, Methods

## Scope

Records only, edited in this triage: SPEC.md. No code, no tests.

- `Game` Methods: now "every public one", in five groups (questions, the waiting room, the standings, actions, broadcasts) with a clause each from the code's own comments. Adds `scoreboard_players` and `broadcast_picks` (the two the request names) and every other public method that was missing: `current_claim`, `just_dealt?`, `board_cards`, `free_colors`, `full?`, `ready?`, `ready_count`, `ready_waiting_count`, `startable?`, `play_again_waiting_count`, `standings`, `winner`, `rank_of`, `start!`, `restart!`, `vote_start!`, `vote_play_again!`, `add_bot!`, `remove_bot!`, `try_claim!`, `release_claim!`, `call_no_set!`, `refuse_no_set!`, `join_no_set!`, `cancel_no_set!`, `resolve_no_set!`, `broadcast_game_state`, `broadcast_lobby_state`. Only 109 and 110 added methods since the last deploy; the rest were missing from before
- Drops `can_call_set?`, `valid_set_on_board?` and `dealable?`: no code has ever defined them (searched app, lib, spec and history). The rules they stood for live in `try_claim!`, `Card.any_set_on?` and the deal code
- `Player` Methods, the sibling list with the same flaw: adds `seen!`, `lockout_claim`, `lockout_reason`, `enqueue_bot_move`, `broadcast_controller_status` and the class method `Player.bot_name`

Must not touch: code, specs, the glossary (no term changes), `Claim` (its section has no methods list).

## Acceptance criteria

- Every public instance method of `Game` in `app/models/game.rb` appears by name in SPEC §4 `Game` Methods, and `scoreboard_players` and `broadcast_picks` are described
- Every public method of `Player` appears by name in SPEC §4 `Player` Methods
- `can_call_set?`, `valid_set_on_board?` and `dealable?` appear nowhere in SPEC.md

## Verification

`grep -c "scoreboard_players" SPEC.md && grep -c "broadcast_picks" SPEC.md && ! grep -q "can_call_set?\|valid_set_on_board?\|dealable?" SPEC.md`

Tests to write first: none, records only. Passed in this triage.

## Out of scope

- Any code change, including a method nothing calls (`release_claim!`) or a private method
- A methods list for `Claim` or `Card`

## Comments

Decided: the ticket closes in triage as `done`, as tickets 58, 66, 82, 91 and 97 did, because it is a records edit and a build session would spend itself on prose. Instead of: a ready-for-agent brief.

Decided: the list names every public method, not only the range's, because the request's title says "every method built" and the list was already missing 30 and naming 3 that never existed, so patching two names would leave it wrong. Instead of: adding only `scoreboard_players` and `broadcast_picks`.

Decided: the three methods no code defines are dropped, not built, because the rules they named are enforced elsewhere (`try_claim!`, `Card.any_set_on?`, the deal) and no ticket asks for them. Instead of: keeping them in the list.

Decided: the `Player` Methods list is fixed too, because it has the same flaw (six public methods missing). Instead of: leaving it for a request of its own.

Decided: no spec conflict with spec changes since deploy-20261203-1119 or open tickets, because the only SPEC commit since is 109's, which this list now names, and 121 touches system specs only. Instead of: blocking on either.

Decided: Priority low, Feature "Game options" (109's, the ticket it came from), Model and Security empty, because no user notices a records fix. Instead of: normal.

Deferred: SPEC §4 Game, Actions says every listed action runs "under the lock (§6) and nil when ignored", but `release_claim!`, `cancel_no_set!` and `resolve_no_set!` take no lock and never return nil, `vote_start!` and `vote_play_again!` return the game on a repeat vote; the lead line is reworded so it is true of each method listed (a group for those under the lock, the rest named), and the Player methods list and any other "each ..." lead line in §4 are checked the same way. Filed as 124.

Decided: this is left out of 122 and filed as a follow-up, because 122 only had to name every public method, and the lead line's claim was already there. Instead of: reopening 122.
