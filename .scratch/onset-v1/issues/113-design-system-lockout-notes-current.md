# 113: Design system lockout notes current

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Claiming a SET
Model:
Effort:
Changelog: Behind the scenes: the design system's lockout notes now match the 3 s and 15 s rule.

## Request

Deferred from 106. Behind the scenes: the design system's note on the dark Locked out boards (`-wrong`, `-timeup`, `docs/design-system.md`, Open questions) still says they draw a 5-second ring and that lockout is 15 s since ticket 20; say that lockout is 3 s when the claim cost a point and 15 s otherwise (ticket 106), and that the boards are redrawn in the next brief that touches lockout. Also add the missing design-system version entry for ticket 111's change to the locked-out line ("−1" only when a point was lost), whose edit went in with no entry.

## Spec references

No spec change. SPEC.md, 2. Game Rules > Round flow (Wrong Set) already states the 3 s and 15 s lockout and SPEC.md, 8. Player screen, state 6 Locked out already states "−1" only when `penalized`. The edit makes `docs/design-system.md` agree with them.

## Scope

Only `docs/design-system.md`, no code, no boards:

- `## Open questions`, the bullet that starts "The dark Locked out boards (`-wrong`, `-timeup`)": rewrite it so it says the dark boards still draw the 5-second ring, that the lockout is 3 s when the claim cost a point and 15 s otherwise (ticket 106; it was 15 s for everyone from ticket 20 to 106), that the v6 light boards draw 15 s (12 s left), the length of a claim that cost no point, and that all the Locked out boards, dark and light, are redrawn in the next brief that touches lockout, with the ring at the right length and "−1" only when a point was lost (SPEC §8 Player screen, state 6). Keep it one bullet, in the file's own style
- `## Changelog`: add one entry above the newest, under version 11 (the title keeps `version 11`; v10 has precedent for several records-only entries under one version), dated 2026-12-02, in the style of the v10 "records corrected" entries: "ticket 111, the records corrected to the build, nothing new designed: the locked-out `_status_panel` variant reads "Wrong! −1" or "Time's up! −1" with the "−1" only when a point was lost (Components > players/controller/_status_panel)". And a second entry for the corrected Open questions note (ticket 113: the lockout lengths 3 s and 15 s, the boards' redraw), so that change is recorded too
- Check the rest of `docs/design-system.md` for any other line that gives a lockout length or the ring's seconds (searched at triage: only the Open questions bullet and the v4 changelog entry mention a lockout ring, and neither names a length) and make any that turns up agree with SPEC §2

Must not touch: `SPEC.md`, code, specs, the design canvas or its boards, `docs/design-handoff.md`, the version in the file's title.

## Acceptance criteria

- The Open questions bullet on the dark Locked out boards names the lockout as 3 s when the claim cost a point and 15 s otherwise, cites ticket 106, no longer says "15 s since ticket 20" as the current length, and says the boards are redrawn in the next brief that touches lockout
- The `## Changelog` has an entry for ticket 111 (the "−1" only when a point was lost) and the note's correction is recorded, both under version 11, newest first
- The title still reads `version 11`
- `grep -n "15 s since ticket 20" docs/design-system.md` finds nothing
- No file other than `docs/design-system.md` (and the ticket and loop log) changes

## Verification

`bin/test-all && bundle exec standardrb`

No test to write first: a records-only edit. Check the acceptance criteria by reading the file.

## Out of scope

- Redrawing the Locked out boards, or any board
- Changing the lockout rule, the panel's wording or `SPEC.md`
- Bumping the design-system version or touching `docs/design-handoff.md`

## Comments

Decided: no spec change, because SPEC §2 and §8 state 6 already carry the 3 s and 15 s rule and the "−1" rule (tickets 106 and 111), and this only brings the design system's records to them. Instead of: a spec edit.

Decided: Kind stays behavioural, "Behind the scenes", because a records-only edit adds no token, component, state or layout. Instead of: a design pass.

Decided: the new changelog entries go under version 11 with no bump, dated 2026-12-02, because nothing was designed, as the v10 records-only entries did, and 108's v11 is the current version. Instead of: a v12 for a notes correction.

Decided: the note says all the Locked out boards, light too, are redrawn in the next brief touching lockout, because the light boards draw a 15 s ring with "−1", a pair that no claim now produces (3 s comes with "−1", 15 s without). Instead of: naming only the dark boards.

Decided: Priority low, because it corrects a stale note no user sees. Instead of: normal.

Decided: Feature `Claiming a SET`, the feature of 106 and 111 it follows. Instead of: a new feature name.
