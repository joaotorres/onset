# 203: Other players' waiting roster keeps its part gap; shared bot pill and row spec helpers

Status: wontfix
Kind: visual
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 198. Give the Waiting roster rows on other players' screens (not the host's) back their pre-v20 part gap, 8px in portrait and 7px in landscape (`gap-2 landscape:max-lg:gap-[7px]`, 10px on computer as now), since DESIGN v20 and v21 change the part gap on the host's own roster only and this build tightened every player's to 6px, which ticket 199 kept; and move the `pill(name)` and `row(name)` spec helpers, now copied in both `spec/requests/bot_level_spec.rb` and `spec/requests/bot_removal_spec.rb`, into one shared context under `spec/support/` (CLAUDE.md, Testing). From quick review 20261210-183841.

## Comments

Closed 2026-12-14: parked in docs/tidy-backlog.md.
