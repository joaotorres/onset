# 125: Records give the ended big screen's gaps as built

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Game lifecycle
Model:
Effort:
Changelog: Behind the scenes: the spec and the design system now say the ended big screen's gaps as built, 40px above the podium and 44px above Play again on a 1920x1080 window.

## Request

Deferred from 123. SPEC §8 Big screen (Fit and Ended) and docs/design-system.md say the ended screen's spacing as built: the gaps above the podium and above Play again are 40px and 44px, not 48px and 56px, whenever the play area is under 90rem wide, which includes every 1920x1080 window (its play area is 1384px), and SPEC's "at 1920x1080 every size is as built" and the design system's 1920 height arithmetic (it assumes 48px and 56px) are corrected to match. Check every other place the two files give these gaps.

## Spec references

Edited by this triage, to match the code (`app/views/games/_board.html.erb`, the ended branch: `mt-12 @max-[90rem]:mt-10 h-under-1080:mt-8 h-under-900:mt-4` above the podium, `mt-14 @max-[90rem]:mt-11 h-under-1080:mt-10 h-under-900:mt-5` above Play again; the generated CSS puts the container-query rule before the height steps, so the height steps win):

- SPEC.md, Shared: 8. Views & UX > 8. Big screen (`/games/:code`), Fit
- docs/design-system.md, Screens > Big screen, Ended, Fit with the link, and its Changelog

## Scope

Records only, edited in this triage: SPEC.md and docs/design-system.md. No code, no tests.

- SPEC Fit: "At 1920×1080 every size is as built" now names the two exceptions on the ended screen: the gap above the podium (40px) and above Play again (44px) wherever the play area is under 90rem wide, every 1920×1080 window included (1384px), 48px and 56px only at 90rem or wider; the height steps still shorten both under 1080px tall
- Design system, Ended Fit: the four built steps of both gaps stated (48/56, 40/44, 32/40 from 900 to 1079px tall, 16/20 under 900px tall), and the 1920×1080 arithmetic redone: 680px before the link (the first drawing's 700px assumed 48 and 56), 744px with it, 88px spare; the 32px rise of Play again is unchanged, since it is half of the link's 64px. Changelog entry under v15, no version bump, as ticket 97 did
- Searched every place the two files give these gaps: SPEC has no other figure for them (no 48px or 56px near the ended screen, §15 step 13 and the Game over standings say nothing of spacing); the design system's other windows (1280×720, 1280×800, 1366×768, 1440×900) already use the height steps' 16/20 and 32/40 and are unchanged, and the Open questions, the Back to the main screen link entry and its rise note (32px at 1920×1080) carry no gap figure that changes

Must not touch: the build (the gaps stay as ticket 123 made them), the boards on the canvas, the glossary (no term changes).

## Acceptance criteria

- SPEC Fit no longer says every size at 1920×1080 is as built without naming the ended gaps, and gives 40px and 44px for a play area under 90rem wide
- The design system's 1920×1080 Ended arithmetic reads 680px before the link and 744px with it, 88px spare, and states the gap steps as built
- No place in either file still gives 48px and 56px as the ended gaps at 1920×1080

## Verification

`grep -c "44px wherever the play area is under 90rem" SPEC.md; grep -c "744px, 88px spare" docs/design-system.md; grep -c "700px of 832px becomes 764px" docs/design-system.md`

Tests to write first: none, records only. Passed in this triage: the first two counts are 1, the third is 0.

## Out of scope

- Any code change, such as keeping 48px and 56px at 1920×1080 or tightening something else to make room
- Redrawing the 1920×1080 board on the canvas: the code is the truth for the gaps, and this file wins where a board differs
- A re-derivation of the other windows' arithmetic (1440×900 and below), which does not depend on these gaps' wide values

## Comments

Decided: the ticket closes in triage as `done`, as tickets 124, 122 and 97 did, because it is a records edit and a build session would spend itself on prose. Instead of: a ready-for-agent brief.

Decided: the records are corrected to the build, and the code is not changed, because 123's Decided line settled the gaps for the wrapped headline's fit and the request asks only for the records. Instead of: restoring 48px and 56px.

Decided: the design system is edited here with a changelog entry under v15 and no version bump, nothing new designed, because ticket 97 corrected it to the build the same way. Instead of: a design pass, or a v16.

Decided: no spec conflict with spec changes since deploy-20261203-2026 or open tickets, because the only other open ticket is 126, which touches the player Game over, not the big screen's gaps. Instead of: blocking on it.

Decided: Priority low, Feature "Game lifecycle" (123's), Model and Security empty, because no user notices a records fix. Instead of: normal.
