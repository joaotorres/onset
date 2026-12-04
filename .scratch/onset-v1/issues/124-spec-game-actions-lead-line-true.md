# 124: SPEC §4 Game actions lead line true of each method

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 122. SPEC §4 Game, Actions says every listed action runs "under the lock (§6) and nil when ignored", but `release_claim!`, `cancel_no_set!` and `resolve_no_set!` take no lock and never return nil, `vote_start!` and `vote_play_again!` return the game on a repeat vote; the lead line is reworded so it is true of each method listed (a group for those under the lock, the rest named), and the Player methods list and any other "each ..." lead line in §4 are checked the same way.

## Comments
