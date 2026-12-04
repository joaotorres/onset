# 126: Player Game over fits 8 players on a small phone with the link

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 123. The player Game over at 375x667 with 8 players: measure whether all 8 standings rows stay visible with the link built in; where the list scrolls inside itself, take the slack from the 12px gap above the Play again block first, as SPEC state 8 says (the code has no rule that shrinks the gap, so the list scrolls straight away), and add specs for the visible rows, for the link's colors in both themes and for its hover look applying only on hover devices (big screen `hover:`, player screen `lg:hover:`), which no spec asserts today.

## Comments
