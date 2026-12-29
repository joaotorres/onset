# 244: New cards outline differs from the claimed set

Status: deployed
Kind: visual
Blocked by:
Priority: normal
Feature: Claiming a SET
Model:
Effort:
Changelog: New cards dealt to the board, after a found Set or a No Set, are outlined in cyan, no longer the green of a found Set.

## Request

When a set is claimed, the outline of the selected cards is green, which is the same of the new cards which appear. Change the outline of the new cards to make it different from the successfully claimed set.

## Spec references

- SPEC 11. Selection submission UX (decision) > The result on the board, Arrival outline
- SPEC `## Shared: 10. Cards and visual system` > Component (the arrival outline in a color of its own), Visual system (`animate-arrive`; the meaning table's arrival line)
- SPEC 8. Big screen (`/games/:code`) > Playing, and 8. Player screen (`/games/:code/controller`) > Board
- DESIGN v28: Shared: Rules added in v28 (the arrival outline bullet and its ratio table); Shared: Tokens, `--animate-arrive` row; Shared: Themes (v6), Arrive outline row; Shared: Rules added in v2 (Arrive ring) and v19 (the green border against the outline); Components > Claim border (Arrival outline, Green border against the arrival outline); Screens > Player screen, during play (Arrival outline). Boards `arrive-p8-dark`, `arrive-big-light`

## Scope

1. **Tokens** (`app/assets/tailwind/application.css`, the `@theme` block beside `--color-muted`): two colors, `--color-arrive: #67E8F9` (dark) and `--color-arrive-light: #155E75` (light), as hex, since Tailwind v4's own cyan differs
2. **Keyframes** (`@keyframes arrive`): the fallback `var(--color-green-400)` becomes `var(--color-arrive)`, and the comment above it names the new colors. Hold, fade, `--animate-arrive`'s 3s and `--arrive-extent` unchanged
3. **Big screen** (`app/views/games/_board.html.erb`, the `data-board-card` wrapper of a just-dealt card): `outline-green-400` becomes `outline-arrive`, `light:outline-green-600` `light:outline-arrive-light`, `light:[--arrive-outline:var(--color-green-600)]` `light:[--arrive-outline:var(--color-arrive-light)]`. `outline-4 outline-offset-4`, `[--arrive-extent:8px]` and the small-window rule in `application.css` (3px, offset 0) stay
4. **Player screen** (`app/views/players/controller/_board_strip.html.erb`, the `arrive` lambda that all three card renders use): the same three swaps; `outline-3` and `[--arrive-extent:3px]` stay
5. A search for the arrival outline's green found only these sites (the two boards' classes and the keyframes' fallback); every layout, theme and card palette, and both deals (a found Set's and a No Set draw's, both through `Game#last_dealt`), draw from them, so the new color covers them all
6. Does not touch: the claim borders (yellow, green, red) and their `--claim-*` variables, the found Set panel and band, the card edge, focus outlines, `Game#last_dealt` and `ClearLastDealtJob`, the animation's start (ticket 191's `last_dealt_at` delay), reduced motion

## Acceptance criteria

1. A just-dealt card's outline, held at the animation's start, computes to `#67E8F9` in the dark theme and `#155E75` in the light theme, on the player screen board and on the big screen board
2. It is the same after a found Set's deal and after a No Set draw
3. The outline's width, offset, 1.5s hold and fade by 3s are as before: 4px at a 4px offset on the big screen from 1280×720 up, 3px at offset 0 on small windows and on every player screen layout
4. The claim borders keep their colors: a card both just dealt and picked shows the cyan outline against the card, the page gap, then the yellow border, as before
5. No `green-400` or `green-600` remains in the arrival outline's classes or keyframes

## Verification

`bin/test-all && bundle exec standardrb`

Write first: change `spec/system/player_screen_theme/light_play_spec.rb`'s outline check from `mix("green-600", 100)` to `mix("arrive-light", 100)` (criterion 1, light, player screen); add one new system spec file, beside the `spec/system/pick_ring/arrival_*_spec.rb` files, that pauses the arrive animation at 0 and checks the outline color on the dark player screen and the light big screen at 1280×800 (criterion 1), using the `mix` and `style` helpers in `spec/support/system/theme.rb`. Keep each file under 8 s.

## Out of scope

- The outline's form, width, offset or timing, or a new animation
- Recoloring the green found-Set border or any other meaning color
- A new outline for a card under reduced motion, or anything a screen reader reads for a new card
- Redrawing any built board on the canvas

## Comments

Decided: Kind stays visual, through the full design pass, because the outline needs a color DESIGN does not have, with a shade per theme, and the green was DESIGN's own choice (v19, the green border and the arrival outline told apart by form and time), so the built screen is not out of line with DESIGN. Instead of: behavioural, or a small visual fix.

Decided: only the arrival outline's color changes; its 3px form against the card, its 1.5s hold and 3s fade, and the found Set's green border stay, because the request asks for the new cards' outline to differ from the claimed set's and the shared green is what makes them alike (SPEC §11, The result on the board, Arrival outline). Instead of: also changing the outline's form or timing, or recoloring the found border (green means correct, SPEC §10 meaning table).

Decided: the outline's color is none of the claim borders' yellow, green or red nor any other color SPEC §10's meaning table gives a meaning, holds at least 3:1 against the page in both themes, and its shade is the design pass's, because each color means one thing everywhere and the light `green-600` already held 3.15:1. Instead of: naming the color in triage.

Decided: the new color covers every arrival outline, on the big screen and every player screen layout, both themes and both card palettes, after a No Set draw as after a found Set, because both deals set `Game#last_dealt` and both screens draw the outline from it (`games/_board`, `players/controller/_board_strip`, the `arrive` keyframes in `application.css`), one color for one meaning. Instead of: the new color only after a found Set, green kept after a No Set draw.

Waits for the design pass: no DESIGN changelog entry after this ticket covers the arrival outline's color (checked through a2144b5, design-entry 241: v27, and 116f08e, design-entry 233, 234, 235: v26). Missing: the arrival outline's own color, a dark and a light shade, at 3:1 or more against the page and read apart from the yellow, green and red claim borders and the blue focus outline; the Tokens `--animate-arrive` row, the Themes arrive outline row, the v19 rule on the green border and outline, the Claim border component's outline lines, and the boards that draw the outline (`result-p-mine-light`, `result-l-other-light`, the reference sheet on `result-big-correct-light`).

Decided: brief 20261215-242-244 draws two new boards with the new outline color (player portrait dark with the reference sheet, big screen 1280×800 light) and leaves `result-p-mine-light`, `result-l-other-light` and `result-big-correct-light` as they are (ticket 185, built; changed since by 214's top row and 219's tap feedback), the new boards winning over them for the outline's color only, because what changed since sits in parts this ticket does not touch and the brief says the code is the truth for those parts. Instead of: redrawing the three result boards with the new color.

Design proposes: SPEC §8 Big screen, Playing still reads "Cards dealt by the last replace get a green outline that fades over 3s"; align it to the arrival outline of §10 `animate-arrive` and §11, The result on the board, Arrival outline, which this ticket gave a color of its own (cyan in DESIGN v28). The design pass drew the big screen in cyan, as §11 says.

Decided: DESIGN v28 makes the arrival outline cyan, `#67E8F9` dark and `#155E75` light, and retires the green outline in the Tokens `--animate-arrive` row, the Themes arrive outline row, the v2 card rule, the Claim border component's outline lines and v19's rule that the green border and the outline are told apart by form and time alone, because this ticket's Request and SPEC §11 Arrival outline ask for a color of its own, none of the meaning table's, at 3:1 on the page (13.9:1 and 6.96:1). Instead of: keeping `green-400` and `green-600`.

Decided: the Design proposes line is settled by SPEC §8 Big screen, Playing now reading "the arrival outline that fades over 3s (§10 `animate-arrive`), in its own color, not green (§11, The result on the board, Arrival outline)", because the big screen draws the same outline as the player screen and §11 already gives it its own color. Instead of: leaving §8 saying green.

Design pass done: DESIGN v28 (994953e, design-entry 242, 244), committed after this ticket was filed, covers the arrival outline's color in both themes on both boards; no Design conflicts or question. Gate 5: the SPEC changes since deploy-20261214-0046 and the open tickets' requests checked; 191 (the outline's start from `last_dealt_at`) edits the same wrappers and leaves the color to this ticket, no conflict.

Decided: two `@theme` colors, `--color-arrive` and `--color-arrive-light`, used by both boards' classes and the keyframes' fallback, because DESIGN v28 gives the shades as hex outside Tailwind's palette and one name keeps the three sites in step and gives the specs a seam (`mix("arrive-light", 100)`). Instead of: arbitrary hex values in each class.

Decided: no `Blocked by: 191`, because 191 changes when the outline starts and this ticket its color, on the same class lists; whichever builds second keeps the other's change. Instead of: waiting for 191.

Decided: Priority normal, Feature Claiming a SET, no Model, because it is the owner's request to recolor a mark of the result on the board (ticket 185's feature), a class and token change with nothing logic-dense. Instead of: low as polish, or a feature of its own.

Deferred (batch spec-helpers): Move `hold_at_start(selector)`, which pauses an element's animations at their start, from `spec/system/pick_ring/arrival_color_spec.rb` into `spec/support/system/` and call it from `spec/system/player_screen_theme/light_play_spec.rb`, which runs the same script inline on `[data-board] .animate-arrive`.
