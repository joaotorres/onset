# 111: Player lockout panel shows −1 only when a point was lost

Status: deployed
Kind: behavioural
Blocked by: 106
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: The locked-out panel shows "−1" only when you actually lost a point.

## Request

Deferred from 106. On the player screen, the locked-out panel shows "Wrong! −1" or "Time's up! −1" even when the player was at 0 and lost no point; show "−1" only when a point was lost, as the big screen's announcement already does.

## Spec references

- SPEC.md, 8. Player screen (`/games/:code/controller`), state 6 Locked out
- SPEC.md, Shared: 4. Data Model > `Claim` (`penalized`)
- SPEC.md, 8. Big screen (`/games/:code`), Announcement band, Wrong / Time's up (already shows "−1" only when `penalized`)
- docs/design-system.md, `players/controller/_status_panel`, locked out

## Scope

- `app/views/players/controller/_status_panel.html.erb`, the `:locked` variant: "Wrong!" or "Time's up!" as today, followed by " −1" only when the claim that caused the lockout is `penalized`
- `Player`: read that claim once. 106 adds `Player#lockout_seconds` from the same latest wrong or expired claim that `lockout_reason` finds; expose that claim (for example a `lockout_claim` method both use) rather than a third query, so reason, length and "−1" always come from one claim
- Specs that assert "Wrong! −1" for a claim with no point lost: `spec/requests/games/playing_spec.rb` (the locked-out status slot example, which resolves a claim without `penalized`) and `spec/system/claim_submit/submit_spec.rb` (the wrong submit example). Make each set up the case it means, a penalized claim where it expects "−1"

Searched for the same flaw elsewhere: the big screen announcement already checks `penalized`; the How to play line states the rule ("−1, but never below 0"); the scoreboards show only the Locked tag; the found-set banner shows "+1". No other place shows "−1" for a claim.

Must not touch: the lockout length, claim resolution, the big screen announcement, the panel's look.

## Acceptance criteria

- A player locked out after a wrong claim that cost a point (`penalized`) sees "Wrong! −1" in the status slot
- A player locked out after a wrong claim at score 0 (not `penalized`) sees "Wrong!" with no "−1"
- The same two cases for a Time's up: "Time's up! −1" and "Time's up!"
- The panel keeps its red tint, border and shake in all four cases
- Locked out during the block after a refusal, the refused panel still takes the status slot, as today
- The big screen announcement is unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Write first: request specs on the player screen's locked-out status slot for the four cases (wrong and expired, penalized and not), asserting the panel's exact text.

## Out of scope

- Hiding "−1" when scores are hidden (ticket 109 decides what a hidden-scores room shows)
- Any change to the lockout length or the big screen
- Redrawing design boards

## Comments

Decided: the panel reads "Wrong!" or "Time's up!" alone when no point was lost, with SPEC §8 Player screen state 6 and the `Claim` `penalized` row updated to say so, because the big screen already drops "−1" the same way. Instead of: a different wording such as "Wrong! No point lost".

Decided: Blocked by 106, because 106 adds `Player#lockout_seconds` from the same claim and this build should read reason, length and "−1" from one lookup. Instead of: building it alongside 106 with a separate query.

Decided: Kind stays behavioural and triage updated the design system's locked-out line to say "−1" shows only when a point was lost, because the panel exists and only its text changes. Instead of: a design pass.

Decided: Priority normal, because the wrong "−1" is a small misstatement only players at 0 see. Instead of: high.

Decided: no conflict with 109 (hide scores), still in triage: whether a hidden-scores room shows "−1" at all is 109's to decide, on both screens. Instead of: holding this ticket for it.

Deferred: Behind the scenes: `Player#lockout_claim` is not memoized, and the player screen's status panel and locked SET! countdown each call it, so one render looks the claim up twice, where 111's scope said to read it once. Memoize it per render (and keep `Player#lockout_reason` and `Player#lockout_seconds` on that one lookup). Filed as 114.

Decided: the double lookup is filed as a follow-up, because it costs one extra query on a locked-out render and changes nothing a player sees. Instead of: reopening 111.
