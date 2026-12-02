# 118: Join re-render finds the next free color from Game#free_colors

Status: needs-triage
Kind: behavioural
Blocked by:
Priority:
Feature:
Model:
Effort:
Changelog:

## Request

Deferred from 90. Behind the scenes: `PlayersController#color_for_rerender` still walks `Player::PRESET_COLORS` (`rotate(index + 1).find`) to find the next free color after a clash, which this ticket's criterion "No code in `app/` or `spec/support/` outside `Game#free_colors` subtracts the room's colors from `Player::PRESET_COLORS` or searches the presets for a free one" rules out. Find the next free color from `@game.free_colors` instead (the first free one after the posted color in preset order, wrapping to the first free one), so `Game#free_colors` is the only place that reads the presets for a free color, and check every other place that rotates or filters `Player::PRESET_COLORS` (`app/` and `spec/support/`). No behaviour change: the join page's re-render keeps its current rules.

## Comments
