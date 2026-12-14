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

Decided: the design entry (DESIGN v26) changes the dark selected segment from `gray-700` to `gray-500` (4.16:1 on `gray-950`, 3.67:1 on `gray-900`, white label 4.83:1) and its pressed step to `gray-500` held at `gray-600` (was `gray-700` to `gray-600`), in the Themes table, the landing mode toggle, the A bot choice, the settings menu and the Pressed look (Shared: Rules added in v26), light unchanged, committed without asking, because this ticket's Request and the brief asked for the dark selected segment and its pressed step and the design pass drew them so; the tap sheets' 219 screens are deployed and take the new fill with this build, as the Request asks for every segmented control. Instead of: asking before changing the v25 pressed look.
