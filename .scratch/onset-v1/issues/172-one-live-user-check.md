# 172: One live-User check in GameResult and Player

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 148. One check for "this User row still exists", written three ways in two models for one rule: `GameResult.write_for`'s `User.where(id: ...).pluck(:id)` (`app/models/game_result.rb`, the local named `live`), `Player.claim_for`'s `User.exists?` and `Player#drop_deleted_user_id` (`app/models/player.rb`); keep each inside its write's transaction. Also one `spec/support` helper for the deleted-User set-up ("create a User, then `User.where(id:).delete_all`") inlined twice in `spec/models/game_result_spec.rb` and once in `spec/models/player_spec.rb`.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
