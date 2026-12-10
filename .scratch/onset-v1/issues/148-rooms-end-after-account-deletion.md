# 148: A room can always end after a player's account is deleted

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 129. A room must always be able to end, even when a player's account was deleted while the room was in play. A join, a Continue as NAME or a login claim from another browser that read the account just before the deletion committed can still write a Player with the deleted account's user_id (players.user_id has no foreign key), and when that room ends GameResult.write_for's create! breaks the game_results to users foreign key, so the end-of-game update fails. Make every place that writes a result for a Player (GameResult.write_for, at room end and at login claim) skip Players whose User no longer exists, and every place that sets a Player's user_id (join, Continue, Player.claim_for) do so only for a User that still exists, so no room's end depends on an account outliving it.

## Comments
