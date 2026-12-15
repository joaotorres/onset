# 227: Game state tests: room end with a deleted User, found-set deal and bot level gaps, stale comments

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: tests for room ends with a deleted account, the found Set's deal, No Set deals and bot level changes, and stale comments and names dropped.

## Request

One build for four held follow-ups that close test gaps around game state and drop what earlier builds left stale, combined by the owner's backlog triage on 2026-12-14. Each original ticket's `## Request` has the detail.

- 152: a room holding a Player whose User is deleted ends through the real paths (the deal that empties the deck, a quick-mode player reaching 5), plus a request spec for a join whose User is deleted after `current_user` loads. See 152-orphan-player-room-end-specs.md
- 190: drop the dead `flash_claim:` local and every caller's pass of it; fix the stale found-set banner comments in `app/models/game.rb`, SPEC §10's `.found-set-flash` line and GLOSSARY's Found Set entry; close three test gaps (the miss clear, the arrival outline after a showing, game over through the ending deal). See 190-found-set-stale-docs-and-test-gaps.md
- 192: an 18-card found-set deal example, an assertion that `#resolve_no_set!`'s drawn cards land at the end of `board`, and a corrected comment in `Game#deal_found_set!`. See 192-found-set-deal-test-gaps.md
- 201: a spec that changing a waiting bot's level leaves a logged-in User's saved `bot_level` unchanged. See 201-bot-level-change-keeps-saved-choice-spec.md

## Spec references

The records are fixed in this triage's commit; the build changes no behaviour.

- SPEC Shared: 2. Game Rules > Round flow (Correct Set): a removed slot with no new card closes up and the cards after it shift, keeping their order (now written out)
- SPEC Shared: 10. Cards and visual system > Visual system: `.found-set-flash` names both panels (now corrected), quoted the same in `docs/design-system.md` Shared: Visual rules
- GLOSSARY Found Set (now corrected)
- SPEC Accounts > Deleting an account (ticket 148's guard: an orphan Player never blocks a room's end, a join racing the deletion joins as a guest). No spec change
- SPEC AI opponent > Changing a bot's level, and Accounts > Last game options. No spec change

## Scope

No behaviour change: comments, a dead local and specs only.

Code:

- `app/models/game.rb`: the `RESULT_TIME` comment (lines 7-8) names the found Set's showing (the green border, the Correct panel and the Set found panel), not a banner; the `broadcast_picks` comment (lines 453-455) says the flash claim keeps the Set found panel showing, not a banner; the comment above the board rebuild in `#deal_found_set!` (lines 407-408) says what SPEC Round flow now says: each drawn card takes a removed card's slot, a removed slot with no drawn card closes up and the cards after it shift, keeping their order
- Drop the `flash_claim:` keyword and local that `players/_controller_status` never reads: `Player#broadcast_controller_status` (its signature and `locals:`), its two callers in `Game` (`#broadcast_game_state`, `#broadcast_picks`, and the `flash` local `broadcast_picks` then no longer needs) and `app/views/controllers/show.html.erb:8`. `broadcast_game_state` keeps passing `flash_claim:` to `games/_announcement`, which reads it
- Specs that still call the Set found panel the found-set banner: the `"found-set banner"` play state in `spec/support/system/player_screen.rb` (its key and the call at line 110) and `spec/support/system/player_screen_theme.rb:32` becomes `"Set found panel"`, with its callers in `spec/system/player_screen_theme/light_panels_spec.rb` (comment and line 24) and the three `spec/system/player_screen/*/found_panel_spec.rb`; the titles at `spec/models/claim_spec.rb:366` and `spec/requests/claim_picks_spec.rb:87`; the `banner` local in `spec/requests/games/bot_mark_in_play_spec.rb:75-77`. The assertions that `[data-found-banner]` is absent stay

Tests to add:

- Orphan Player (a Player whose `user_id` names a User deleted with `delete_all`, as `spec/models/game_result_spec.rb`'s "with a Player whose account is gone" builds it), through the real ways a room ends, beside that describe: the found Set's deal that empties the deck (`ClearClaimFlashJob.perform_now`), a quick-mode finder reaching 5 at the deal, and the No Set resolution that deals the deck's last cards (`#resolve_no_set!`). Each: the room ends, nothing raises, `game_results` rows only for the live Users
- Request spec beside the join specs in `spec/requests/players/create_spec.rb`: a logged-in User joins, and the User row is deleted after `current_user` loads and before the Player is inserted (deleted from a stubbed point in between); the Player saves with `user_id` nil and the response redirects to the player screen as a normal join does
- `spec/system/pick_ring/miss_spec.rb:67` ("clears after 5 seconds"): check the clear. Run `ClearClaimFlashJob.perform_now(claim)` and assert the announcement no longer shows "No cards picked" and `flash_claim_id` is nil
- `spec/system/found_set_showing_spec.rb`: after `ClearClaimFlashJob.perform_now`, the three cards dealt into the Set's slots carry the arrival outline (`animate-arrive`, from `Game#just_dealt?`), on the big screen and on a player screen, and no other card does
- `spec/jobs/clear_claim_flash_job_spec.rb`: an 18-card board example, the board after the deal being the board minus the Set, the other 15 in their order
- `spec/models/game_spec.rb` `#resolve_no_set!`: the board after the deal is the old board followed by the drawn cards, in draw order
- `spec/requests/games/create_spec.rb`, beside "is left as it was by a bot added or removed on the waiting screen": changing a waiting bot's level (`PATCH game_bot_path(code, bot)` with a new `level`) changes the bot's level and leaves the logged-in User's saved last game options, `bot_level` included, as they were

## Acceptance criteria

1. `players/_controller_status` is rendered nowhere with a `flash_claim:` local, and `Player#broadcast_controller_status` takes only `game:`
2. No comment in `app/models/game.rb` names a found-set banner, and the `#deal_found_set!` comment no longer says no other card moves
3. No spec title, helper name or play state calls the Set found panel the found-set banner
4. A room holding an orphan Player ends through the deal that empties the deck, through a quick-mode finder's fifth Set at the deal, and through a No Set resolution that empties the deck, raising nothing and writing rows only for live Users, each proved by a spec
5. A join whose User is deleted between `current_user` loading and the insert saves the Player with `user_id` nil and redirects to the player screen, proved by a request spec
6. The time's up spec titled "clears after 5 seconds" checks that the result clears
7. A spec proves the cards dealt at the end of a showing wear the arrival outline on the big screen and a player screen
8. A spec proves an 18-card board keeps the other 15 in order after a found Set's deal
9. A spec proves `#resolve_no_set!` appends the drawn cards to the end of `board`
10. A spec proves changing a waiting bot's level leaves a logged-in User's saved `bot_level` unchanged
11. Every spec that passed before passes, with no change to app behaviour

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: the new examples in criteria 4 to 10 should pass against today's code (they cover built behaviour); a new example that fails is a bug, which the build parks rather than fixes. Then the comment, rename and dead-local changes, with the suite green.

## Out of scope

- The found panels' fade restarting on a redraw (ticket 191)
- Renaming the `flash_claim` association or the `flash_claim_id` column
- A new game-over-through-the-deal system spec: `spec/system/realtime_sync/game_over_spec.rb` already covers it
- Any other record sync in SPEC, GLOSSARY or `docs/design-system.md` (ticket 228)
- Any change to what a screen shows or when

## Comments

Decided: no new spec for game over through the ending deal, because `spec/system/realtime_sync/game_over_spec.rb` already runs `ClearClaimFlashJob` on the deck's last cards and checks game over on both phones and Play again on the big screen. Instead of: a second spec of the same path.

Decided: the orphan Player room-end specs cover the No Set resolution that empties the deck as well as the found Set's deal and the quick-mode fifth Set, because a fix covers every path of the same kind and ticket 148's criterion 1 says "when its deck empties". Instead of: only the two paths the request named.

Decided: SPEC Round flow now says a removed slot with no new card closes up and the cards after it shift, keeping their order, since "so no other card moves on any screen" was wrong for a 15 or 18-card board, the same flaw as the `#deal_found_set!` comment; GLOSSARY's Found Set and the `.found-set-flash` line (SPEC and its quote in `docs/design-system.md`) corrected in the same commit. Instead of: fixing only the code comment and GLOSSARY the request named.

Decided: the specs' "found-set banner" play state and titles are renamed to the Set found panel too, as the same stale name the request fixes in comments. Instead of: leaving the old name in the spec suite.

Decided: Priority normal, because the owner filed this combination; Feature Claiming a SET, which most of it concerns. Instead of: low as polish.

Decided: the join racing the deletion is staged by wrapping `PlayersController#save_player` to delete the User (and its sessions, which reference it) just before the insert, because that is the one point between `current_user` loading and the insert. Instead of: stubbing `User.exists?`, which would skip the real guard.
