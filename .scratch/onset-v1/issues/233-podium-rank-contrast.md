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

Decided: the design entry (DESIGN v26) retires the v6 rule "the rank stays white on the player's color in both themes, as meaning fills keep white text" and puts the podium rank on a `gray-950` chip with white text (20.13:1), the same in both themes, the bar staying the player's color at 85% (Shared: Rules added in v26; Shared: Themes (v6), Podium rank chip; Screens > Big screen), committed without asking, because this ticket's Request and the brief asked to change that rule and the design pass drew it so. Instead of: asking before changing the v6 rule.
