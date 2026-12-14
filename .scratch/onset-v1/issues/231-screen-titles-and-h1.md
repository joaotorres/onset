# 231: Page titles and an h1 for the landing, join page, player screen and big screen

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Give the landing, join page, player screen and big screen their own page titles, and an h1 on the join page, player screen and big screen (.scratch/onset-v1/reviews/a11y-20261214.md §3)

From the accessibility audit a11y-20261214 (WCAG 2.4.2, 1.3.1, 2.4.6). The four screens all fall back to the layout's "Onset" title; the join page has no heading, the player screen has an h2 only while waiting, the big screen an h2 only when ended. The audit suggests an sr-only h1 where no visible text fits, and keeping the title outside the broadcast targets so it does not change on every update.

## Comments
