# 237: Join page colour picker: focus indicator and error association

Status: deployed
Kind: behavioural
Blocked by:
Priority: normal
Feature: Accessibility
Model:
Effort:
Changelog: On the join page, color swatches show a focus outline for keyboard users, and screen readers hear the color error or hint with the group.

## Request

Join page colour picker: add a visible focus indicator on the swatches and tie the colour error and the taken-colours hint to the fieldset with aria-describedby and aria-invalid, as accounts/edit does (.scratch/onset-v1/reviews/a11y-20261214.md §9)

From the accessibility audit a11y-20261214 (WCAG 2.4.7, 1.3.1, 3.3.1). The account page's colour picker (`app/views/accounts/edit.html.erb:17, :30`) already has both; the join page should match it.

## Spec references

- 8. Join page (`/games/:code/players/join`), first paragraph: the keyboard focus and screen reader sentences after the swatch names (this ticket)
- Accounts > Name and colors, "The page" (the pattern copied; unchanged)

## Scope

- `app/views/players/new.html.erb`, the color fieldset only:
  - Each free swatch's label gains the name and colors page's focus classes as they stand in `app/views/accounts/edit.html.erb:30`: `has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-blue-500 has-checked:has-focus-visible:-outline-offset-4` (DESIGN, Components > Preference swatch grid, Keyboard focus). Taken swatches' labels are unchanged: their radios are disabled and never focused
  - The color error `<p>` gets `id="player_color_error"`, the hint `<p>` `id="player_color_hint"`
  - The `<fieldset>` gets `aria-describedby` naming whichever of the two is rendered, and no `aria-describedby` when neither is (no color taken, no color error)
  - With a color error, each free swatch's radio gets `aria-invalid="true"`; without one, no `aria-invalid` on any radio
- Must not touch: the name field, the swatches' `aria-label`s (ticket 147), the selected ring, the pressed look, the taken swatches' look, the hint's and error's text or classes, which of the two shows, the controller, the name and colors page

## Acceptance criteria

- GET the join page of a room with one color taken: the fieldset's `aria-describedby` is `player_color_hint`, an element with that id holds "Faded colors are taken. The letter shows by whom.", and no radio has `aria-invalid`
- GET the join page of a fresh room: the fieldset has no `aria-describedby`, and no radio has `aria-invalid`
- POST a join whose color was taken between render and submit (the existing clash case in `spec/requests/players/create_spec.rb`): the page comes back with the fieldset's `aria-describedby` `player_color_error`, that element holds the color error, every enabled radio has `aria-invalid="true"` and no disabled one has it
- POST a join with a name error and a free color: no radio has `aria-invalid`, and the name field keeps its own `aria-invalid` and `aria-describedby` as before
- In a full room the hint is the fieldset's description, no radio has `aria-invalid`, and the base error box still says "This room is full"
- In a browser, tabbing from the name field onto the selected free swatch draws a 2px solid blue-500 outline on its label (computed `outline-style` `solid`, `outline-width` `2px`), and with focus on the name field the swatch labels have `outline-style` `none`
- `spec/requests/players/swatch_names_spec.rb`, `new_spec.rb` and `create_spec.rb` stay green

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- Request examples in `spec/requests/players/swatch_names_spec.rb` (or a new `spec/requests/players/color_description_spec.rb` beside it): the hint, fresh room, color clash, name error and full room cases above, read with Nokogiri
- A system spec, `spec/system/keyboard_focus/join_swatches_spec.rb` (under 8 s): visit the join page, focus the name field, send Tab, read the focused radio's label's computed outline as `keyboard_focus/main_screen_link_spec.rb` reads its link's (accept the oklch or rgb form of blue-500)

## Out of scope

- A focus or invalid style on the taken swatches: they cannot be focused or chosen
- `role="radiogroup"` on the fieldset, or other changes to how the group is announced
- The name field's focus ring (it already has one), and any other form on the site: a search found none with the flaw (Comments)
- A DESIGN entry: the focus look is the Preference swatch grid's, already in DESIGN

## Comments

Decided: SPEC 8. Join page gains two sentences, the focus outline on a free swatch and the hint or color error read with the group, each free swatch invalid with the error, because a keyboard or screen reader user notices the change, so gate 1 wants it in the spec. Instead of: "No spec change" under the Name and colors page's pattern.

Decided: the scope is the join page's color fieldset alone, because a search of every `sr-only` input and every `<fieldset>` in `app/views` finds the landing's mode toggle and bot choice, the settings menu's theme and card colors and the name and colors swatches all with a `has-focus-visible` outline or ring, no other fieldset with an error or hint, and every text field going through `_form_field` with `aria-invalid` and `aria-describedby`. Instead of: a sweep of other forms.

Decided: `aria-invalid="true"` goes on each free swatch's radio, not on the fieldset, because a fieldset's group role does not take `aria-invalid` in ARIA 1.2 and screen readers say "invalid" on the focused control, the radio. Instead of: `aria-invalid` on the fieldset, as the audit's fix line words it.

Decided: the fieldset's `aria-describedby` names the error or the hint, whichever the page shows, as the view already shows one at a time, because that keeps what is heard equal to what is seen. Instead of: naming both ids and showing the hint under the error.

Decided: the focus classes are copied from the name and colors page's swatch label verbatim, outline inside the ring on the selected swatch, because DESIGN's Preference swatch grid already draws that look, so the ticket stays behavioural and needs no design pass. Instead of: a ring-based focus look of its own.

Decided: no `Blocked by:` 231, though 231 also edits `players/new.html.erb`, because 231 changes the heading at the top and this the color fieldset, so the two merge cleanly. Instead of: Blocked by 231.

Decided: Priority normal, because the owner filed the audit's findings and a ticket the owner asked for is never low. Instead of: high.

Decided: Feature "Accessibility", shared with 229 to 236 from the same audit. Instead of: "Accounts".

Deferred (park): In `spec/system/keyboard_focus/join_swatches_spec.rb`, also read the focused swatch label's computed `outline-color` and expect blue-500 (as `keyboard_focus/main_screen_link_spec.rb` reads its link's), since the criterion asks for a blue-500 outline and the spec checks only style and width. Parked in docs/tidy-backlog.md.
