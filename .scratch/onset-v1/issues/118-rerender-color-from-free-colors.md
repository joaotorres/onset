# 118: Join re-render finds the next free color from Game#free_colors

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: Waiting room
Model:
Effort:
Changelog: Behind the scenes: the join page's color re-render after a clash now picks from the room's free colors only.

## Request

Deferred from 90. Behind the scenes: `PlayersController#color_for_rerender` still walks `Player::PRESET_COLORS` (`rotate(index + 1).find`) to find the next free color after a clash, which this ticket's criterion "No code in `app/` or `spec/support/` outside `Game#free_colors` subtracts the room's colors from `Player::PRESET_COLORS` or searches the presets for a free one" rules out. Find the next free color from `@game.free_colors` instead (the first free one after the posted color in preset order, wrapping to the first free one), so `Game#free_colors` is the only place that reads the presets for a free color, and check every other place that rotates or filters `Player::PRESET_COLORS` (`app/` and `spec/support/`). No behaviour change: the join page's re-render keeps its current rules.

## Spec references

No spec change: the rule is already in SPEC.md, 8. Join page ("after a clash, the next free color after it, wrapping; any other re-render keeps a free choice") and Shared: 4. Data Model > `Player` (eight presets, each unique in a room). Ticket 90's criterion that only `Game#free_colors` searches the presets for a free one is the rule this finishes.

## Scope

Behind the scenes, `app/controllers/players_controller.rb` only, plus a spec if one is missing. Search done: the only place in `app/` or `spec/support/` that rotates, subtracts or filters `Player::PRESET_COLORS` for a free color is `PlayersController#color_for_rerender` (line 79). The other readers are not the flaw: `Game#free_colors` (the one home), `Game#add_bot!` and `spec/support/create_player.rb` (both call `free_colors.first`), `players/new.html.erb` (draws all 8 swatches, finds nothing free), `spec/support/presets.rb` (an accessor), and the other specs read the presets as data.

- In `color_for_rerender`, keep the first two lines of behaviour (a free posted color is kept; a posted color that is not a preset falls back to `first_free_color`).
- Replace the rotate-and-find with a search of `@free_colors` (already in preset order): the first free color whose preset position is after the posted color's, else `first_free_color` (the wrap). The presets are read only for the posted color's position, never to pick a free one.
- Full room (`@free_colors` empty) still gives nil, as today.
- Touch no view, no model, no other controller method.

## Acceptance criteria

- After a clash, the re-rendered join page selects the first free color after the posted one in preset order, wrapping to the first free color, exactly as before.
- A free posted color is kept; a posted value that is not a preset selects the first free color.
- No code in `app/` or `spec/support/` outside `Game#free_colors` subtracts the room's colors from `Player::PRESET_COLORS`, rotates it or searches it for a free color.
- `bin/test-all` is green with no spec file over the 8 s limit.

## Verification

`bin/test-all && bundle exec standardrb`. The existing request specs in `spec/requests/players/create_spec.rb` ("selects the next free color after a clash, wrapping past the last" and the lost-race "selects the next free color") are the proof and must stay green. Write first, only if missing, a request spec for a clash in the middle of the order (posted color 2 taken, color 3 also taken, so color 4 is selected) and show it passes before and after: this is a refactor. Before running, Grep `app/` and `spec/support/` for `PRESET_COLORS` (the model, `Game#free_colors`, the join view's swatches and `spec/support/presets.rb` only).

## Out of scope

- Any change to what the join page does, the preset list or its order.
- Moving the "next free after" logic into `Game`, or changing `Game#free_colors`.
- The swatch drawing in `players/new.html.erb`.

## Comments

Decided: the search stays in the controller and reads `Player::PRESET_COLORS` only for the posted color's position, because that is ordering, not picking a free color, and ticket 90 put the request-level derivations in `PlayersController`. Instead of: a new `Game#free_color_after` method.

Decided: Priority low, because it is a code tidy-up with no user-visible change. Instead of: normal.

Decided: Feature Waiting room, because the code is the join page's re-render. Instead of: AI opponent, the feature of the ticket it was deferred from.
