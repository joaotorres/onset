# 158: One add-bot button partial

Status: deployed
Kind: behavioural
Blocked by:
Priority: low
Feature: AI opponent
Model:
Effort:
Changelog: Behind the scenes: the add-bot buttons on the big screen and the host's player screen come from one shared partial.

## Request

Deferred from 70. Behind the scenes: the add-bot button (its ids, accessible name, `aria-describedby`, `add-bot#track`, disabled look and "Room full" state) is written in both `app/views/games/_add_bot.html.erb` and `app/views/players/controller/_add_bot.html.erb`, while ticket 48 gave the remove control one shared partial. Extract one button partial that both screens render, and check every other place the two screens repeat a bot control's markup (the roster rows and the bot pills). No behaviour change on either screen.

## Spec references

No spec change: nothing a user sees or does changes. The behaviour stays as SPEC.md has it in AI opponent > Adding a bot (Levels, Accessible names, Telemetry) and Shared: 7. Realtime (Hooks: Keyboard focus survives a redraw, the stable ids). The look stays as docs/design-system.md has it in Components > Add-bot control (v8).

## Scope

- New `app/views/players/_add_bot_buttons.html.erb`, beside `_remove_bot.html.erb` and shaped like it: renders the three level buttons (`Player.bot_levels.each_key`), each a `button_to game_bots_path(game.code)` with `params: {level:}`, `form_class: "min-w-0 flex-1"`, `id: "add_bot_#{level}"`, `aria-label` "Add <Level> bot", `aria-describedby: "add_bot_full"` when `game.full?`, `disabled` when full, `data-action="click->add-bot#track"` and `data-add-bot-level-param`, the shared base classes (flex, centered, border, `font-semibold`, the blue focus outline), the enabled and disabled looks (the `look` string both files repeat today, word for word), the "+" svg and the level word. It computes `full` itself. Its header comment names DESIGN v8, Components > Add-bot control and SPEC, AI opponent > Adding a bot, and says the caller passes the size set for its place, as `_remove_bot` does
- Locals the caller passes, for what differs by place: `box` (height, radius, text size, gap and their responsive variants, plus `w-full` where the place needs it) and `glyph` (the svg's size classes). Each caller passes today's exact classes, so the rendered class lists stay the same set
- `app/views/games/_add_bot.html.erb` (big screen tile) and `app/views/players/controller/_add_bot.html.erb` (host's player screen row): keep their `section role="group" aria-label="Add a bot" data-controller="add-bot"` wrapper, their label and their "Room full" note (`id="add_bot_full"`), whose size and place differ by screen; replace the loop with `render "players/add_bot_buttons", game:, box:, glyph:`. Drop the now unused `button` and `look` locals
- Check, and leave as they are: the roster rows (`players/controller/_roster.html.erb`) and the bot pills (`games/_board.html.erb`) already render the shared `players/_remove_bot` and `players/_bot_mark` partials; every bot mark under `app/views/` goes through `_bot_mark`. If the builder finds another copy of a bot control's markup not named here, fold it into the matching shared partial the same way
- Must not touch: any class value, id, attribute, text or order a user or a spec can see; `app/javascript/controllers/add_bot_controller.js`; `BotsController`; the `render ... if` line in `players/_controller_status.html.erb` (ticket 157's); SPEC.md and docs/design-system.md

## Acceptance criteria

- The add-bot button's markup (the `button_to`, its id, aria attributes, data attributes, looks and glyph path) is written once, in `app/views/players/_add_bot_buttons.html.erb`, and both add-bot partials render it; `grep -rn "add-bot#track" app/views` finds one line
- On both the big screen's waiting tile and the host's own waiting player screen, the three buttons render with the same ids (`add_bot_easy`, `add_bot_medium`, `add_bot_hard`), accessible names, `data-action`, level params, form classes and button class lists as before, enabled and when the room is full (disabled, `aria-describedby="add_bot_full"`, "Room full" shown)
- The add-bot request and system specs (`spec/requests/players/add_bot_row_spec.rb`, `spec/requests/games/show_spec.rb`, `spec/requests/bots_spec.rb`, `spec/requests/focusable_ids_spec.rb`, `spec/system/bots/add_bot_spec.rb`, `spec/system/bots/add_bot_look_spec.rb`, `spec/system/bots/host_player_screen_spec.rb`, `spec/system/keyboard_focus/big_screen_spec.rb`) pass unchanged, none edited
- The roster rows and bot pills are unchanged

## Verification

`bin/test-all && bundle exec standardrb`

Tests first: a request spec, `spec/requests/add_bot_buttons_spec.rb`, that renders the big screen and the host's own player screen of a waiting room, once with free colors and once full (8 players), and for each of the three buttons on each screen checks the id, `aria-label`, `aria-describedby`, `disabled`, `data-action`, `data-add-bot-level-param`, the form's class and the button's class set (as a sorted list of class names, recorded from today's markup). Write it and see it pass before the extraction, then extract and see it still pass.

## Out of scope

- Any change to the control's look, sizes, words or behaviour on either screen
- Sharing the group wrapper or the "Room full" note between the screens: their layout and size differ by DESIGN
- Changing who sees the control (ticket 157) or the add-bot Stimulus controller
- Restructuring the roster rows or bot pills, which share their bot controls already

## Comments

Decided: the shared partial is `app/views/players/_add_bot_buttons.html.erb`, rendering the three level buttons with caller-given `box` and `glyph` size sets, beside and shaped like `players/_remove_bot`, because that is the pattern ticket 48 set for the remove control and the two screens differ only in sizes. Instead of: one partial for the whole group, or one per single button.

Decided: the group wrapper, label and "Room full" note stay in each screen's partial, because their layout and sizes differ by screen in DESIGN (a tile with the note right of the label, a row with the note under it) and sharing them would need more locals than markup saved. Instead of: sharing the whole add-bot section.

Decided: the search found no other copy to fold in: the roster rows and bot pills already render `players/_remove_bot` and `players/_bot_mark`, every bot mark goes through `_bot_mark`, and `add-bot#track` and `add_bot_#{level}` appear only in the two add-bot partials. Instead of: a wider scope.

Decided: not blocked by 157, because 157 changes only the `render ... if` line in `_controller_status`, and this changes the add-bot partials' contents. Instead of: ordering them.

Decided: Priority low, because nothing is broken for a user. Instead of: normal.

Decided: Feature AI opponent, ticket 70's, which this is deferred from. Instead of: a new feature name.

Deferred (minor): The add-bot buttons partial (`app/views/players/_add_bot_buttons.html.erb`) takes `full:` from its callers (`app/views/games/_add_bot.html.erb`, `app/views/players/controller/_add_bot.html.erb`) instead of calling `game.full?` a second time per render, so the "Room full" note and the disabled buttons always come from one read; drop the `min-w-0 flex-1` the player-screen caller passes in `box:`, which the partial already puts on the form. Filed as 180.
