# 143: Settings menu theme options get side space

Status: deployed
Kind: visual
Blocked by:
Priority: low
Feature: Themes
Model:
Effort:
Changelog: The settings menu's Theme and Card colors options now size to their labels, so "Match device" has room on each side.

## Request

In the settings menu's Theme choice, the "Match device" option's label nearly touches the edges of its selected highlight: give the theme options breathing space on the sides.

Seen on the big screen in dark theme (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.14.00.png`): "Match device" fills its segment almost edge to edge, while Light and Dark have room to spare. DESIGN Components > Settings menu gives the Theme control three 56px-tall segments in a 304px menu, with no side padding for the labels.

## Spec references

No spec change: SPEC `## 8. Settings menu` already covers the menu, its two options and their radios, and leaves how it looks to the design pass. The look is DESIGN v17: Components > Settings menu (the "Segment widths (v17, ticket 143)" and "Width (v17)" bullets) and Shared: Rules added in v17 (the settings menu bullet).

## Scope

The settings menu in the `layouts/_settings` partial, which every page, the big screen and the player screen render, and nothing else:

- Both segmented controls in the menu, Theme (three segments) and Card colors (two), lay their segments out as `auto` grid columns (`grid-template-columns: repeat(N, auto)`) instead of equal columns. Each segment (the radio's `label`, which is also the selected highlight) gets 12px side padding and keeps its label on one line, so every segment is at least its label plus 12px a side and the rest of the track is shared equally
- The menu keeps `width: 304px` and narrows on viewports under 336px (288px at 320px). The built menu already carries the `max-w-[calc(100vw-2rem)]` cap that DESIGN's `max-width: 100%` describes: keep it, and add a class only if the menu, measured, still overflows
- Unchanged: the segments' 56px height, icons, chips, type, colors, radii, the track's 4px padding and gap, the menu's padding, gaps, border, shadow and placement, the radios, the settings Stimulus controller and everything SPEC §8 Settings menu says it does

Must not touch the landing's Game mode toggle (Standard / First to 5), which looks like the Theme control but has room to spare in its card and is not part of this request.

## Acceptance criteria

- At 1280×860, on the landing in both themes, with the menu open: the menu is 304px wide, and in every Theme and Card colors segment the label text sits at least 12px inside the segment's left and right edges, on one line
- "Match device" has at least 12px of highlight on each side when it is the selected Theme option; Match device's segment is wider than Light's and Dark's, and Color-blind's wider than Classic's
- Each control's segments together with the gaps fill its track exactly: no segment overflows the track and no gap is left at its end
- At 320×640, with the menu open: the menu is 288px wide, fits inside the viewport, and every label still sits at least 12px inside its segment on one line
- At 375×667 the menu stays 304px wide
- The menu's height (278px), segment heights (56px), icons, chips and colors are as before; picking, keyboard arrows between radios, focus outlines and closing work as before (the existing `spec/system/settings_menu/` specs pass unchanged)

## Verification

`bin/test-all && bundle exec standardrb`

Write first: a system spec in `spec/system/settings_menu/` (including the "settings menu" and "resizable window" shared contexts) that opens the menu at 1280×860 and at 320×640 and, for each segment, compares the label's text box (a DOM `Range` around its text node, `getBoundingClientRect`) with the segment's box: left and right insets at least 12px, a single line (text box height one line), and the menu's own width 304 and 288. Assert Match device's segment is wider than Light's. It fails today on the 12px inset for Match device at both sizes (about 3px a side in an equal 85px or 84px column).

## Out of scope

- The landing's Game mode toggle and any other segmented control outside the settings menu
- A wider menu, new options in the menu, or any change to its height, icons, chips, colors or placement
- Any change to how picking, the cookies or `POST /display_preferences` behave

## Comments

Decided: Kind visual with the full design pass, not a small visual fix, because three equal segments in the 304px menu leave about 85px each, so side space means either a wider menu or segments sized to their labels, a layout choice the design pass should make. Instead of: a small visual fix entry from /request.

Decided: briefed in 20261209-129-143-144-145 as a change to the `SettingsMenu` component board in place, not redrawn from the code first, because the built menu matches DESIGN v16 (304px, three equal segments) and every board importing the component follows the change. Instead of: a new menu board beside the component.

Decided: design entry v17 changes Components > Settings menu as the request and the brief asked: both segmented controls (Theme and Card colors) lay their segments out as `auto` columns with 12px side padding, so Match device gets about 19px a side at 304px and Classic and Color-blind are about 120px and 138px instead of equal halves, and the menu takes `max-width: 100%` so it narrows under its viewport cap below 336px, because the request asks for side space and the brief asked the Card colors control to stay consistent with Theme. Instead of: a wider menu, the other layout the brief offered.

Decided: no spec change, because SPEC `## 8. Settings menu` decides the menu's options and behaviour and leaves its look to the design pass, which v17 settled. Instead of: writing segment widths into the spec.

Decided: the fix covers both segmented controls in the settings menu and not the landing's Game mode toggle, because the menu's two controls share the equal-columns flaw and DESIGN v17 changes both, while the toggle's two labels have room to spare in the actions card. Instead of: changing every segmented control in the app.

Decided: the 320px narrowing needs no new class, because the built menu already carries `max-w-[calc(100vw-2rem)]`, which gives the 288px DESIGN v17 asks for; the build adds one only if a measurement shows overflow. Instead of: adding `max-width: 100%` beside the cap.

Decided: the 320px and 375px checks emulate the viewport through CDP (Emulation.setDeviceMetricsOverride), because headless Chrome's window is never under 500px wide, so `resize` cannot reach 320. Instead of: the "resizable window" resize helper alone.

Decided: Priority low and Feature Themes, because the request is polish on the settings menu, whose built tickets carry Themes. Instead of: normal priority, or a new Settings menu feature.
