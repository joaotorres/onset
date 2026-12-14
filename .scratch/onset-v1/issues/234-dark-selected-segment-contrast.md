# 234: Dark theme selected segment needs a 3:1 state indicator

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Dark theme selected segment (settings theme and card colours, landing bot level and mode) is 1.95:1 against its track; give the selected state a 3:1 indicator (.scratch/onset-v1/reviews/a11y-20261214.md §6)

From the accessibility audit a11y-20261214 (WCAG 1.4.11, Level AA). gray-700 on a gray-950 track is 1.95:1, on gray-900 1.72:1; the radios are sr-only, so the fill is the only indicator. Light theme and "First to 5" pass. The audit's §6 lists the files and two candidate fixes.

## Comments

Decided: the design brief leaves `SettingsMenu`, `me-settings-theme`, `lvl-landing-*`, the `s-*` menu boards and the exploring `tap-sheet-*` sheets as they are and asks for new boards `seg-menu-p-dark` and `seg-landing-d-dark`, which win for the selected segment and its pressed step. Only the selected fill changes, and the code is the truth for everything else. Instead of: redrawing or editing those boards, which would mean asking first about the exploring tap sheets.
