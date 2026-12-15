# 229: Cards have no text alternative: name every card for screen readers

Status: deployed
Kind: behavioural
Blocked by:
Priority: high
Feature: Accessibility
Model:
Effort:
Changelog: Screen readers now name every card ("two red striped ovals", in the card colors you picked), and read the QR codes and ready marks sensibly.

## Request

Cards have no text alternative: board card buttons on the player screen have no accessible name, and big screen, landing and how-to-play card SVGs have no alternative; give each card a palette-aware name (e.g. "two red striped ovals"), also label or hide the hero and sheet QR codes and fix the roster ready ✓ label (.scratch/onset-v1/reviews/a11y-20261214.md §1)

From the accessibility audit a11y-20261214 (WCAG 1.1.1, 4.1.2, Level A). The audit's §1 lists every file and line, the suggested fix (sr-only text in the `cc-classic` / `cc-colorblind` spans so the name follows the viewer's palette without JS) and the constraint to keep the `board_card_N` ids for focus hand-back.

## Spec references

- Shared: 10. Cards and visual system > Component, "Text alternative" (new, this ticket)
- Shared: 10. Cards and visual system > Visual system, "QR codes" and "Marks" (new, this ticket)
- Shared: 10. Cards and visual system > Palette (Never in a broadcast; Everywhere a card renders)
- Shared: 7. Realtime > Hooks that must survive any markup change (`board_card_N` ids, `aria-pressed`, the tray copying the card's `<svg>`)
- 11. Selection submission UX > What it looks like (no per-card state read for another player's picks: unchanged)

## Scope

- The `cards/_card` partial: the SVG gets `aria-hidden="true"`, and beside it a visually hidden (`sr-only`) name built from the card's four fields: count word (one, two, three), color word, shading word (solid, striped, outline), shape word (oval, squiggle, diamond, plural from two). The color word is two spans, `cc-classic` (red, green, purple) and `cc-colorblind` (blue, orange, magenta), so the existing CSS shows one. The name is built in one place (a `CardsHelper` method) that both `Card` and `LobbiesHelper::ExampleCard` go through. The SVG keeps filling its wrapper: the hidden name must not change any card's size or layout
- Every place a card renders inherits it: the player screen board in all three modes (idle tap buttons, claiming select buttons, read-only), the big screen board, the landing's three fanned cards, How to play's diagrams. The idle and select buttons keep `id="board_card_N"`, `data-card-id`, `aria-pressed` and their actions
- The claim tray (`data-tray`, the `slot` targets): `aria-hidden="true"` on the tray, so neither the slot numbers nor the copied SVGs are read. `card_selection_controller.js` still copies the card's `<svg>` into the slot (§7)
- QR codes: the big screen join hero's QR tile and the player screen's QR sheet tile take the invite's existing pattern (`_invite`): a wrapper `role="img"` with `aria-label="QR code to join room CODE"`, the QR SVG `aria-hidden="true"`
- Ready ✓: the player screen roster's ✓ and the big screen waiting pills' ✓ get `role="img"` and `aria-label="ready"`, as `players/_bot_mark` does
- ★: the big screen podium's star and the player screen game over winner line's star get `aria-hidden="true"`
- Must not touch: any look, size or layout; the claim borders and their `data-claim-border`; the pick and pending looks (220, 221, 222); the settings menu's palette chips; the status panels' live regions (232); titles and headings (231); the join page picker (237)

## Acceptance criteria

- On the player screen's idle board and claiming (mine) board, each card button's accessible name is its card name, e.g. card id 0 is "one red solid oval" under Classic and "one blue solid oval" under Color-blind; switching card colors in the settings menu changes the name with no reload
- The names of all 81 cards follow the rule: count word, color, shading, shape, the shape plural from two ("two green striped squiggles", "three purple outline diamonds")
- The card markup is identical for both palettes (no per-viewer markup): both color words are in it, one hidden by CSS
- Read-only cards (big screen board, player screen board outside idle and claiming (mine), landing, How to play) expose the same name as text; their SVG is `aria-hidden`
- Keyboard focus on a card button still survives a broadcast redraw (the existing keyboard focus specs stay green), and a tapped idle card still opens the claim with it picked
- The tray is `aria-hidden`; picking still fills its slots with the card drawing
- The big screen hero QR, the invite QR and the QR sheet QR each expose one image named "QR code to join room CODE"
- The ready ✓ on the roster and on the big screen pills has role `img` and name "ready"; the podium ★ and winner line ★ are `aria-hidden`
- No card, tray, pill, roster row or QR changes size or position (the existing fit and layout system specs stay green)

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- `spec/views/cards/card_spec.rb`: the SVG is `aria-hidden`; the hidden name holds both color words in `cc-classic` / `cc-colorblind` spans; examples for a 1, 2 and 3-shape card of each shading and shape
- A helper spec for the name method over all 81 ids (count, color pair, shading, shape, plural)
- A system spec (beside `spec/system/card_colors/player_screen_spec.rb` or in `spec/system/keyboard_focus/`) reading the idle board buttons' accessible names through Selenium (`element.accessible_name` on the native element) under Classic, then after picking Color-blind in the settings menu
- Assertions for the QR wrappers' `role`/`aria-label`, the ✓ `role="img"` / `aria-label="ready"` and the ★ `aria-hidden` in the existing big screen and player screen specs for those screens

## Out of scope

- Announcing claim borders, picks by other players or the found Set's cards per card (§11 decides no per-card state is read for others' picks; status announcements are 232)
- `role="img"` on read-only cards (the name is read as text: an `aria-label` cannot follow the palette without script)
- Hiding How to play's captions or the landing figcaption, or rewording them
- Any other glyph in running text ("Ready ✓ · waiting for n more", How to play's "✓ A Set")
- Titles, headings, `lang`, contrast, motion and the join page picker (230, 231, 233 to 237)

## Comments

Decided: the name reads count, color, shading, shape ("two red striped ovals") with How to play's own words, shading as solid, striped, outline, because those are the terms the app teaches. Instead of: "outlined" or "empty", which the app never uses.

Decided: every rendered card carries the name, How to play and the landing included, through the one partial, because one rule is simpler than per-page exceptions and a caption after the name only repeats one feature. Instead of: `aria-hidden` cards where a caption names one feature, the audit's alternative.

Decided: read-only cards expose the name as visually hidden text, not `role="img"` with an `aria-label`, because only text in the `cc-classic` / `cc-colorblind` spans follows the palette without script (§10, Never in a broadcast). Instead of: `role="img"` with a fixed label, which would name Classic colors to a Color-blind viewer.

Decided: the claim tray is hidden from screen readers, because the board's card buttons already carry `aria-pressed` and the claim bar the n/3 count, so the tray would read each pick twice. Instead of: naming each tray slot's card.

Decided: all three QR codes take the invite's existing `role="img"` "QR code to join room CODE", because it already ships there and tells a screen reader user a code is on screen to show others. Instead of: `aria-hidden` QR codes, the audit's other option.

Decided: the scope covers the big screen pills' ready ✓ (no name at all today) and the podium and winner line ★ (read as "black star"), beside the roster ✓ the request names, because they are the same flaw, a glyph with no fitting text alternative (loop-rules, a fix covers the whole flaw). Instead of: the roster ✓ alone.

Decided: Priority high, because a screen reader user cannot tell the cards apart and so cannot play at all (WCAG Level A). Instead of: normal.

Decided: Feature "Accessibility", a new name the other audit tickets (230 to 237) can share. Instead of: "Card colors", which covers only the palette part.

Decided: no glossary change, because "text alternative" is a WCAG term the spec uses, not a domain term. Instead of: a glossary entry.

Decided: the QR tiles' existing `data-qr-tile` divs carry `role="img"` and the label, not a new wrapper, because the big screen's CSS styles `[data-qr-tile] > svg` and the fit specs measure the tile. Instead of: a new wrapper element around each QR.

Decided: two existing specs changed with the name: How to play's readable text now reads each card's name before its caption, and the claim border spec ignores the card drawing's own `aria-hidden`, because both follow from §10 Text alternative and the borders still add no aria attribute. Instead of: keeping the name off How to play's cards.

Decided: the big screen waiting fit sweeps (`spec/system/big_screen_fit/waiting_sweep_*`) fail intermittently on the base commit too (6 and 8 failed with this ticket stashed), so they are not this ticket's; the Verification command passed on a rerun. Instead of: fixing their timing here, out of scope.
