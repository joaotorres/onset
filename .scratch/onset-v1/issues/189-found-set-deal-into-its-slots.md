# 189: Deal a found Set's replacements into its own slots

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 187. After a found Set's 5 seconds, deal the new cards into the found Set's own slots on the board, so no other card moves, as SPEC §11 (The result on the board, Arrival outline: "on the same slots one after the other") and DESIGN v19 ("on one slot they follow each other, never together") say. `Game#deal_found_set!` builds the board as `remaining + drawn`, so the new cards go to the end and every card after the Set shifts along the column-flow grid on the big screen and every player screen, right after the board held still for 5 seconds. Put each drawn card at the index of a removed card; on a 15 or 18-card board, where no cards come, the remaining cards keep their order. Check every other place that rebuilds the board order (`resolve_no_set!` only appends, which moves nothing). Test: the other nine cards' board positions are unchanged after the deal, and the new cards sit where the Set's three were.

## Comments
