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
