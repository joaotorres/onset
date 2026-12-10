# 160: SPEC Step 11's lockout lines match the build

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: SPEC's implementation plan notes that a wrong Set's lockout is 3 s when it cost a point since ticket 106, and says what the code has in place of `Game#ended?`'s end check.

## Request

Deferred from 106. Behind the scenes: SPEC.md still says in Step 11 (about lines 939-945) that a wrong Set "bars them for 15s", `Game::CLAIM_TIMEOUT.seconds.from_now` and "disabled for 15s", which contradicts SPEC §2 since this ticket (3 s when the claim cost a point, 15 s otherwise, `Game::SHORT_LOCKOUT`). Give Step 11 the same "since ticket 106" note that Step 13 got for 108, search SPEC.md and GLOSSARY.md for every other "15s" or "15 s" lockout mention, and in the same edit fix the two older stale names: line 120 lists `can_call_set?`, `valid_set_on_board?` and `dealable?` and line 959 names `Game#ended?`, none of which exist in `app/`; say what the code has instead. Records only, no code change.

## Spec references

No spec change in what the app does: SPEC `## Shared: 2. Game Rules` (Round flow, 4. Wrong Set and Time's up) and `## Shared: 6. Round State Machine` (Key invariants) already say it. Edited by this triage, to match them:

- SPEC.md, `## 15. Implementation plan (vertical slices)` > `### Step 11 — Wrong-claim lockout`: Goal, the `locked_until` bullet and Acceptance each carry a "since ticket 106" note
- SPEC.md, `## 15. Implementation plan (vertical slices)` > `### Step 13 — Game end + Play again`: the `Game#ended?` bullet says what the code has

## Scope

Records only, edited in this triage: SPEC.md, the two Step sections above. No code, no tests.

- Step 11: Goal "(since ticket 106, 3 s when the claim cost a point and 15 s otherwise, §2 Round flow)"; the `locked_until` bullet "(since ticket 106, the lockout's own length from now: `Game::SHORT_LOCKOUT` when the claim is `penalized`, `Game::CLAIM_TIMEOUT` otherwise, §2 Round flow)"; Acceptance "(since ticket 106, 3 s when the wrong Set cost a point)"
- Step 13: `ended?` is only the `status` enum's predicate, and the deal that empties the deck sets `ended` itself, in a correct claim's update or `Game#resolve_no_set!` (§6 Key invariants)
- Must not touch: GLOSSARY.md, docs/design-system.md, any file under `app/`, the other Steps' history

## Acceptance criteria

- SPEC Step 11's Goal, `locked_until` bullet and Acceptance each name the 3 s lockout for a claim that cost a point, since ticket 106, keeping the original 15s text as history
- SPEC Step 13's `Game#ended?` bullet says the code has no end check by that name and where the room ends instead
- No other lockout length in SPEC.md or GLOSSARY.md reads 15 s for everyone (Decided below)

## Verification

`grep -c 'since ticket 106, 3 s when the claim cost a point and 15 s otherwise' SPEC.md && grep -c 'only the .status. enum.s predicate' SPEC.md && grep -c 'locked_until = Game::CLAIM_TIMEOUT.seconds.from_now. inside the same transaction (since ticket 106' SPEC.md`

Tests to write first: none, records only. Passed in this triage.

## Out of scope

- The other stale lines in the plan's history (Step 8 and Step 14's auto-submit on the third tap): history the Step sections keep, and §11 already tells the story
- Any glossary or design system edit

## Comments

Decided: the ticket closes in triage as `done`, as 122 and 155 did for records fixes, because the change is three notes in two Step sections and a build session would spend itself on prose. Instead of: a ready-for-agent brief.

Decided: no edit for `can_call_set?`, `valid_set_on_board?` and `dealable?`, because triage 122 (5623330) already replaced §4's Methods lists with every public method the code has, and none of the three appears in SPEC.md now. Instead of: editing a line that is gone.

Decided: Step 13 says `ended?` is the `status` enum's predicate rather than that it does not exist, because Rails defines `Game#ended?` from `enum :status`, so the name is in the code but not as the end check the step describes; the end is set by the deal that empties the deck (Claim's correct resolution, `Game#resolve_no_set!`). Instead of: "no such method".

Decided: Step 11 gets notes beside the old text, as Step 13 has for 108, not a rewrite, because §15 is kept as history. Instead of: replacing the 15s text.

Decided: no other lockout edit, because every other 15 s in SPEC.md and GLOSSARY.md is the claim window (`CLAIM_TIMEOUT`), the No Set countdown or refusal block (`NO_SET_TIMEOUT`), or already names both lengths (§2 Edge cases, §4 `locked_until`, §6 Server-side timers, §8 Big screen and Player screen state 6, Hide scores, GLOSSARY Lockout). Instead of: further notes.

Decided: no conflict with open tickets or spec changes since deploy-20261209-1805, because none of them touches §15, the lockout or the game's end. Instead of: blocking on any of them.

Decided: Priority low, Feature Claiming a SET (106's), Model and Security empty, because no user notices a records fix. Instead of: normal.
