# 225: Tap feedback records match what was built

Status: wontfix
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 220. Bring the tap feedback records in line with what 220 and 221 built: DESIGN v25's Pending look "Pressed only" list (`docs/design-system.md:413`) gives the settings button's light pressed fill as `gray-200`, while the bordered settings button's entry (line 889) and 220's Decided line give `gray-100`, so say which button takes which; SPEC Tap feedback's "Not pending" bullet (`SPEC.md:673`) leaves out Show QR, the QR sheet's Done and the settings button, which DESIGN v25 and 221 list as pressed only; GLOSSARY's Pending look says it lasts until the request answers, and its Pressed look leaves out that a disabled control has none, both narrower than SPEC Tap feedback (`SPEC.md:671-672`), which also ends the pending look at the next page, a redraw or a failure.

## Comments

Closed 2026-12-14: merged into 228.
