# 97: SPEC Fit names the big screen pill steps as built

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 73. Behind the scenes: SPEC §8 Big screen, Fit says the 44px pill with 24px text runs "from 820px to 919px" for 7 or 8 players; the build runs it from 820px to 1009px (`app/views/games/_board.html.erb:27`, the `h-under-1010` step), as this ticket's Decided line on the moved steps chose. Correct SPEC Fit to "from 820px to 1009px", and check the rest of the Fit bullet and DESIGN v10's Waiting pills against the steps as built (820, 1010, 900 and 768px, and the up-to-6 rooms' 6px row gap under 800px).

## Comments
