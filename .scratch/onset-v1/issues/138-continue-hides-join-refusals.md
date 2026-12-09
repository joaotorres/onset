# 138: Continue as NAME hides join-only refusals

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 133. on the join page, a logged-in player who already has a Player in the room sees join-refusal errors above **Continue as NAME**, which still works: "This room is full" shows for a full room (`app/views/players/new.html.erb` adds it before the Continue branch), though SPEC Claim profile says the cap does not apply to Continue. Every base error that only refuses a new join (the full room, and any other such message the page puts in that box) is left out when the page shows Continue; errors that apply to Continue too, such as the join rate limit's, stay. A request spec covers a full room with Continue.

## Comments
