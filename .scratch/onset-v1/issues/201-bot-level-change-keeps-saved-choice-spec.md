# 201: Test that a bot level change keeps the saved bot choice

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 196. Test that changing a waiting bot's level (`PATCH /games/:code/bots/:id`) leaves a logged-in User's saved `bot_level` unchanged, beside the add and remove cases in `spec/requests/games/create_spec.rb`, now that ticket 198 built the level change; the code already leaves it alone. From quick review 20261210-183841.

## Comments

Closed 2026-12-14: merged into 227.
