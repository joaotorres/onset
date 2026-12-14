# 233: Podium rank text contrast on light player colours

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Podium rank text fails contrast: white on light player colours is under 3:1 for 3 presets in dark and 5 in light (.scratch/onset-v1/reviews/a11y-20261214.md §5)

From the accessibility audit a11y-20261214 (WCAG 1.4.3, Level AA). The audit's §5 has the ratio for every preset in both themes. DESIGN v6 chose white text on meaning fills deliberately, so this goes through the design pass.

## Comments

Decided: the design brief leaves the built ended boards (`back-big-ended-*`, `d-big-ended`, `bot-big-ended-dark`, `small-big-ended-p-light`) as they are and asks for new podium boards `rank-big-ended-light` and `rank-small-ended-p-dark`, which win for the rank. Ticket 215's top-right settings button sits outside the podium, so the code is the truth for that part. Instead of: redrawing the ended boards from the code first.
