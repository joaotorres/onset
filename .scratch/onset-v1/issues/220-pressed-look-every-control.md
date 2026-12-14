# 220: The pressed look on every control

Status: deployed
Kind: visual
Blocked by: 213, 214, 215, 216, 217, 218
Priority: normal
Feature: Tap feedback
Model:
Effort:
Changelog: Buttons and other controls change color the moment you press them, on every screen, instead of shrinking.

## Request

Split from 219. While a finger or the mouse is down on an enabled control, the control shows the pressed look at once, on every page and both game screens, in both themes: its fill one step past hover, nothing moving or changing size, `active:scale-95` gone everywhere. The board's cards (222) and the pending look (221) are built on top of this.

## Spec references

- `SPEC.md` "## Shared: 8. Views & UX", **Tap feedback**, the Pressed bullet (which controls take it, disabled controls and plain text links none)
- `docs/design-system.md` "## Shared: Rules added in v25", the pressed look bullet, the "Pressed only, no pending look" bullet and the SET! bullet
- `docs/design-system.md` "## Components" > "### Pressed look" (every family's fills in both themes), "### Settings button" (Pressed v25), "### Add-bot control", "### Remove control", "### Level control" (both variants), "### Form page shell" (Primary button)
- Boards `tap-sheet-dark` and `tap-sheet-light`; the v25 changelog entry for ticket 219

## Scope

- One Tailwind custom variant for the pressed state, `pressed:`, in `app/assets/tailwind/application.css` (beside `light` and the `h-under-*` variants): an enabled control while the pointer is down (`:active`, never on `:disabled` or `[aria-disabled="true"]`). Every pressed fill below is written with it, combined with `light:` for the light fills, so 221 can hold the same fills while a request is out by widening this one variant
- Remove every `active:scale-95` (and the `transition` that only served it, where nothing else transitions) from the views, helpers and CSS. Nothing moves or changes size when pressed
- Give each control its family's pressed fill from Components > Pressed look, both themes:
  - Meaning fills: `blue-600` to `blue-700` (SET! with its glow and ring kept, the enabled Submit, the join page's Join, Start a game on the landing and How to play, How to play's Back to the game, Continue as NAME, Send code, Log in on the code step and the login link page, Save, the QR sheet's Done, a checked checkbox); `green-700` to `green-800` (I'm ready, Start game, Play again on both screens); `purple-700` to `purple-800` (No Set, I agree, no Set); `violet-600` to `violet-700` (First to 5 selected); `red-700` to `red-800` (Delete account)
  - Gray buttons (Copy link, Show QR, the add-bot buttons on both screens, the level control's roster variant, the landing's room code Join, How to play's Join with a room code): the gray ladder and its border, per Components > Pressed look
  - No fill at rest, hover fills (the big screen pill's level word, the remove control): dark `gray-700`, light `gray-300`
  - No fill at rest, hover changes only the text (the menu's close button, an unselected segment of the landing's mode toggle, A bot choice and the settings menu, an unchecked checkbox's box): dark `gray-800`, light `gray-200`
  - The settings button, on every page and both game screens: its open fill, dark `gray-800`, light `gray-200`
  - A selected segment: dark `gray-700` to `gray-600`, light `gray-800` to `gray-700`
  - There's a Set (outlined purple): dark `purple-400` at 15%, light `purple-100`, border and text unchanged
  - The color swatches of the join page and the name and colors page: a 3px ring 3px out, dark `gray-500`, light `gray-400`, never the selected ring
- Touch screens: iOS Safari applies `:active` only when a touch listener is on the page, so `app/javascript/application.js` registers one passive, empty `touchstart` listener on the document
- Files the controls live in today: `lobbies/new`, `lobbies/how_to_play`, `players/new`, `players/_controller_status`, `players/_add_bot_buttons`, `players/_level_control`, `players/_remove_bot`, `players/controller/_secondary_action`, `_invite`, `_qr_sheet`, `_submit`, `games/_start_button`, `games/_board`, `layouts/_settings`, `accounts/edit`, `accounts/delete`, `logins/new`, `login_codes/new`, `login_links/show`. Update each touched partial's leading comment (DESIGN v25)
- Must not touch: the board's cards and their wrappers (222), any pending look or `data-turbo-submits-with` (221), hover, focus and disabled looks, sizes, layout, ids, accessible names, what a tap does

## Acceptance criteria

- With the pointer held down on each control family above, in the dark and the light theme, its computed background (the ring for a swatch) is the family's pressed fill, and on release it is back at its rest or hover fill
- No control changes its computed `transform` or size while pressed; `active:scale-95` appears nowhere under `app/`
- SET! pressed is `blue-700` with its glow and ring as at rest
- The settings button pressed shows its open fill, closed
- A disabled control (a full room's add-bot buttons, the disabled Join, a disabled Start game, a taken swatch, the disabled Submit, the disabled SET! and No Set) shows no change while the pointer is down on it
- Plain text links (Join from this computer, Show on a big screen, Back to the main screen, the byline footer, the account links and Log out) show no fill while pressed, their hover and focus looks unchanged
- The document carries a passive `touchstart` listener so touch screens show the look

## Verification

`bin/test-all && bundle exec standardrb`

Tests first:

- New `spec/system/tap_feedback/pressed_dark_spec.rb` and `pressed_light_spec.rb`: one example per family, holding the pointer down with Selenium's `click_and_hold`, reading the computed `background-color` (`box-shadow` for a swatch) and `transform`, then `release`. Split by screen if a file passes 8 s
- New `spec/system/tap_feedback/pressed_disabled_spec.rb`: a disabled control and a plain text link keep their computed look while held
- Existing look specs (`spec/system/dark_contrast/*`, `spec/system/name_and_colors/swatches_spec.rb`, `spec/system/bots/*look*`, `spec/system/settings_menu/*`) must pass; update any that asserted `active:scale-95`

## Out of scope

- The pending look, its spinner and its timing (221)
- The board cards' pressed ring and pulse (222)
- Any new hover, focus or disabled look, and any change to sizes or layout

## Comments

Decided: the pressed fills go through one Tailwind custom variant, `pressed:`, because 221's pending look holds the same fill and can then widen that one variant instead of repeating every fill. Instead of: `active:` utilities on each control, which 221 would have to duplicate per control.

Decided: a passive empty `touchstart` listener on the document, because iOS Safari applies `:active` on touch only when one is present, and SPEC Tap feedback gives the look "on touch screens as with a mouse". Instead of: leaving touch screens on iPhone without the pressed look.

Decided: blocked by 213, 214, 215, 216, 217 and 218, because each rewrites controls or views whose classes this ticket changes (Show QR, the settings buttons, the roster, the level control as a button, the add-bot buttons). Instead of: building beside them and merging the class strings afterwards.

Decided: Log out, styled as the account links, takes no pressed fill, because it reads as a plain text link, which SPEC gives hover and focus only. Instead of: a fill on a control that looks like a link.

Decided: Delete account presses from its `red-600` rest to `red-700`, one step past rest, and DESIGN's Pressed look now says so, because the button rests at `red-600` with no hover, not the `red-700` DESIGN v25 assumed. Instead of: `red-800`, two steps past rest.

Decided: How to play's borderless Join with a room code presses to dark `gray-600`, light `gray-400`, one step past its hover, with no border added, because it has no border to change. Instead of: the bordered gray buttons' border step.

Decided: the bordered settings button (landing, join page, How to play, big screen) presses to its own open fill, dark `gray-800`, light `gray-100`, written into DESIGN, because SPEC gives its pressed look as the fill it shows open. Instead of: light `gray-200`, the borderless settings button's fill.

Decided: the `transition` that came with each `active:scale-95`, and Submit's, is gone, so the pressed fill shows at once. Instead of: a 150 ms fade into the pressed fill.

Decided: the tap feedback specs drive the pointer through Selenium actions with no move duration, because the default 250 ms per move put each spec file over 8 s. Instead of: splitting the files further.

Deferred (minor): Bring the tap feedback records in line with what 220 and 221 built: DESIGN v25's Pending look "Pressed only" list (`docs/design-system.md:413`) gives the settings button's light pressed fill as `gray-200`, while the bordered settings button's entry (line 889) and 220's Decided line give `gray-100`, so say which button takes which; SPEC Tap feedback's "Not pending" bullet (`SPEC.md:673`) leaves out Show QR, the QR sheet's Done and the settings button, which DESIGN v25 and 221 list as pressed only; GLOSSARY's Pending look says it lasts until the request answers, and its Pressed look leaves out that a disabled control has none, both narrower than SPEC Tap feedback (`SPEC.md:671-672`), which also ends the pending look at the next page, a redraw or a failure. Filed as 225.
