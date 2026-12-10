# 160: SPEC Step 11's lockout lines match the build

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 106. Behind the scenes: SPEC.md still says in Step 11 (about lines 939-945) that a wrong Set "bars them for 15s", `Game::CLAIM_TIMEOUT.seconds.from_now` and "disabled for 15s", which contradicts SPEC §2 since this ticket (3 s when the claim cost a point, 15 s otherwise, `Game::SHORT_LOCKOUT`). Give Step 11 the same "since ticket 106" note that Step 13 got for 108, search SPEC.md and GLOSSARY.md for every other "15s" or "15 s" lockout mention, and in the same edit fix the two older stale names: line 120 lists `can_call_set?`, `valid_set_on_board?` and `dealable?` and line 959 names `Game#ended?`, none of which exist in `app/`; say what the code has instead. Records only, no code change.

## Comments
