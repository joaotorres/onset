# 125: Records give the ended big screen's gaps as built

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 123. SPEC §8 Big screen (Fit and Ended) and docs/design-system.md say the ended screen's spacing as built: the gaps above the podium and above Play again are 40px and 44px, not 48px and 56px, whenever the play area is under 90rem wide, which includes every 1920x1080 window (its play area is 1384px), and SPEC's "at 1920x1080 every size is as built" and the design system's 1920 height arithmetic (it assumes 48px and 56px) are corrected to match. Check every other place the two files give these gaps.

## Comments
