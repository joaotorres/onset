# 115: Mixed-level bots share Sets

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Mixed-level bots share Sets: a bot's own Set restarts only that bot's timer, while anything a person does (a Set, a wrong claim, a No Set deal) and the start or restart still restart every bot's timer (pending decision from review 20261202-190208, option 1)

The owner picked option 1 of the review's pending decision. Today every bot restarts its delay on any board change, and the levels' delays do not overlap (Hard 6 to 15 s, Medium 15 to 30 s, Easy 30 to 50 s), so the room's fastest bot takes every bot Set and slower bots stay at 0. Against people nothing should change: a quick table still keeps every bot waiting. When the people stall, the bots share Sets by pace. SPEC's AI opponent > How a bot plays rule changes with it.

## Comments
