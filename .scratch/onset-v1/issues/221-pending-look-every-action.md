# 221: The pending look on every form submit and game-screen action

Status: deployed
Kind: visual
Blocked by: 220
Priority: normal
Feature: Tap feedback
Model:
Effort:
Changelog: A button you tap shows a spinner in place of its label when the answer takes more than a moment.

## Request

Split from 219. Once a tapped control's request has been out 100 ms with no answer, the control shows the pending look: its pressed fill held, its label and icon hidden and a spinner in their place, until the request answers, the next page shows, a redraw replaces the control or the request fails. An answer within 100 ms shows nothing. Nothing shows its result early. The idle board's cards get their pending pulse in 222.

## Spec references

- `SPEC.md` "## Shared: 8. Views & UX", **Tap feedback**, the Pending, Not pending and Nothing shows its result early bullets (which controls, when it starts and every way it ends)
- `SPEC.md` "## Shared: 7. Realtime: Action Cable + Turbo Streams" > "### Actions answer 204, broadcasts update the screen" and "### Hooks that must survive any markup change", Keyboard focus survives a redraw (the submitter's `aria-disabled` from the tap, which the pending look dresses after 100 ms)
- `SPEC.md` "## AI opponent" > "### Adding a bot", Levels, and "### Changing a bot's level", The control (no bot or level shows early, the pending look meanwhile)
- `SPEC.md` "## 8. Player screen (`/games/:code/controller`)", state 3 (Submit's "Submitted" stays its own look)
- `docs/design-system.md` "## Shared: Rules added in v25", the pending look, "Pressed only, no pending look", SET! and reduced motion bullets
- `docs/design-system.md` "## Components" > "### Pending look", "### Add-bot control", "### Remove control", "### Level control", "### Form page shell"; boards `tap-sheet-dark`, `tap-sheet-light`

## Scope

- One document-level module, imported from `app/javascript/application.js` as `stream_versions` is, for every Turbo form submission on every page: on `turbo:submit-start` it starts a 100 ms timer for the submitter (the form's submit button when there is no submitter); when the timer fires and the submission is still out, it marks that control pending with one attribute (`data-pending`). On `turbo:submit-end` it clears the timer and the mark, whatever the outcome: a `204`, a `403`, `404`, `422` or `429`, a network failure. For a page form whose answer is a new page (a redirect) the mark stays until that page renders, so the control never flashes back to rest between the answer and the next page. A redraw that replaces the control ends the look by itself, the new element unmarked; a timer firing for a control no longer in the document does nothing
- The look, in `app/assets/tailwind/application.css`: widen 220's `pressed:` variant to `[data-pending]`, so every control holds its own pressed fill while pending, then on `[data-pending]` the label and icons hidden with the box keeping its size and its accessible name, and the spinner centred in the box: a three-quarter arc, its diameter the label's font size (the icon's size on an icon-only control: the remove ×, the level word and meter), its stroke 1/8 of it with a 2px minimum, round cap, one turn in 0.8 s linear, in the label's color. The design system's `color: transparent` is the look; how the spinner keeps the label's color is the build's (for example `-webkit-text-fill-color: transparent` with the control's SVG children hidden). The focus outline stays drawn. Under `prefers-reduced-motion: reduce`, a still three-dot glyph of the same size and color
- The controls that take it, all Turbo form submits today: SET!, No Set, I agree, no Set, There's a Set, I'm ready, Play again on both screens, Start game, the add-bot buttons on both screens, a bot's level control (word and meter) and remove control, Start a game (landing and How to play), the landing's and the join page's Join, Continue as NAME, Send code, Log in (the code step and the login link page), Save, Delete account, Log out. Log out, styled as a text link, shows the spinner in its label's place with no fill
- Remove `data-turbo-submits-with: "…"` from the game buttons that carry it (I'm ready, Play again, SET!, There's a Set, I agree, no Set, No Set): the label no longer changes at the tap, the spinner after 100 ms answers it
- Not pending: Submit (its own fetch and "Submitted" freeze), the claim's picks, the settings menu's picks, Copy link, Show QR, the QR sheet's Done and every choice and swatch: none of them is a Turbo form submit, so the module never marks them. The idle board's cards are submitters of the claim form: the module marks them like any submitter, but this ticket's spinner and hidden label must not apply to them (scope the look to exclude the board's card buttons), so the face is never hidden; 222 styles them
- Update `app/javascript/application.js`'s comment on `Turbo.config.forms.submitter` to name the pending look, and each touched partial's leading comment
- Must not touch: the pressed fills themselves (220), the board's cards' look (222), the `aria-disabled` submitter setting, what any action does or answers, ids, accessible names

## Acceptance criteria

- With a game-screen action's request held for 500 ms, the tapped control shows nothing new before 100 ms, then its pressed fill with its label hidden and the spinner centred in its box, its width and height unchanged; when the `204` lands the control is at rest (or replaced by the broadcast's new one, at rest)
- An action answered within 100 ms never shows the spinner
- A request that fails (network error, or a `429`) gives the control back at rest and the screen otherwise unchanged, the control clickable again
- A page form (Start a game, Join, Send code) held for 500 ms shows the pending look until the next page renders, with no frame at rest after the answer; one that comes back with its error shows the page with the control at rest
- The tapped control keeps its accessible name and the keyboard focus outline while pending; three presses of Enter on Add Easy bot still add three bots
- No bot, level, ready ✓ or vote count shows before the broadcast
- Under reduced motion the spinner is a still three-dot glyph of the same size and color
- Submit, Copy link, Show QR, Done, the settings menu and an idle board's card never show the spinner or a hidden label
- No game button's label changes to "…" at the tap

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- New `spec/system/tap_feedback/pending_game_spec.rb`: hold a request by wrapping the page's `window.fetch` (`execute_script`) so it resolves after a delay; assert no `data-pending` at 50 ms, `data-pending` with the spinner and hidden label after 150 ms, the box size unchanged, and the mark gone after the answer. One example each for a `204` action (I'm ready), a bot control (Add Easy bot), a failure (reject the fetch) and an answer under 100 ms
- New `spec/system/tap_feedback/pending_pages_spec.rb`: Start a game held, the look until the join page renders; the join page's Join with a taken name, the page back at rest
- New `spec/system/tap_feedback/pending_reduced_motion_spec.rb` if the driver can emulate `prefers-reduced-motion` (CDP `Emulation.setEmulatedMedia`), else a CSS check of the reduced-motion rule
- `spec/system/keyboard_focus/*` must pass unchanged

## Out of scope

- The idle board's cards' pending pulse and the pressed ring (222)
- Showing any result before the server answers (SPEC, Nothing shows its result early)
- A pending look on Submit, picks, the settings menu, Copy link, Show QR or Done
- Any change to request timing, rate limits or answers

## Comments

Decided: one document-level module on `turbo:submit-start` and `turbo:submit-end` marks the submitter `data-pending` after 100 ms, because every pending control is a Turbo form submit on some page, outside and inside hook roots, and a redraw drops the mark by replacing the element. Instead of: a Stimulus controller on every form.

Decided: `data-turbo-submits-with: "…"` goes from the game buttons, because it changes the label at the tap, the at-once flicker the owner turned down in 219 (option 7), and the spinner after 100 ms takes its place. Instead of: keeping "…" under the spinner.

Decided: the pending fill is 220's `pressed:` variant widened to `[data-pending]`, because the design system holds each control's pressed fill while pending. Instead of: a second fill per control.

Decided: Log out shows the spinner with no fill, because it is a form submit SPEC names among the pending controls but looks like a text link, which has no pressed fill to hold. Instead of: no pending look on Log out.

Decided: the landing's and the join page's Join became `<button>`s from `<input type=submit>`, same label and no `name`, because an input cannot hold the spinner's `::after`; the specs that found them by `input[type=submit]` now find the button. Instead of: a background-image spinner on inputs only.

Decided: icon-only controls size the spinner as a share of their box through `--pending-size` (remove control 55%, the roster's level meter 66%), 1em elsewhere, because CSS cannot read an icon's size. Instead of: repeating each glyph's size per place.

Decided: the arc's round caps are `circle closest-side` gradients placed by a `max(2px, 12.5%)` offset, because Chrome refuses a `max()` in an ellipse's size and drops the whole mask. Instead of: ellipse caps sized by `max()`.
