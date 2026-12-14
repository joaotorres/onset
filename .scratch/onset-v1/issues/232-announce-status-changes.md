# 232: Announce game status changes to screen readers

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Announce game status changes to screen readers: the role=status panels are swapped in by Turbo replace so they are not announced; use one persistent live region per screen outside broadcast targets, keep countdown digits out of it, and route the Copy link feedback there (.scratch/onset-v1/reviews/a11y-20261214.md §4)

From the accessibility audit a11y-20261214 (WCAG 4.1.3, Level AA). A live region inserted already holding its text is not announced, so the player screen's claim, found, wrong and No Set panels are silent. The big screen band has no live region (lower priority). The countdown rewrites its digits every animation frame, which must stay out of the announced text.

## Comments
