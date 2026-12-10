# 148: A room can always end after a player's account is deleted

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accounts
Model: fable
Effort:
Changelog: A game now always ends, even if a player joined it or logged in just as their account was being deleted.

## Request

Deferred from 129. A room must always be able to end, even when a player's account was deleted while the room was in play. A join, a Continue as NAME or a login claim from another browser that read the account just before the deletion committed can still write a Player with the deleted account's user_id (players.user_id has no foreign key), and when that room ends GameResult.write_for's create! breaks the game_results to users foreign key, so the end-of-game update fails. Make every place that writes a result for a Player (GameResult.write_for, at room end and at login claim) skip Players whose User no longer exists, and every place that sets a Player's user_id (join, Continue, Player.claim_for) do so only for a User that still exists, so no room's end depends on an account outliving it.

## Spec references

- SPEC Accounts, Deleting an account (What it deletes: a join or login claim racing the deletion, ticket 148)
- SPEC Accounts, Stats (What is kept: results only for a Player whose User still exists)
- SPEC Accounts, Claim profile (Joining logged in, At login)
- SPEC Shared: 4. Data Model, `Player` (`user_id`) and Account tables (`game_results`)

## Scope

The flaw is one shape: a write that links to a User read earlier in the request, while the account can be deleted in between. Searched every write of a Player's `user_id` and every `game_results` insert; these are all of them:

- `GameResult.write_for(game, players)`: writes a row only for a Player whose `user_id` names a User that exists at the time of the write, inside the transaction that writes it. Covers both callers: the room's end (`Game#write_results`, the `after_update` inside the end-of-game transaction) and the login claim (`Player.claim_for`). A Player whose User is gone is skipped and the others still get their rows
- The join (`PlayersController#create`, `POST /games/:code/players`): the new Player takes the logged-in User's id only when that User still exists, checked in the write transaction that inserts the Player; otherwise it joins as a guest (`user_id` nil) and the join still succeeds. The model is a natural home (a guard on `Player` that any writer of `user_id` through callbacks gets), but where it lives is the build's choice
- The login claim (`Player.claim_for`): the guest Player becomes the User's only when the User still exists, checked and written atomically (one conditional `UPDATE`, or a transaction holding both), and its result is written only then
- Rails 8 runs SQLite write transactions as `BEGIN IMMEDIATE`, so a check and a write in one transaction are serialized against `User#delete_account!`'s transaction. Rely on that, and do not move the check outside the write's transaction
- Must not touch: `User#delete_account!`, the schema (no migration), the stats page, any game screen or broadcast

## Acceptance criteria

1. A room holding a Player whose `user_id` names no existing User (an orphan, as the race leaves) ends normally when its deck empties or a quick-mode player reaches 5: the status becomes `ended`, no error is raised, no `game_results` row is written for the orphan, and every other Player with an existing User gets their row as before
2. `GameResult.write_for(game, [orphan])` for an ended room writes nothing and raises nothing
3. A join whose User is deleted after the request loaded it but before the Player is inserted creates the Player with `user_id` nil and redirects to the player screen as a normal join does
4. A join by a User who exists still sets `user_id` and writes `last_player_name`, as today
5. `Player.claim_for(user, token)` for a User that no longer exists leaves the guest Player's `user_id` nil and writes no result, raising nothing; for an existing User it claims and writes the result as today
6. A Player is never saved with a `user_id` that names no existing User by any of the paths above

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Model spec on `GameResult.write_for`: an ended room with one orphan Player (create it with the `user_id` of a User deleted by `delete_all`, as the race leaves it) and one Player of a live User: one row, the live User's
- Model spec on `Game`: a playing room with an orphan Player ends through the deal that empties the deck, and its status is `ended` (criterion 1)
- Model spec on `Player.claim_for` with a User whose row is gone
- The join's race: a spec that deletes the User row after `current_user` is loaded and before the save (a model-level spec of the guard is enough if the guard lives on `Player`; a request spec can delete the row from a stubbed point), asserting criterion 3

## Out of scope

- A foreign key on `players.user_id` (with `on_delete: :nullify`), or nulling orphans already in the database: both are migrations that touch data
- Continue as NAME (`POST /games/:code/players/continue`): it writes no `user_id`, only this browser's cookie
- The login that races its own account's deletion failing at `start_new_session_for` (the `sessions` foreign key already refuses the orphan row)
- Whether a re-login after deleting should claim this browser's guest Player of a finished room (the review's pending decision on 129)
- Any change to what the stats page shows

## Comments

Decided: a Player whose User no longer exists is skipped by `GameResult.write_for`, and join and login claim set `user_id` only for a User checked to exist in the same write transaction, as the request asked, written into SPEC Accounts, Deleting an account and Stats. Instead of: a foreign key on `players.user_id` with `on_delete: :nullify`, which on SQLite rebuilds the players table and first needs orphans nulled, a data change.

Decided: no migration and no backfill of orphans already in the database, because the skip in `write_for` makes them harmless when their room ends and rooms are deleted a day after their last action. Instead of: a data migration nulling them.

Decided: Continue as NAME is left unchanged, because it writes no `user_id`, only this browser's player cookie, and it finds the Player by the User's id, which the deletion has already nulled once committed. Instead of: adding a check that guards nothing.

Decided: the login that races its own account's deletion is left as it is, because `start_new_session_for` hits the `sessions` foreign key first and writes nothing, so no orphan and no room is affected. Instead of: widening this ticket to the login flow.

Decided: the join guard lives on `Player` as a `before_save` that nulls a `user_id` naming no User (only when `user_id` is about to change), and `claim_for` wraps its check, write and result in one transaction, because every writer of `user_id` then gets it and the check sits inside the write's transaction. Instead of: a check in the controller.

Decided: Model: fable, because the fix sits in the end-of-game transaction every room depends on and a wrong concurrency check is hard to spot in review. Security left empty: it changes no one's access to anything. Instead of: the default model.

Deferred (minor): cover a room holding a Player whose User is gone through the real ways a room ends, in a `Game` model spec: the deal that empties the deck and a quick-mode player reaching 5 (today's spec in `spec/models/game_result_spec.rb` sets `status: :ended` directly), and a request spec for the join whose User is deleted after `current_user` loads, asserting it joins as a guest and redirects to the player screen (ticket 148, criteria 1 and 3). Filed as 152.

Deferred (minor): One check for "this User row still exists", written three ways in two models for one rule: `GameResult.write_for`'s `User.where(id: ...).pluck(:id)` (`app/models/game_result.rb`, the local named `live`), `Player.claim_for`'s `User.exists?` and `Player#drop_deleted_user_id` (`app/models/player.rb`); keep each inside its write's transaction. Also one `spec/support` helper for the deleted-User set-up ("create a User, then `User.where(id:).delete_all`") inlined twice in `spec/models/game_result_spec.rb` and once in `spec/models/player_spec.rb`. Filed as 172.

Deferred (minor): SPEC §4 Data model names the methods 148 changed: the `Player` Methods line ("every public one") adds `Player.claim_for(user, session_token)` (the login claim, Accounts > Claim profile, checked against a live User in one transaction), and the Account tables add `GameResult.write_for` (rows only for Players whose User still exists). Filed as 173.
