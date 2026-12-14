# 222: The board cards' pressed ring and pending pulse

Status: deployed
Kind: visual
Blocked by: 221
Priority: normal
Feature: Tap feedback
Model:
Effort:
Changelog: Holding a card you can tap on your board draws a gray ring around it, and after tapping a card for SET! the ring pulses until your claim opens.

## Request

Split from 219. On the player screen, a board card a tap does something with shows the card pressed ring while the finger or mouse is down on it: on an idle board (the tap calls SET!) and during the player's own claim (the tap picks or unpicks). A tap on an idle card whose SET! request has been out 100 ms shows the ring pulsing until the answer or the redraw. The card face is never restyled.

## Spec references

- `SPEC.md` "## Shared: 8. Views & UX", **Tap feedback**, the Pressed bullet (the board's cards where a tap does something, the look on the wrapper) and the Pending bullet (a tap on an idle board's card, on its wrapper)
- `SPEC.md` "## Shared: 10. Cards and visual system" > "### Component" (the partial is never restyled) and "### Palette" (the pick borders on the wrapper)
- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", Idle and state 3, Claiming (mine)
- `docs/design-system.md` "## Shared: Rules added in v25", the card bullet and the reduced motion bullet; "## Components" > "### Card pressed ring", "### Pending look" (A card on an idle board), "### Claim border"; boards `tap-sheet-dark`, `tap-sheet-light`

## Scope

- `players/controller/_board_strip` and the CSS beside the claim border rules in `app/assets/tailwind/application.css`: on the idle board's card buttons (the claim form's submitters, `card-tap`) and the own-claim card buttons (`card-selection`), an overlay ring outside the card's wrapper in the pick border's place (inset −3px, radius 9 at the 54×76 wrapper, scaling with the wrapper as the claim border does), 3px wide, dark `gray-300`, light `gray-600`, shown while the pointer is down on an enabled card (220's `pressed:` state)
- During the player's own claim, the ring shows over a picked card's yellow border while the pointer is down, then the border alone again
- On an idle card that 221's module has marked `data-pending` (its SET! request out 100 ms): the ring shown, its opacity pulsing 1 to 0.35 and back, 1 s ease-in-out alternate; steady at 1 under `prefers-reduced-motion: reduce`. It ends as 221's look ends: the claim's redraw replaces the board, or the answer clears the mark
- 221 excluded the board's card buttons from the spinner and hidden label; keep them excluded: the face never goes transparent and no spinner shows on a card
- Never on a read-only card: the big screen's board, a card while someone else's claim runs, a found Set showing, a locked-out player's board, the game over screen
- Update the partial's leading comment (DESIGN v25)
- Must not touch: the `_card` partial, the pick, found and wrong borders, the arrival outline, the controls outside the board (220, 221), what a tap does

## Acceptance criteria

- At 375×667 and 1024×640, in dark and light, with the pointer held on an idle card the ring shows around its wrapper at the claim border's place, 3px, `gray-300` dark and `gray-600` light; on release it is gone; the card's SVG is unchanged throughout
- During the player's own claim, holding the pointer on a card shows the ring; on a picked card, over its yellow border
- With the SET! request from a card tap held 500 ms, the ring shows pulsing after 100 ms and is gone when the claim opens; under reduced motion it is steady
- A card on the big screen, during another player's claim and during a found Set shows no ring when held
- No card ever shows a spinner or a hidden face

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- New `spec/system/tap_feedback/card_ring_spec.rb`: `click_and_hold` on an idle card and on an own-claim card, reading the ring's computed style (its pseudo-element or overlay) in both themes; a read-only card held shows none
- New `spec/system/tap_feedback/card_pending_spec.rb`: the page's `window.fetch` wrapped to hold the claim POST, the card's `data-pending` after 150 ms with the ring's animation set and the face's colors unchanged
- `spec/system/pick_ring/*` and `spec/system/tap_card_claim/*` must pass unchanged

## Out of scope

- A ring on read-only cards or on the big screen
- Any change to the claim border's colors, widths or timing
- The pressed and pending looks of controls outside the board (220, 221)

## Comments

Decided: on a picked card held during the player's own claim, the pressed ring shows over the yellow border while the pointer is down, because both sit in the same place and the press is the newer, shorter state. Instead of: no ring on a picked card.

Decided: the ring's radius is 15% / 11% of its own box (9px at the 54×76 wrapper's 60×82 ring) and its width and 3px offset stay fixed at every card size, because the AC give 3px at both 375 and 1024 and percentages scale the corner with the wrapper. Instead of: following the claim border's per-breakpoint k and w.

Decided: 221's pending_game spec now expects the idle card's ::after to carry the ring's card-ring-pulse with no spinner mask, because the card ring's pending look draws that pseudo-element. Instead of: content none, which 221 asserted before this ticket existed.
