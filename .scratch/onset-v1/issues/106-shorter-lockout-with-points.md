# 106: Shorter lockout after a wrong Set for a player who already has points

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: A wrong Set or a Time's up now locks you out for 3 seconds instead of 15 when it cost you a point.

## Request

Reduce the lockout time after a wrong Set when the player already has points.

## Spec references

- SPEC.md, Shared: 2. Game Rules > Round flow (Wrong Set, Time's up) and Edge cases
- SPEC.md, Shared: 4. Data Model > `Player` (`locked_until`, Methods: `lockout_seconds`) and `Claim` (`penalized`)
- SPEC.md, Shared: 6. Round State Machine > Server-side timers (`UnlockBroadcastJob`)
- SPEC.md, 8. Big screen (`/games/:code`), Announcement band, Wrong / Time's up
- SPEC.md, 8. Player screen (`/games/:code/controller`), state 6 Locked out
- GLOSSARY.md, Lockout

## Scope

A wrong Set or a Time's up locks the player out for 3 seconds (`Game::SHORT_LOCKOUT`, a new constant) when the claim cost them a point (`Claim#penalized`, already set today: score above 0 before the −1), and for 15 seconds (`Game::CLAIM_TIMEOUT`, as today) when they were at 0.

- Claim resolution (wrong and expired alike): `locked_until` and the `UnlockBroadcastJob` delay take the lockout's length by that rule
- `Player#lockout_seconds`: the current lockout's length, from the latest wrong or expired claim of that player, as `lockout_reason` finds it
- Player screen: the lockout countdown on SET! (the locked SET! partial, in idle and during a No Set countdown) counts from `locked_until - lockout_seconds` over `lockout_seconds`, its digits starting at that length
- Big screen announcement band, Wrong and Time's up panels: "locked out for N seconds" names the real length
- How to play, the claim rules line: names both lengths, as "Wrong or out of time: −1, but never below 0, and you're locked out for 3 seconds, or 15 if you had no point to lose."
- Every spec that asserts a lockout length of `Game::CLAIM_TIMEOUT` for a player who had points

No schema change: `claims.penalized` exists.

## Acceptance criteria

- A player with score ≥ 1 who submits a wrong Set ends with score − 1 and `locked_until` 3 seconds after the resolution; `UnlockBroadcastJob` is enqueued with a 3-second wait
- The same for a Time's up (expired claim) from a player with score ≥ 1
- A player with score 0 who submits a wrong Set, or whose claim expires, stays at 0 and is locked out for 15 seconds, the unlock job waiting 15 seconds, as today
- A player locked out for 3 seconds can claim SET! again once those 3 seconds pass; a claim before then is refused as today
- `Player#lockout_seconds` returns 3 after a penalized wrong or expired claim and 15 after an unpenalized one
- The locked player screen's SET! countdown has `data-countdown-duration-value` equal to the lockout's length and shows that number of seconds, for both lengths, in idle and during a No Set countdown
- The big screen's Wrong panel reads "Not a Set · locked out for 3 seconds" after a penalized wrong claim and "… for 15 seconds" after an unpenalized one; the Time's up panel's line names the length the same way
- How to play names both lengths, read from the two constants
- Claim timeout, No Set timeout, refusal block and bot behaviour are unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Write first: a model spec on claim resolution for the two lockout lengths, wrong and expired, with the unlock job's wait; a `Player#lockout_seconds` spec; request specs for the locked player screen's countdown values and the big screen announcement text at both lengths.

## Out of scope

- Changing the claim window, `Game::CLAIM_TIMEOUT` itself, or the 3-second announcement flash
- Any lockout length for a bot (a bot never makes a wrong claim)
- The player screen's "Wrong! −1" / "Time's up! −1" panel text when no point was lost (filed as a follow-up below)
- Redrawing design boards

## Comments

Decided: the shorter lockout is 3 seconds, the owner's answer to the triage question. Instead of: 10 or 5 seconds, the options offered.

Decided: "already has points" means the claim cost a point, score above 0 before the −1, read from the existing `Claim#penalized`, because a player at 0 loses nothing and the lockout is their only cost. Instead of: a score above 0 after the −1.

Decided: Time's up gets the same rule as a wrong Set, because SPEC §2 gives them the same penalty. Instead of: shortening only the wrong Set's lockout.

Decided: SPEC now states that a score never goes below 0 and lists `Claim#penalized`, both built (commits c23a227 and b7a34b5) but missing from the spec, because the new rule depends on them. Instead of: leaving the spec saying a plain −1.

Decided: the length lives in a new `Game::SHORT_LOCKOUT` constant and `Player#lockout_seconds` derives each lockout's length from its claim, with no new column, because `penalized` already records it. Instead of: an additive `players.lockout_seconds` column.

Decided: Kind stays behavioural, because the lockout ring, the "Locked" SET! and the announcement panels exist and only their number changes. Instead of: a design pass.

Decided: no conflict with ticket 109 (hide scores): the big screen's "−1" already shows whether a point was lost, and the lockout length tells the same; 109's triage decides what a hidden-scores room shows. Instead of: holding this ticket for it.

Deferred: On the player screen, the locked-out panel shows "Wrong! −1" or "Time's up! −1" even when the player was at 0 and lost no point; show "−1" only when a point was lost, as the big screen's announcement already does. Filed as 111.

Decided: the player screen's "−1" for an unpenalized claim is filed as its own follow-up, because it is a separate mismatch this request did not ask about. Instead of: fixing it in this ticket.

Deferred: Behind the scenes: the design system's note on the dark Locked out boards (`-wrong`, `-timeup`, `docs/design-system.md`, Open questions) still says they draw a 5-second ring and that lockout is 15 s since ticket 20; say that lockout is 3 s when the claim cost a point and 15 s otherwise (ticket 106), and that the boards are redrawn in the next brief that touches lockout. Also add the missing design-system version entry for ticket 111's change to the locked-out line ("−1" only when a point was lost), whose edit went in with no entry. Filed as 113.

Decided: the design-system note is filed as a follow-up, because 106 left the boards alone on purpose and only the note is stale. Instead of: redrawing the boards.

Deferred: Behind the scenes: SPEC.md still says in Step 11 (about lines 939-945) that a wrong Set "bars them for 15s", `Game::CLAIM_TIMEOUT.seconds.from_now` and "disabled for 15s", which contradicts SPEC §2 since this ticket (3 s when the claim cost a point, 15 s otherwise, `Game::SHORT_LOCKOUT`). Give Step 11 the same "since ticket 106" note that Step 13 got for 108, search SPEC.md and GLOSSARY.md for every other "15s" or "15 s" lockout mention, and in the same edit fix the two older stale names: line 120 lists `can_call_set?`, `valid_set_on_board?` and `dealable?` and line 959 names `Game#ended?`, none of which exist in `app/`; say what the code has instead. Records only, no code change. Filed as 160.

Decided: the stale Step 11 text and method names are a Deferred follow-up from the deep review 20261202-205336, because the spec's own §2 is right and only the old step text disagrees. Instead of: a pending decision.
