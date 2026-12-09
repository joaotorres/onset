# 143: Settings menu theme options get side space

Status: needs-triage
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

In the settings menu's Theme choice, the "Match device" option's label nearly touches the edges of its selected highlight: give the theme options breathing space on the sides.

Seen on the big screen in dark theme (screenshot `/Users/joaotorres/Screenshots/Screenshot 2026-12-09 at 18.14.00.png`): "Match device" fills its segment almost edge to edge, while Light and Dark have room to spare. DESIGN Components > Settings menu gives the Theme control three 56px-tall segments in a 304px menu, with no side padding for the labels.

## Comments

Decided: Kind visual with the full design pass, not a small visual fix, because three equal segments in the 304px menu leave about 85px each, so side space means either a wider menu or segments sized to their labels, a layout choice the design pass should make. Instead of: a small visual fix entry from /request.

Decided: briefed in 20261209-129-143-144-145 as a change to the `SettingsMenu` component board in place, not redrawn from the code first, because the built menu matches DESIGN v16 (304px, three equal segments) and every board importing the component follows the change. Instead of: a new menu board beside the component.

Decided: design entry v17 changes Components > Settings menu as the request and the brief asked: both segmented controls (Theme and Card colors) lay their segments out as `auto` columns with 12px side padding, so Match device gets about 19px a side at 304px and Classic and Color-blind are about 120px and 138px instead of equal halves, and the menu takes `max-width: 100%` so it narrows under its viewport cap below 336px, because the request asks for side space and the brief asked the Card colors control to stay consistent with Theme. Instead of: a wider menu, the other layout the brief offered.
