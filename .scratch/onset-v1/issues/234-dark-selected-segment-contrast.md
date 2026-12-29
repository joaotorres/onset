# 234: Dark theme selected segment needs a 3:1 state indicator

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: In the dark theme, the selected option in the game mode, bot, theme and card colors choosers is lighter, so it stands out from the others.

## Request

Dark theme selected segment (settings theme and card colours, landing bot level and mode) is 1.95:1 against its track; give the selected state a 3:1 indicator (.scratch/onset-v1/reviews/a11y-20261214.md §6)

From the accessibility audit a11y-20261214 (WCAG 1.4.11, Level AA). gray-700 on a gray-950 track is 1.95:1, on gray-900 1.72:1; the radios are sr-only, so the fill is the only indicator. Light theme and "First to 5" pass. The audit's §6 lists the files and two candidate fixes.

## Spec references

- Shared: 10. Cards and visual system > Visual system, the new bullet "A selected segment's fill at least 3:1 against its track ... its label stays at least 4.5:1 on the fill" and the History line for ticket 234
- 8. Landing (`/`) and 8. Settings menu, unchanged: what the controls do
- DESIGN (`docs/design-system.md`, v26): Shared: Rules added in v26 (the dark selected segment); Shared: Themes (v6), the "Segmented control, selected" row; Components > Landing mode toggle, A bot choice, Settings menu, Pressed look (Selected segment); boards `seg-menu-p-dark` and `seg-landing-d-dark`

## Scope

- `app/views/lobbies/new.html.erb`, the mode toggle's Standard label and the A bot choice's labels: `has-checked:bg-gray-700` becomes `has-checked:bg-gray-500`. Everything else on those labels stays: white selected text, `light:has-checked:bg-gray-800`, the unselected `gray-400` / `light:text-gray-600` text, the focus ring, `unselected_pressed`, `has-checked:pressed:bg-gray-600` and `light:has-checked:pressed:bg-gray-700`. First to 5 keeps `violet-600`
- `app/views/layouts/_settings.html.erb`, the Theme and Card colors labels: `has-checked:bg-gray-700` becomes `has-checked:bg-gray-500`; `segment_pressed` stays as it is (dark selected pressed `gray-600`, unselected pressed `gray-800`, light `gray-700` and `gray-200`)
- The view comments that name the selected fill or the pressed step "one step past its fill" are brought in line with DESIGN v26 (dark selected `gray-500`, pressed held at `gray-600`)
- Specs: the new examples below
- Must not touch: the tracks (`gray-950` / `gray-900`, the `gray-700` border), the light theme's values, the segment sizes and layout (DESIGN v17 widths), the Card colors chips (ticket 235 changes their Color-blind marks), any other `gray-700` in the app (gray buttons' hover, borders, the empty tray slot)

## Acceptance criteria

- In the dark theme, the selected segment's computed `background-color` is `gray-500` (as the theme helpers' `color("gray-500")` computes it) and its `color` white, for: the landing's Standard (when checked), each A bot choice segment when checked (No bot by default, then Medium after a click), the settings menu's checked Theme segment and its checked Card colors segment
- That holds on the desktop landing (1280×800, `gray-950` track) and the phone landing (375×667, `gray-900` track)
- In the light theme the same segments stay `gray-800` with white text
- Pressed, the dark selected segment is still `gray-600` and an unselected one `gray-800`; the existing `spec/system/tap_feedback/pressed_*` specs stay green unchanged
- First to 5, checked, is still `violet-600` in both themes
- No file under `app/views` contains `has-checked:bg-gray-700`

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- A system spec, `spec/system/dark_contrast/selected_segment_spec.rb` (under 8 s), including the "dark contrast" and "settings menu" shared contexts: with a dark device, at 1280×800 and at 375×667 read `getComputedStyle` of the checked Standard label and the checked A bot label, click Medium and read it again; open the settings menu and read the checked Theme and Card colors labels; compare with `color("gray-500")` and white. With the `theme` cookie set to `light` and the page reloaded, the same labels read `color("gray-800")`. One example asserts no view under `app/views` contains `has-checked:bg-gray-700`

## Out of scope

- A border or check mark on the selected segment: the design pass chose the lighter fill (DESIGN v26)
- Changing the pressed step, the unselected look, the track or its border, or the light theme
- Redrawing `SettingsMenu`, `me-settings-theme`, `lvl-landing-*`, the `s-*` menu boards or the `tap-sheet-*` sheets: the `seg-*` boards win for the selected segment
- Other findings of the same audit: 233 (podium rank) and 235 (Color-blind palette) are their own tickets

## Comments

Decided: the design brief leaves `SettingsMenu`, `me-settings-theme`, `lvl-landing-*`, the `s-*` menu boards and the exploring `tap-sheet-*` sheets as they are and asks for new boards `seg-menu-p-dark` and `seg-landing-d-dark`, which win for the selected segment and its pressed step. Only the selected fill changes, and the code is the truth for everything else. Instead of: redrawing or editing those boards, which would mean asking first about the exploring tap sheets.

Decided: the design entry (DESIGN v26) changes the dark selected segment from `gray-700` to `gray-500` (4.16:1 on `gray-950`, 3.67:1 on `gray-900`, white label 4.83:1) and its pressed step to `gray-500` held at `gray-600` (was `gray-700` to `gray-600`), in the Themes table, the landing mode toggle, the A bot choice, the settings menu and the Pressed look (Shared: Rules added in v26), light unchanged, committed without asking, because this ticket's Request and the brief asked for the dark selected segment and its pressed step and the design pass drew them so; the tap sheets' 219 screens are deployed and take the new fill with this build, as the Request asks for every segmented control. Instead of: asking before changing the v25 pressed look.

Decided: a SPEC bullet under Shared: 10. Cards and visual system > Visual system, "A selected segment's fill at least 3:1 against its track ... its label stays at least 4.5:1 on the fill", with a History line, because the build meets a contrast rule like the field border's, and stating it keeps a later restyle from undoing it; the shade stays the design system's. Instead of: no spec change, leaving the 3:1 to the design system alone.

Decided: the scope is the four segmented controls' selected fill (landing mode toggle, A bot choice, settings Theme, settings Card colors), because a search of `app/views` for `has-checked:` fills finds `has-checked:bg-gray-700` on exactly those four labels and no other segmented control; the pressed step (`gray-600`) already matches v26. Instead of: a sweep of every `gray-700` in the app.

Decided: Priority normal, because the owner filed the audit's findings and the choice is still told by the label turning white, so it is weak but not lost. Instead of: high.

Decided: Feature "Accessibility", shared with 229 to 233 and 236 to 238 from the same audit. Instead of: "Themes".

Deferred (park): Give the segmented controls one home for their segment label look: the selected fill, label colors, focus and pressed classes shared by the landing's Standard and A bot segments (`app/views/lobbies/new.html.erb`) and the settings menu's Theme and Card colors segments (`app/views/layouts/_settings.html.erb`) written once (a component class in `app/assets/tailwind/application.css` or one local string per file), each control keeping its own height and text size, with no change to how any of them looks. Parked in docs/tidy-backlog.md.
