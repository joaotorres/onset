# 97: SPEC Fit names the big screen pill steps as built

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Page layout
Model:
Effort:
Changelog: Behind the scenes: the spec and design system give the big screen's waiting pill sizes at the window heights the build uses.

## Request

Deferred from 73. Behind the scenes: SPEC §8 Big screen, Fit says the 44px pill with 24px text runs "from 820px to 919px" for 7 or 8 players; the build runs it from 820px to 1009px (`app/views/games/_board.html.erb:27`, the `h-under-1010` step), as this ticket's Decided line on the moved steps chose. Correct SPEC Fit to "from 820px to 1009px", and check the rest of the Fit bullet and DESIGN v10's Waiting pills against the steps as built (820, 1010, 900 and 768px, and the up-to-6 rooms' 6px row gap under 800px).

## Spec references

Edited by this triage, to match the build (ticket 73's Decided line on the moved steps):

- SPEC.md, 8. Big screen (`/games/:code`), the Fit bullet: the 44px pill for 7 or 8 players runs from 820px to 1009px tall
- docs/design-system.md v10, `## Screens` > `### Big screen (tickets 21, 40, 47, 48, 73)`, Waiting pills: the up-to-6 pill's steps and the 1440×900 row; `## Open questions` (the 1366×768 answer, as built); `## Changelog`

## Scope

Records only, edited in this triage: SPEC.md and docs/design-system.md. No code, no tests.

- SPEC Fit: "from 820px to 919px" becomes "from 820px to 1009px". The rest of the bullet checked against the build and left as it is: the cap (half the row under 1080px tall, a third from 1080px), the small pill under 820px (20px text, 14px dots), the 1280×800 hero sizes (80px code, 24px and 20px hero text, 24px pills with 16px dots for up to 6, 80px Start game), the 160px QR floor
- DESIGN Waiting pills: rooms of up to 6 keep the built pill 48px tall with 12px gaps under 900px, 44px under 768px, rows 6px apart under 800px (was "48px tall under 820px, 44px under 740px, 12px gaps"); the 1440×900 row's 44px pill runs from 820px to 1009px tall (was "the built under-740 pill"). The per-window table's hero, gap and Start game figures checked against the build and unchanged. One v10 changelog entry, no version bump, as tickets 82 and 91
- Must not touch: any file under `app/`, GLOSSARY.md (it names no pill step), the canvas boards

## Acceptance criteria

- SPEC §8 Big screen, Fit says the 44px pill with 24px text runs from 820px to 1009px tall, and names no 919px
- docs/design-system.md names no under-740 step, gives the up-to-6 pill's steps at 900, 768 and 800px, and its Changelog has the ticket 97 entry under v10

## Verification

`grep -c "from 820px to 1009px the 44px pill" SPEC.md && ! grep -q "919px" SPEC.md && ! grep -q "under 740px\|under-740" docs/design-system.md && grep -c "rows 6px apart under 800px" docs/design-system.md && grep -c "ticket 97, the records corrected" docs/design-system.md`

Tests to write first: none, records only. Passed in this triage.

## Out of scope

- Any change to the steps themselves or the pills' sizes
- The height-step comment in the Tailwind stylesheet, which lists the play area's steps and the small pill's but not the up-to-6 rooms' 800px row gap: code, and incomplete rather than wrong
- Redrawing any canvas board, or a DESIGN version bump

## Comments

Decided: the ticket closes in triage as `done`, as tickets 58, 66, 82 and 91 did, because every change is a records edit and a build session would spend itself on two lines of prose. Instead of: a ready-for-agent brief.

Decided: the rest of the Fit bullet stays as it reads, because each figure it names (the cap, the small pill under 820px, the 1280×800 hero sizes, the QR floor) matches the board partial and the start button, and the hero's 1010, 900 and 768px steps are the code's choice under "the code choosing the sizes". Instead of: writing every height step into SPEC.

Decided: DESIGN's Open questions answer on 1366×768 gets "built as a 6px row gap under 800px tall (ticket 73)" after the design tool's 8px suggestion, and the every-height answer stays as history, because only the first names a figure the build did not take. Instead of: leaving the 8px suggestion unanswered by the build.

Decided: the Tailwind stylesheet's height-step comment is left alone, because it is code, not a record, and leaves the up-to-6 rooms' 800px row gap out rather than stating anything wrong. Instead of: editing it here, which would make a records ticket a code change.

Decided: Priority low, Feature "Page layout" (73's, the parent), Model and Security empty, because no user notices a records fix. Instead of: normal.

Decided: no conflict with the spec changes since deploy-20261125-1633 or open tickets, because 88 and 89 edit SPEC §7 only, 91 the glossary and a scoreboard line, and 73's own triage wrote the Fit bullet this corrects; of the open tickets only 48 touches the waiting pills, adding the remove control Fit already keeps in full. Instead of: blocking on 48.
