# 152: Cover a room with an orphan Player through the real ways a room ends

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 148. Cover a room holding a Player whose User is gone through the real ways a room ends, in a `Game` model spec: the deal that empties the deck and a quick-mode player reaching 5 (today's spec in `spec/models/game_result_spec.rb` sets `status: :ended` directly), and a request spec for the join whose User is deleted after `current_user` loads, asserting it joins as a guest and redirects to the player screen (ticket 148, criteria 1 and 3).

## Comments

Closed 2026-12-14: merged into 227.
